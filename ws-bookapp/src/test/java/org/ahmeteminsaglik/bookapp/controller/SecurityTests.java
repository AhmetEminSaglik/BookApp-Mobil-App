package org.ahmeteminsaglik.bookapp.controller;

import org.ahmeteminsaglik.bookapp.business.abstracts.BookService;
import org.ahmeteminsaglik.bookapp.business.abstracts.UserService;
import org.ahmeteminsaglik.bookapp.config.JwtService;
import org.ahmeteminsaglik.bookapp.model.Author;
import org.ahmeteminsaglik.bookapp.model.Book;
import org.ahmeteminsaglik.bookapp.model.User;
import org.ahmeteminsaglik.bookapp.utility.exception.NotFoundException;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.CsvSource;
import org.junit.jupiter.params.provider.ValueSource;
import org.mockito.ArgumentCaptor;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.mock.mockito.MockBean;
import org.springframework.http.HttpMethod;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.MockMvc;

import java.util.List;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.verifyNoInteractions;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.request;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.header;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
class SecurityTests {
    private static final long USER = 7;

    @Autowired
    private MockMvc mvc;
    @Autowired
    private JwtService jwtService;
    @MockBean
    private UserService userService;
    @MockBean
    private BookService bookService;

    private String bearer(long userId) {
        return "Bearer " + jwtService.createToken(userId);
    }

    private static User user() {
        return new User(USER, "James", "Charles", "user3", "stored-hash", "man", 1, 2, "img");
    }

    @ParameterizedTest
    @CsvSource({
            "GET, /books/readby/7",
            "GET, /books/7/1",
            "GET, /books/recommend/friend/7",
            "POST, /books/1/readby/user/7/rate/5",
            "DELETE, /books/1/readby/user/7",
            "GET, /users/id/7",
            "GET, /users/following/7",
            "GET, /users/follower/7",
            "GET, /users/recommend/user/7",
            "GET, /users/recommend/random/user/7",
            "GET, /users/count/book?userId=7",
            "POST, /users/read-book?userId=7&bookId=1&rate=5",
            "POST, /users/7/follow/8",
            "DELETE, /users/7/following/8",
            "DELETE, /users/7/follower/8"
    })
    void userDataIsOnlyForItsOwner(String method, String url) throws Exception {
        HttpMethod httpMethod = HttpMethod.valueOf(method);

        mvc.perform(request(httpMethod, url)).andExpect(status().isUnauthorized());
        mvc.perform(request(httpMethod, url).header("Authorization", bearer(USER + 1)))
                .andExpect(status().isForbidden());
        verifyNoInteractions(userService, bookService);

        mvc.perform(request(httpMethod, url).header("Authorization", bearer(USER)))
                .andExpect(status().is2xxSuccessful());
    }

    @ParameterizedTest
    @ValueSource(strings = {"/users", "/users/James", "/users/fix", "/books/fix", "/books/start", "/authors/fix", "/data-creation"})
    void maintenanceNeedsTheAdminKey(String url) throws Exception {
        mvc.perform(get(url).header("X-API-KEY", "wrong")).andExpect(status().isUnauthorized());
        mvc.perform(get(url).header("Authorization", bearer(USER))).andExpect(status().isForbidden());
        verifyNoInteractions(userService, bookService);
    }

    @Test
    void adminKeyOpensMaintenance() throws Exception {
        when(userService.findAll()).thenReturn(List.of(user()));
        mvc.perform(get("/users").header("X-API-KEY", "test-admin-key"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$[0].username").value("user3"))
                .andExpect(jsonPath("$[0].password").doesNotExist());
    }

    @Test
    void changedTokenIsRejected() throws Exception {
        mvc.perform(get("/books/readby/7").header("Authorization", bearer(USER) + "x"))
                .andExpect(status().isUnauthorized());
    }

    @Test
    void loginReturnsAWorkingTokenWithoutThePassword() throws Exception {
        when(userService.findByUserNameAndPassword("user3", "pass")).thenReturn(user());
        mvc.perform(post("/users/login").contentType(MediaType.APPLICATION_JSON)
                        .content("{\"username\":\"user3\",\"password\":\"pass\"}"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.user.id").value(USER))
                .andExpect(jsonPath("$.data.user.password").doesNotExist())
                .andExpect(result -> {
                    String body = result.getResponse().getContentAsString();
                    String token = body.replaceAll(".*\"token\":\"([^\"]+)\".*", "$1");
                    assertThat(jwtService.readUserId(token)).contains(USER);
                });
    }

    @Test
    void signupCannotOverwriteAnExistingAccount() throws Exception {
        when(userService.save(any())).thenAnswer(call -> call.getArgument(0));
        mvc.perform(post("/users/signup").contentType(MediaType.APPLICATION_JSON)
                        .content("{\"id\":7,\"name\":\"a\",\"lastname\":\"b\",\"username\":\"c\",\"password\":\"d\"}"))
                .andExpect(status().isOk());

        ArgumentCaptor<User> saved = ArgumentCaptor.forClass(User.class);
        verify(userService).save(saved.capture());
        assertThat(saved.getValue().getId()).isNull();
        assertThat(saved.getValue().getPassword()).isEqualTo("d");
    }

    @Test
    void publicBooksNeedNoLogin() throws Exception {
        Book book = new Book();
        book.setName("The Twits");
        book.setPoint(4.5);
        book.setAuthor(new Author(1L, "Roald", "Dahl", "OL1A", null));
        when(bookService.findTopRated(6)).thenReturn(List.of(book));

        mvc.perform(get("/public/books"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.topRated[0].name").value("The Twits"))
                .andExpect(jsonPath("$.topRated[0].author").value("Roald Dahl"))
                .andExpect(jsonPath("$.mostRead").isEmpty())
                .andExpect(header().string("Cache-Control", "max-age=300, public"));
    }

    @Test
    void emptyLibraryIsNotKeptByBrowsers() throws Exception {
        mvc.perform(get("/public/books"))
                .andExpect(status().isOk())
                .andExpect(header().string("Cache-Control", "no-store"));
    }

    @Test
    void missingBookIsNotFound() throws Exception {
        when(bookService.findByName("nope")).thenThrow(new NotFoundException("Book is not found."));
        mvc.perform(get("/books/nope").header("Authorization", bearer(USER)))
                .andExpect(status().isNotFound())
                .andExpect(jsonPath("$.message").value("Book is not found."));
    }
}
