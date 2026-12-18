package org.ahmeteminsaglik.bookapp.model.dto;

import org.ahmeteminsaglik.bookapp.model.User;

public record LoginResponse(String token, User user) {
}
