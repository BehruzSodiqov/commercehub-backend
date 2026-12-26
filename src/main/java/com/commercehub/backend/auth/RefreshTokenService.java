package com.commercehub.backend.auth;

import com.commercehub.backend.security.RefreshTokenGenerator;
import com.commercehub.backend.user.User;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;
import java.util.UUID;

@Service
public class RefreshTokenService {

    private final RefreshTokenRepository refreshTokenRepository;
    private final RefreshTokenGenerator tokenGenerator;
    private final long refreshTokenExpiration;

    public RefreshTokenService(
            RefreshTokenRepository refreshTokenRepository,
            RefreshTokenGenerator tokenGenerator,
            @Value("${app.jwt.refresh-token-expiration}")
            long refreshTokenExpiration) {

        this.refreshTokenRepository = refreshTokenRepository;
        this.tokenGenerator = tokenGenerator;
        this.refreshTokenExpiration = refreshTokenExpiration;
    }

    @Transactional
    public String createToken(User user) {

        String rawToken = tokenGenerator.generate();

        String tokenHash = tokenGenerator.hash(rawToken);

        UUID familyId = UUID.randomUUID();

        Instant expiresAt = Instant.now()
                .plusSeconds(refreshTokenExpiration);

        RefreshToken refreshToken = new RefreshToken(
                user,
                tokenHash,
                familyId,
                expiresAt
        );

        refreshTokenRepository.save(refreshToken);

        return rawToken;
    }
}
