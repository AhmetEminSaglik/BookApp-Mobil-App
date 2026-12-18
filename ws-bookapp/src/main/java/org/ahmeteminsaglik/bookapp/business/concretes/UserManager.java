package org.ahmeteminsaglik.bookapp.business.concretes;

import org.ahmeteminsaglik.bookapp.business.abstracts.UserService;
import org.ahmeteminsaglik.bookapp.dataaccess.UserRepository;
import org.ahmeteminsaglik.bookapp.model.User;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.regex.Pattern;

@Service
public class UserManager implements UserService {

    private static final Pattern BCRYPT = Pattern.compile("\\$2[aby]\\$\\d\\d\\$[./0-9A-Za-z]{53}");

    @Autowired
    private UserRepository repo;
    @Autowired
    private PasswordEncoder passwordEncoder;

    @Override
    public List<User> findAll() {
        return repo.findAll();
    }

    @Override
    public User findById(Long id) {
        return repo.findById(id).get();
    }

    @Override
    public User findByName(String name) {
        return repo.findByName(name);
    }

    @Override
    public User findByUsername(String name) {
        return repo.findByUsername(name);
    }

    @Override
    public List<User> findAllWithReadBooks() {
        return repo.findAllWithBooks();
    }


    @Override
    public List<User> findAllfollowingUsersByUserId(long id) {
        return repo.findAllfollowingUsersByUserId(id);
    }

    @Override
    public List<User> findAllFollowersOfUserId(long id) {
        return repo.findAllFollowersOfUserId(id);
    }

    @Override
    public void removeUserfollowingRelationshipUser(long userId, long followingUserId) {
        repo.removeUserfollowingRelationshipUser(userId, followingUserId);
    }

    @Override
    public void removeUserFollowerRelationshipUser(long userId, long followerUserId) {
        repo.removeUserFollowerRelationshipUser(userId, followerUserId);
    }

    @Override
    public List<User> findCommonUsersByFriends(long userId) {
        return repo.findCommonUsersByFriends(userId);
    }

    @Override
    public List<User> findRandomUserToRecommend(long userId) {
        return repo.findRandomUserToRecommend(userId);
    }


    @Override
    public void createConnectionFollowFriend(long userId, long friendUserId) {
        repo.createConnectionFollowFriend(userId, friendUserId);
    }

    @Override
    public void fixUserData() {
        repo.fixUserData();
    }

    @Override
    public User findByUserNameAndPassword(String username, String password) {
        User user = repo.findByUsername(username);
        if (user == null || user.getPassword() == null) {
            return null;
        }
        if (isEncoded(user.getPassword())) {
            return passwordEncoder.matches(password, user.getPassword()) ? user : null;
        }
        if (!user.getPassword().equals(password)) {
            return null;
        }
        encodeStoredPassword(user);
        return user;
    }

    /** Converts accounts that were created before passwords were hashed. */
    @Override
    public void encodePlainTextPasswords() {
        repo.findAll().stream()
                .filter(user -> user.getPassword() != null && !isEncoded(user.getPassword()))
                .forEach(this::encodeStoredPassword);
    }

    private void encodeStoredPassword(User user) {
        repo.updatePassword(user.getId(), passwordEncoder.encode(user.getPassword()));
    }

    private static boolean isEncoded(String password) {
        return BCRYPT.matcher(password).matches();
    }

    @Override
    public User save(User user) {
        user.setPassword(passwordEncoder.encode(user.getPassword()));
        return repo.save(user);
    }

    @Override
    public List<User> saveAll(List<User> userList) {
        userList.forEach(user -> user.setPassword(passwordEncoder.encode(user.getPassword())));
        return repo.saveAll(userList);
    }

}
