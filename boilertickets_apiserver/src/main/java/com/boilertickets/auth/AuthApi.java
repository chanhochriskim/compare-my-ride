package com.boilertickets.auth;

import java.util.NoSuchElementException;
import java.util.Optional;

import com.boilertickets.auth.services.AuthDBPostgres;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.AuthenticationException;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import com.boilertickets.auth.api.MeApi;
import com.boilertickets.Util;
import com.boilertickets.auth.api.LoginApi;
import com.boilertickets.auth.api.RegisterApi;
import com.boilertickets.auth.api.RegisterWithGoogleApi;
import com.boilertickets.auth.api.model.AuthRequest;
import com.boilertickets.auth.api.model.AuthResponse;
import com.boilertickets.auth.api.model.UserCreate;
import com.boilertickets.auth.api.model.UserDTO;
import com.boilertickets.auth.api.model.CreationTime;
import com.boilertickets.auth.services.AuthService;
import com.boilertickets.auth.services.JwtService;
import com.boilertickets.model.User;

import jakarta.validation.Valid;

@RestController
@RequestMapping(value = "/auth")
public class AuthApi implements LoginApi, RegisterApi, RegisterWithGoogleApi, MeApi {

    private final Logger l;
    private final AuthService authService;
    private final JwtService jwtService;

    public AuthApi(
        AuthService authService,
        JwtService jwtService) {
        this.l = LoggerFactory.getLogger(AuthApi.class);
        this.authService = authService;
        this.jwtService = jwtService;
    }

    @Override
    public ResponseEntity<UserDTO> meGet() {
        Optional<UserDTO> opCurrentUser = Util.getCurrentUser().flatMap(u -> new AuthDBPostgres().getUserById(u.getUserId())).map(User::toDTO);

        opCurrentUser.ifPresent(userDTO -> l.info("/auth/me triggered for user " + userDTO.getEmail()));
        return ResponseEntity.of(opCurrentUser);
    }


    @Override
    public ResponseEntity<CreationTime> meCreationGet() {
        return Util.getCurrentUser()
                   .flatMap(u -> new AuthDBPostgres().getUserCreatedAt(u.getUserId()))
                   .map(timestamp -> new CreationTime().createdAt(timestamp))
                   .map(ResponseEntity::ok)
                   .orElse(ResponseEntity.notFound().build());
    }

    @Override
    public ResponseEntity<AuthResponse> registerPost(@Valid UserCreate userCreate) {
        l.debug(userCreate.toString());

        Optional<String> operr = AuthUtil.ValidateUserCreate(userCreate);
        if (!operr.isEmpty()) {
            l.debug(operr.get());
            return ResponseEntity.status(HttpStatus.BAD_REQUEST).body((new AuthResponse()).message(operr.get()));
        }

        try {
            authService.signup(userCreate);
        } catch (Exception e) {
            l.debug(String.format("db user insert failed: %s", e.getMessage()));
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                                 .body((new AuthResponse()).message(e.getMessage()));
        }
        l.info(String.format("Created user %s", userCreate.getEmail()));
        return ResponseEntity.ok((new AuthResponse()).message("Success"));
    }

    @Override
    public ResponseEntity<AuthResponse> loginPost(@Valid AuthRequest authRequest) {

        Optional<String> operr = AuthUtil.ValidateUserLogin(authRequest);
        if (!operr.isEmpty()) {
            l.debug(String.format("%s: %s", operr.get(), authRequest));
            return ResponseEntity.status(HttpStatus.BAD_REQUEST).body((new AuthResponse()).message(operr.get()));
        }

        User u;

        try {
            u = authService.authenticate(authRequest);
        } catch (AuthenticationException | NoSuchElementException e) {
            l.error(String.format("db session insert failed: %s", e.getMessage()));
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                                 .body((new AuthResponse()).message(e.getMessage()));
        }
        String jwtToken = jwtService.generateToken(u);
        l.info(String.format("User %s logged in with jwt [%s]", authRequest.getEmail(), jwtToken));
        return ResponseEntity.ok(new AuthResponse().message(jwtToken));
    }

    @GetMapping("/verify")
    public ResponseEntity<String> verifyEmail(@RequestParam(name = "token", required = true) String token) {
        authService.verifyEmail(token);
        return ResponseEntity.ok("Email verified successfully");
    }

    @Override
    public ResponseEntity<Void> registerWithGooglePost(@Valid UserCreate userCreate) {
        l.debug(userCreate.toString());

        Optional<String> operr = AuthUtil.ValidateUserCreate(userCreate);
        if (!operr.isEmpty()) {
            l.debug("Failed to validate user create" + operr.get());
            return ResponseEntity.badRequest().build();
        }

        try {
            authService.signupWithGoogle(userCreate);
        } catch (Exception e) {
            l.debug(String.format("db user insert failed: %s", e.getMessage()));
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                                 .build();
        }
        l.info(String.format("Created user %s", userCreate.getEmail()));
        return ResponseEntity.ok().build();
    }

    @Override
    public ResponseEntity<Void> meDelete() {
        Authentication authentication = SecurityContextHolder.getContext().getAuthentication();
        User currentUser = (User) authentication.getPrincipal();
        l.info("DELETE /auth/me triggered for user " + currentUser.getEmail());
        authService.deleteUser(currentUser.getUserId());
        return ResponseEntity.ok().build();
    }
}
