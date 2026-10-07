package com.foodcart.exception;

public class FoodCartException extends RuntimeException {
    public FoodCartException(String message) {
        super(message);
    }
    public FoodCartException(String message, Throwable cause) {
        super(message, cause);
    }
}
