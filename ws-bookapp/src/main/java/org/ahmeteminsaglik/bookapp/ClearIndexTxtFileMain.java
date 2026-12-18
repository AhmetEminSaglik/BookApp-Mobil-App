package org.ahmeteminsaglik.bookapp;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.List;

public class ClearIndexTxtFileMain {
    private static final Path RESOURCES = Path.of("src", "main", "resources");

    public static void main(String[] args) throws IOException {
        List<String> indexes = Files.readAllLines(RESOURCES.resolve("indexes.txt"))
                .stream()
                .distinct()
                .sorted()
                .toList();
        Files.write(RESOURCES.resolve("completed-indexes.txt"), indexes);
    }
}
