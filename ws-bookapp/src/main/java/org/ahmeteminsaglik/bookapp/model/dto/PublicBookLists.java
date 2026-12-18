package org.ahmeteminsaglik.bookapp.model.dto;

import java.util.List;

public record PublicBookLists(List<PublicBook> topRated, List<PublicBook> mostRead) {
}
