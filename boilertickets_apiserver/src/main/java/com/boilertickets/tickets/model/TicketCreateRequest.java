package com.boilertickets.tickets.model;

import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotNull;

public class TicketCreateRequest {

    @NotNull
    @Min(1)
    private Integer quantity;

    private Double price;

    public Integer getQuantity() {
        return quantity;
    }

    public void setQuantity(Integer quantity) {
        this.quantity = quantity;
    }

    public Double getPrice() {
        return price;
    }

    public void setPrice(Double price) {
        this.price = price;
    }
}
