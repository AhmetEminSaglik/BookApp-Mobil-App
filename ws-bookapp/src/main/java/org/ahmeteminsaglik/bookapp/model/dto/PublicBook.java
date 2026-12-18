package org.ahmeteminsaglik.bookapp.model.dto;

import org.ahmeteminsaglik.bookapp.model.Author;
import org.ahmeteminsaglik.bookapp.model.Book;

public record PublicBook(String name, String author, double point, int totalRead, String imgUrl, String webUrl) {

    public static PublicBook from(Book book) {
        Author author = book.getAuthor();
        String authorName = author == null ? null : (author.getName() + " " + author.getLastname()).trim();
        return new PublicBook(book.getName(), authorName, book.getPoint(), book.getTotalRead(),
                book.getImgUrl(), book.getWebUrl());
    }
}
