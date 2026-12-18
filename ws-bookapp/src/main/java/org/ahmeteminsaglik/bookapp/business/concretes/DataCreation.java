package org.ahmeteminsaglik.bookapp.business.concretes;

import org.ahmeteminsaglik.bookapp.OpenLibraryFreeAPIData;
import org.ahmeteminsaglik.bookapp.business.StaticData;
import org.ahmeteminsaglik.bookapp.business.abstracts.AuthorService;
import org.ahmeteminsaglik.bookapp.business.abstracts.BookService;
import org.ahmeteminsaglik.bookapp.business.abstracts.UserService;
import org.ahmeteminsaglik.bookapp.model.Author;
import org.ahmeteminsaglik.bookapp.model.Book;
import org.ahmeteminsaglik.bookapp.model.User;
import org.ahmeteminsaglik.bookapp.utility.CustomLog;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;

import java.util.*;

//@Component
//public class InitialDataLoader implements CommandLineRunner {
@Component
public class DataCreation {
    private static final CustomLog log = new CustomLog(DataCreation.class);
    @Autowired
    BookService bookService;
    @Autowired
    UserService userService;
    @Autowired
    AuthorService authorService;
    OpenLibraryFreeAPIData freeAPIData = new OpenLibraryFreeAPIData();
    private boolean dataIsCreated = false;
    private final Random random = new Random();

    public synchronized boolean isDataCreated() {
        if (dataIsCreated == false && bookService.findAll().size() == 0) {
            dataIsCreated = true;
//            isDataCreated();
            new Thread(() -> createData()).start();
            return false;
        } else {
            return true;
        }
    }
/*
    @Override
    public void run(String... args) throws Exception {
        if (bookService.findAll().size() == 0) {
            saveInitilizateData();
        }
    }
*/

    public void createData() {
        if (isDataCreated()) {
            freeAPIData.createBookData();
            List<Author> authorList = freeAPIData.getAuthorList();
            authorList = authorService.saveAll(authorList);
//            System.out.println("saved authorList data: ");
            for (int i = 0; i < authorList.size(); i++) {
//                System.out.println((i + 1) + "-) Author data : " + authorList.get(i));
            }
            processUserData();
            processBookData();
            setConnectionUserReadBook();
            fixAllRecordData();
        }
    }

    private void fixAllRecordData() {
        userService.fixUserData();
        authorService.fixAuthorData();
        bookService.fixBookData();
    }

    private List<Book> fixUnknowCharsBook(List<Book> bookList) {
        for (int i = 0; i < bookList.size(); i++) {
            Book book = bookList.get(i);
            if (containsAnyInvalidChar(book.getName()) || containsAnyInvalidChar(book.getDescription())) {
//                System.out.println("--> Removed book index "+ book.getIndexNo());
                bookList.set(i, null);
            }
//            bookList.get(i).setName(clearUnknowChars(bookList.get(i).getName()));
//            bookList.get(i).setDescription(clearUnknowChars(bookList.get(i).getDescription()));
        }
        return bookList.stream().filter(Objects::nonNull).toList();
    }

    private String clearUnknowChars(String data) {
        String cleanedString = data.replaceAll("[^a-zA-Z0-9\\s]", "");
        return cleanedString;
    }

    private boolean containsAnyInvalidChar(String data) {
        if (data.contains("[^a-zA-Z0-9\\s]"))
            return true;
        return false;
    }

    private void processUserData() {
        if (userService.findAll().isEmpty()) {
            List<User> userList = userService.saveAll(StaticData.getUserList());
            User[][] arr = StaticData.getRelationArr();
            for (int i = 0; i < arr.length; i++) {
                userService.createConnectionFollowFriend(arr[i][0].getId(), arr[i][1].getId());
            }
            userList.forEach(e -> {
//                System.out.println("user : " + e);
            });
        }
    }

    private void setConnectionUserReadBook() {
        List<User> userList = userService.findAll();
        List<Book> bookList = bookService.findAll();
        for (int i = 0; i < userList.size(); i++) {
            int totalBookSize = getRandomTotalBookListSize(bookList.size() / 3);
            List<Book> bookListOfUser = getRandomBooks(bookList, totalBookSize);
            for (Book tmp : bookListOfUser) {
                bookService.createConnectionUserReadBook(userList.get(i).getId(), tmp.getId(), random.nextInt(5) + 1);
            }
        }
    }

    private int getRandomTotalBookListSize(int size) {
        return random.nextInt(size) + 3;
    }

    private List<Book> getRandomBooks(List<Book> bookList, int totalBookSize) {
        Set<Book> bookSet = new HashSet<>();
        while (bookSet.size() < totalBookSize) {
            int index = random.nextInt(totalBookSize);
            Book book = getBook(bookSet, bookList, index);
            bookSet.add(book);
        }
        return new ArrayList<>(bookSet);
    }

    private Book getBook(Set<Book> bookSet, List<Book> bookList, int index) {
//        System.out.println("getBook " + index);
        Book book = bookList.get(index % bookList.size());
        if (!bookSet.contains(book)) {
            return book;
        }
        return getBook(bookSet, bookList, ++index);
    }

    private void processBookData() {
        Map<String, List<Book>> map = freeAPIData.getBookListMap();
        for (Map.Entry<String, List<Book>> entry : map.entrySet()) {
            String autorKey = entry.getKey();
            Author author = authorService.findByKey(autorKey);
            List<Book> bookList = entry.getValue();
//            bookList.forEach(e -> {
//                System.out.println(e.getPoint());
//            });
            bookList = fixUnknowCharsBook(bookList);
            bookService.save(bookList);
            for (Book book : bookList) {
                authorService.setWriteConnection(author.getId(), book.getId());
            }
        }
    }

    private void printAllAuthorKeyAndBooks(Map<String, List<Book>> map) {
        for (Map.Entry<String, List<Book>> entry : map.entrySet()) {
            String authorKey = entry.getKey();
            List<Book> bookList = entry.getValue();
//            System.out.println("authorKey: " + authorKey);
            for (int i = 0; i < bookList.size(); i++) {
//                System.out.println((i + 1) + "-) book : " + bookList.get(i));
            }
        }
    }

}
