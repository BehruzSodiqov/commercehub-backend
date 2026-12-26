package com.commercehub.backend.user;

import java.time.Instant;

public record UserResponse(
        Long id,
        String firstName,
        String lastName,
        String email,
        UserRole role,
        boolean enabled,
        Instant createdAt
) {
}
