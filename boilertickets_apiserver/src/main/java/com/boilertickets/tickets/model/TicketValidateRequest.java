package com.boilertickets.tickets.model;

import jakarta.validation.constraints.NotBlank;

public class TicketValidateRequest {

    @NotBlank
    private String secret;

    public String getSecret() {
        return secret;
    }

    public void setSecret(String secret) {
        this.secret = secret;
    }
}
