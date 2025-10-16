package com.boilertickets.auth.services;

import java.util.UUID;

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

    private final AuthDBConn userRepo;
    private final PasswordEncoder passwordEncoder;
    private final AuthenticationManager authenticationManager;

    @Autowired
    private final JavaMailSender emailSender;

    public AuthService(
            AuthDBPostgres userRepo,
            PasswordEncoder passwordEncoder,
            AuthenticationManager authenticationManager) {
        this.userRepo = userRepo;
        this.passwordEncoder = passwordEncoder;
        this.authenticationManager = authenticationManager;
    }

    public User signup(UserCreate input) {
        User user = new User(
                null,
                input.getUsername(),
                input.getFirstname(),
                input.getLastname(),
                input.getEmail(),
                passwordEncoder.encode(input.getPassword()).getBytes(),
                Util.convertUUIDToBytes(UUID.randomUUID()));
        sendVerificationEmail(user.getEmail());
        return userRepo.save(user);
    }

    public User authenticate(AuthRequest input) {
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
    public void sendVerificationEmail(String email) {

        String token = ""; // TODO: add token generation
        SimpleMailMessage message = new SimpleMailMessage();
        message.setTo(email);
        message.setSubject("Verify your email for BoilerTickets");
        message.setText("Please click the link below to verify your email: " + "http://localhost:8080/verify?token=" + token);
        // TODO: make sure it's correct website
        // TODO: make it look better
        emailSender.send(message);
    }
}
