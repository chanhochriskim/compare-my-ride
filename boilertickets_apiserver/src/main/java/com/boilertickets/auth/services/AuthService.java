package com.boilertickets.auth.services;

import java.util.UUID;

import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;

import com.boilertickets.Util;
import com.boilertickets.auth.api.model.AuthRequest;
import com.boilertickets.auth.api.model.UserCreate;
import com.boilertickets.model.UserAuthDetail;

@Service
public class AuthService {

    private final AuthDBConn userRepo;
    private final PasswordEncoder passwordEncoder;
    private final AuthenticationManager authenticationManager;

    public AuthService(
            AuthDBPostgres userRepo,
            PasswordEncoder passwordEncoder,
            AuthenticationManager authenticationManager) {
        this.userRepo = userRepo;
        this.passwordEncoder = passwordEncoder;
        this.authenticationManager = authenticationManager;
    }

    public UserAuthDetail signup(UserCreate input) {
        UserAuthDetail user = new UserAuthDetail(
                null,
                input.getUsername(),
                input.getFirstname(),
                input.getLastname(),
                input.getEmail(),
                passwordEncoder.encode(input.getPassword()).getBytes(),
                Util.convertUUIDToBytes(UUID.randomUUID()));
        return userRepo.save(user);
    }

    public UserAuthDetail authenticate(AuthRequest input) {
        authenticationManager.authenticate(
                new UsernamePasswordAuthenticationToken(input.getEmail(), input.getPassword()));

        return userRepo.getUserByEmail(input.getEmail())
                .orElseThrow();
    }
}
