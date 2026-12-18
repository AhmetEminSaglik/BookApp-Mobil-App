package org.ahmeteminsaglik.bookapp.config;

import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.authority.AuthorityUtils;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.filter.OncePerRequestFilter;

import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;

/** Grants the admin role to maintenance requests. Clients must never ship this key. */
public class ApiKeyFilter extends OncePerRequestFilter {
    private final byte[] apiKey;

    public ApiKeyFilter(String apiKey) {
        if (apiKey.isBlank()) {
            throw new IllegalArgumentException("app.api.key must not be blank");
        }
        this.apiKey = apiKey.getBytes(StandardCharsets.UTF_8);
    }

    @Override
    protected void doFilterInternal(HttpServletRequest request, HttpServletResponse response, FilterChain chain)
            throws ServletException, IOException {
        String requestApiKey = request.getHeader("X-API-KEY");
        if (requestApiKey != null
                && MessageDigest.isEqual(apiKey, requestApiKey.getBytes(StandardCharsets.UTF_8))) {
            SecurityContextHolder.getContext().setAuthentication(
                    UsernamePasswordAuthenticationToken.authenticated(
                            "admin", null, AuthorityUtils.createAuthorityList("ROLE_ADMIN")));
        }
        chain.doFilter(request, response);
    }
}
