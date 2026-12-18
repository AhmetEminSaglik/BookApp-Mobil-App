package org.ahmeteminsaglik.bookapp.business;

import org.ahmeteminsaglik.bookapp.business.concretes.UserManager;
import org.ahmeteminsaglik.bookapp.dataaccess.UserRepository;
import org.ahmeteminsaglik.bookapp.model.User;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.ArgumentCaptor;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.Spy;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;

import java.util.List;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyLong;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class UserManagerTests {
    @Mock
    private UserRepository repo;
    @Spy
    private PasswordEncoder encoder = new BCryptPasswordEncoder(4);
    @InjectMocks
    private UserManager manager;
    private User user;

    @BeforeEach
    void setUp() {
        user = new User();
        user.setId(7L);
        user.setUsername("user3");
    }

    @Test
    void newPasswordsAreHashed() {
        user.setPassword("pass");
        when(repo.save(user)).thenReturn(user);
        assertThat(encoder.matches("pass", manager.save(user).getPassword())).isTrue();
    }

    @Test
    void hashedPasswordLogin() {
        String hash = encoder.encode("pass");
        user.setPassword(hash);
        when(repo.findByUsername("user3")).thenReturn(user);

        assertThat(manager.findByUserNameAndPassword("user3", "pass")).isSameAs(user);
        assertThat(manager.findByUserNameAndPassword("user3", "wrong")).isNull();
        assertThat(manager.findByUserNameAndPassword("user3", hash)).isNull();
        verify(repo, never()).updatePassword(anyLong(), any());
    }

    @Test
    void plainTextPasswordIsHashedOnLogin() {
        user.setPassword("pass");
        when(repo.findByUsername("user3")).thenReturn(user);

        assertThat(manager.findByUserNameAndPassword("user3", "wrong")).isNull();
        verify(repo, never()).updatePassword(anyLong(), any());

        assertThat(manager.findByUserNameAndPassword("user3", "pass")).isSameAs(user);
        ArgumentCaptor<String> stored = ArgumentCaptor.forClass(String.class);
        verify(repo).updatePassword(eq(7L), stored.capture());
        assertThat(encoder.matches("pass", stored.getValue())).isTrue();
    }

    @Test
    void migrationSkipsHashedPasswords() {
        User hashed = new User();
        hashed.setId(8L);
        hashed.setPassword(encoder.encode("pass"));
        user.setPassword("pass");
        when(repo.findAll()).thenReturn(List.of(user, hashed));

        manager.encodePlainTextPasswords();

        verify(repo).updatePassword(eq(7L), any());
        verify(repo, never()).updatePassword(eq(8L), any());
    }
}
