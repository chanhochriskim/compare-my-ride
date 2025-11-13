package com.boilertickets.auth.services;

import java.util.Base64;
import java.util.UUID;

import org.slf4j.LoggerFactory;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.mail.SimpleMailMessage;
import org.springframework.mail.javamail.JavaMailSender;

import com.boilertickets.Util;
import com.boilertickets.auth.api.model.AuthRequest;
import com.boilertickets.auth.api.model.UserCreate;
import com.boilertickets.model.User;

@Service
public class AuthService {
    public static boolean test = false;
    private final AuthDBConn userRepo;
    private final PasswordEncoder passwordEncoder;
    private final AuthenticationManager authenticationManager;

    @Autowired
    private final JavaMailSender emailSender;

    public AuthService(
            AuthDBPostgres userRepo,
            PasswordEncoder passwordEncoder,
            AuthenticationManager authenticationManager,
            JavaMailSender emailSender) {
        this.userRepo = userRepo;
        this.passwordEncoder = passwordEncoder;
        this.authenticationManager = authenticationManager;
        this.emailSender = emailSender;
    }

    public User signup(UserCreate input) {
        User user = new User(
                null,
                input.getUsername(),
                input.getFirstname(),
                input.getLastname(),
                input.getEmail(),
                null, // phoneNumber
                passwordEncoder.encode(input.getPassword()).getBytes(),
                Util.convertUUIDToBytes(UUID.randomUUID()));
        if (!test) {
            sendVerificationEmail(user.getEmail(), user.getPasswordHash());
            user.accountVerified = false;
        }
        return userRepo.save(user);
    }

    public User signupWithGoogle(UserCreate input) {
        User user = new User(
                null,
                input.getUsername(),
                input.getFirstname(),
                input.getLastname(),
                input.getEmail(),
                null, // phoneNumber
                passwordEncoder.encode(input.getPassword()).getBytes(),
                Util.convertUUIDToBytes(UUID.randomUUID()));
        return userRepo.save(user);
    }

    public User authenticate(AuthRequest input) {
        LoggerFactory.getLogger(AuthService.class).info("Authenticating user " + input.getEmail());
        authenticationManager.authenticate(
                new UsernamePasswordAuthenticationToken(input.getEmail(), input.getPassword()));

        return userRepo.getUserByEmail(input.getEmail())
                .orElseThrow();
    }

    @Value("${spring.mail.host}")
    private String host;
    @Value("${spring.mail.port}")
    private int port;
    @Value("${spring.mail.username}")
    private String username;
    @Value("${spring.mail.password}")
    private String password;

    public void sendVerificationEmail(String email, byte[] token) {
        try {
            String tokenString = Base64.getUrlEncoder().withoutPadding().encodeToString(token);
            SimpleMailMessage message = new SimpleMailMessage();
            if (!test) {
                message.setTo(email);
                message.setSubject("Verify your email for BoilerTickets");
                message.setText(
                        "Please click the link below to verify your email: "
                                + "http://localhost:8080/auth/verify?token="
                                + tokenString);
                // TODO: make sure it's correct website
                // TODO: make it look better
                emailSender.send(message);
            } else {
                LoggerFactory.getLogger(AuthService.class)
                        .info("Test mode: Verification email to " + email + " with token " + tokenString);
            }
        } catch (Exception e) {
            LoggerFactory.getLogger(AuthService.class).error("Failed to send verification email to " + email, e);
        }
    }

    public void deleteUser(UUID id) {
        userRepo.deleteById(id);
    }

    public void verifyEmail(String token) {
        userRepo.verifyUserByTokenString(token);
    }
}
