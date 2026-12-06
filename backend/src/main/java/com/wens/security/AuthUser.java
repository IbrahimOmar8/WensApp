package com.wens.security;

import com.wens.entity.Role;

/** The authenticated user, taken from the JWT. */
public record AuthUser(Long id, Role role) { }
