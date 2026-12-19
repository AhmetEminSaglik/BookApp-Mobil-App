package org.ahmeteminsaglik.bookapp.controller;

import org.ahmeteminsaglik.bookapp.business.abstracts.BookService;
import org.ahmeteminsaglik.bookapp.model.Book;
import org.ahmeteminsaglik.bookapp.model.dto.PublicBook;
import org.ahmeteminsaglik.bookapp.model.dto.PublicBookLists;
import org.springframework.http.CacheControl;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.time.Duration;
import java.util.List;

/** Read-only data for the landing page. No sign-in needed. */
@RestController
@RequestMapping("/public")
public class PublicController {
    private static final int LIST_SIZE = 6;
    private final BookService bookService;

    public PublicController(BookService bookService) {
        this.bookService = bookService;
    }

    @GetMapping("/books")
    public ResponseEntity<PublicBookLists> getBooks() {
        PublicBookLists lists = new PublicBookLists(
                toPublic(bookService.findTopRated(LIST_SIZE)),
                toPublic(bookService.findMostRead(LIST_SIZE)));
        // An empty library is about to be filled, so browsers must not keep that answer.
        boolean empty = lists.topRated().isEmpty() && lists.mostRead().isEmpty();
        return ResponseEntity.ok()
                .cacheControl(empty ? CacheControl.noStore() : CacheControl.maxAge(Duration.ofMinutes(5)).cachePublic())
                .body(lists);
    }

    private static List<PublicBook> toPublic(List<Book> books) {
        return books.stream().map(PublicBook::from).toList();
    }
}
