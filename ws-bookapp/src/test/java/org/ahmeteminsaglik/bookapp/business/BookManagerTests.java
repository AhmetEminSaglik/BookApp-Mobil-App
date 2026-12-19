package org.ahmeteminsaglik.bookapp.business;

import org.ahmeteminsaglik.bookapp.business.concretes.BookManager;
import org.ahmeteminsaglik.bookapp.dataaccess.BookRepository;
import org.ahmeteminsaglik.bookapp.utility.exception.ApiRequestException;
import org.ahmeteminsaglik.bookapp.utility.exception.NotFoundException;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.ValueSource;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.verifyNoInteractions;

@ExtendWith(MockitoExtension.class)
class BookManagerTests {
    @Mock
    private BookRepository repo;
    @InjectMocks
    private BookManager manager;

    @ParameterizedTest
    @ValueSource(ints = {1, 5})
    void ratingsFromOneToFiveAreSaved(int rate) {
        manager.createConnectionUserReadBook(7, 3, rate);
        verify(repo).createConnectionUserReadBook(7, 3, rate);
    }

    @ParameterizedTest
    @ValueSource(ints = {-1, 0, 6, 99})
    void otherRatingsAreRejected(int rate) {
        assertThatThrownBy(() -> manager.createConnectionUserReadBook(7, 3, rate))
                .isInstanceOf(ApiRequestException.class);
        verifyNoInteractions(repo);
    }

    @Test
    void missingBookIsReported() {
        assertThatThrownBy(() -> manager.findByName("nope")).isInstanceOf(NotFoundException.class);
    }
}
