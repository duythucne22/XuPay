package com.xupay.user.dto.response;

import java.util.UUID;
import com.fasterxml.jackson.annotation.JsonProperty;

/**
 * AuthResponse DTO
 * Response body for successful authentication (register/login).
 * Contains JWT token and user information.
 */
public record AuthResponse(
    String token,
    String tokenType,
    Long expiresIn,
    UUID userId,
    String email
) {
    /**
     * Constructor with default token type "Bearer"
     */
    public AuthResponse(String token, Long expiresIn, UUID userId, String email) {
        this(token, "Bearer", expiresIn, userId, email);
    }

    // Provide an alias property `accessToken` in JSON so clients expecting
    // `accessToken` receive the token while preserving the existing `token` property.
    @JsonProperty("accessToken")
    public String getAccessToken() {
        return token;
    }
}
