package org.ahmeteminsaglik.bookapp.config;

import org.ahmeteminsaglik.bookapp.business.abstracts.UserService;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.boot.context.event.ApplicationReadyEvent;
import org.springframework.context.event.EventListener;
import org.springframework.stereotype.Component;

/** Hashes old plain text passwords on startup. If the database is not up yet, login converts them one by one. */
@Component
@ConditionalOnProperty(name = "app.password-migration.enabled", matchIfMissing = true)
public class PasswordMigration {
    private static final Logger log = LoggerFactory.getLogger(PasswordMigration.class);
    private final UserService userService;

    public PasswordMigration(UserService userService) {
        this.userService = userService;
    }

    @EventListener(ApplicationReadyEvent.class)
    public void run() {
        try {
            userService.encodePlainTextPasswords();
        } catch (RuntimeException e) {
            log.warn("Plain text passwords could not be converted on startup: {}", e.getMessage());
        }
    }
}
