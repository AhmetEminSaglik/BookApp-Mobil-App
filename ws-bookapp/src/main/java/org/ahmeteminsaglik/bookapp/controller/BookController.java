package org.ahmeteminsaglik.bookapp.controller;

import org.ahmeteminsaglik.bookapp.business.abstracts.BookService;
import org.ahmeteminsaglik.bookapp.config.OwnerOnly;
import org.ahmeteminsaglik.bookapp.model.Book;
import org.ahmeteminsaglik.bookapp.utility.result.DataResult;
import org.ahmeteminsaglik.bookapp.utility.result.Result;
import org.ahmeteminsaglik.bookapp.utility.result.SuccessDataResult;
import org.ahmeteminsaglik.bookapp.utility.result.SuccessResult;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import javax.imageio.ImageIO;
import java.awt.image.BufferedImage;
import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.net.URL;
import java.util.List;

@RestController
@RequestMapping("/books")
@CrossOrigin
public class BookController {
    private static final Logger log = LoggerFactory.getLogger(BookController.class);
    @Autowired
    private BookService service;

    @GetMapping("/start")
    public String startImageSave() {
        List<Book> bookList = service.findAll();
        for (int i = 0; i < bookList.size(); i++) {
            try {
                URL url = null;
//                url = new URL("https://covers.openlibrary.org/b/id/3993778.jpg");
                url = new URL(bookList.get(i).getImgUrl());
                BufferedImage image = ImageIO.read(url);
                ByteArrayOutputStream baos = new ByteArrayOutputStream();
                ImageIO.write(image, "jpg", baos);
                byte[] imageInByte = baos.toByteArray();
                bookList.get(i).setImageBytes(imageInByte);
            } catch (IOException e) {
                log.warn("Cover image of book \"{}\" could not be saved: {}", bookList.get(i).getName(), e.getMessage());
                bookList.get(0).setImageBytes(null);
            }
        }
        service.save(bookList);
        StringBuilder sb = new StringBuilder();
        for (Book tmp : bookList) {
            sb.append(tmp.getId()).append(" -) ").append(tmp.getName()).append("<br/>");
        }
        return sb.toString();
    }

    @GetMapping
    public ResponseEntity<DataResult<List<Book>>> getAll() {
        List<Book> bookList = service.findAll();
        DataResult result = new SuccessDataResult(bookList, "All Book data is retrieved");
        return ResponseEntity.status(HttpStatus.OK).body(result);

    }

    @DeleteMapping("/{bookId}/readby/user/{userId}")
    @OwnerOnly
    public Result removeUserReadBookConnection(@PathVariable long userId, @PathVariable long bookId) {
        service.removeUserReadBookConnection(userId, bookId);
        return new SuccessResult("Connection is removed successfully");
    }

    @GetMapping("/{userId}/{bookId}")
    @OwnerOnly
    public ResponseEntity<DataResult<Book>> getBookByUserIdReadBookId(@PathVariable long userId, @PathVariable long bookId) {
        List<Book> booklist = service.getAllReadBooksByUserId(userId);
        Book book = null;// = service.getBookByUserIdReadBookId(userId, bookId);
//        System.out.println("bookId =" + bookId);

        for (Book tmp : booklist) {
            if (tmp.getId() == bookId) {
                book = tmp;
//                System.out.println("ESLESDI ");
                break;
            }
        }
        DataResult result = new SuccessDataResult(book, "User(" + userId + ") read Book(" + bookId + ") data is retrieved.");
//        System.out.println(" result : " + result.getData());
        return ResponseEntity.status(HttpStatus.CREATED).body(result);
    }

    @GetMapping("/{name}")
    public ResponseEntity<DataResult<Book>> getBookByName(@PathVariable String name) {
        Book book = service.findByName(name);
//        System.out.println(" Book >>>>>>>>>>>> book : " + book);
        DataResult result = new SuccessDataResult(book, "Book is retrieved.");
        return ResponseEntity.status(HttpStatus.CREATED).body(result);
    }

    @PostMapping()
    public ResponseEntity<DataResult<Book>> save(@RequestBody Book book) {
        book = service.save(book);
        return ResponseEntity.status(HttpStatus.CREATED).body(new SuccessDataResult<>(book, "Book is saved "));
    }

    @GetMapping("/readby/{userId}")
    @OwnerOnly
    public DataResult<List<Book>> getAllReadBookByUserId(@PathVariable long userId) {
        DataResult<List<Book>> dataResult = new SuccessDataResult<>(service.getAllReadBooksByUserId(userId), "Read book data is retrived successfuly");
//        dataResult.getData().forEach(e -> System.out.println(e.getName()));
        return dataResult;
    }

    @GetMapping("/recommend/point")
    public DataResult<List<Book>> getRecommenedAuthorListByHighestPoint() {
        return new SuccessDataResult<>(service.findByHighestPoint(), "Data retrived Successfully");
    }

    @GetMapping("/recommend/totalread")
    public DataResult<List<Book>> getByHighestTotalRead() {
        return new SuccessDataResult<>(service.findByHighestTotalRead(), "Data retrived Successfully");
    }

    @GetMapping("/recommend/friend/{userId}")
    @OwnerOnly
    public DataResult<List<Book>> getByMostReadBookFromFollowings(@PathVariable long userId) {
        return new SuccessDataResult<>(service.findByMostReadBookFromFollowings(userId), "Data retrived Successfully");
    }

    @PostMapping("{bookId}/readby/user/{userId}/rate/{rate}")
    @OwnerOnly
    public Result createConnectionUserReadBook(@PathVariable long userId, @PathVariable long bookId, @PathVariable int rate) {
        service.createConnectionUserReadBook(userId, bookId, rate);
        return new SuccessResult("Connection is created");
    }

    @GetMapping("/fix")
    public void fixBookData() {
        service.fixBookData();
    }
}
