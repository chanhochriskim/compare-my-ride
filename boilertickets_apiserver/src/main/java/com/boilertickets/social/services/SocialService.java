package com.boilertickets.social.services;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;

import com.boilertickets.model.User;

// calls DB layer & does an actual update with the result. 
// ex: socialService.updateProfile(userid, email, firstname, lastname())
// note:
// 1. @Service (service bean) = marks this class as a service provider 

@Service
public class SocialService {

    private static final String DB_URL = String.format("jdbc:postgresql://localhost:%s/%s",
                                                       System.getenv("PGPORT"),
                                                       System.getenv("PGDATABASE"));
    private static final String DB_USER = System.getenv("PGUSER");
    private static final String DB_PASSWORD = System.getenv("PGPASSWORD");

    private static final String UPDATE_USER_SQL = "UPDATE users SET email = ?, firstName = ?, lastName = ? WHERE user_id = ?";
    private static final String GET_FRIENDS_SQL = "SELECT u.user_id, u.email, u.firstName, u.lastName FROM users u JOIN friendships f ON u.user_id = f.friend_id WHERE f.user_id = ?";
    private static final String UPDATE_PHONE_NUMBER_SQL = "UPDATE users SET phone_number = ? WHERE user_id = ?";
    private static final String GET_USER_SQL = "Select  user_id, email, username, firstName, lastName, created_at from users where user_id = ?";

    private final Logger log = LoggerFactory.getLogger(this.getClass());

    public boolean updateUserAccountInfo(UUID userId, String email, String firstName, String lastName) {

        // *** we might have to move this to a DB connection class later (like
        // AuthDBPostgres.java) since authdbpostgres uses getconnection wrapper?? ***
        try (Connection conn = DriverManager.getConnection(DB_URL, DB_USER, DB_PASSWORD);
             PreparedStatement stmt = conn.prepareStatement(UPDATE_USER_SQL)) {

            stmt.setString(1, email);
            stmt.setString(2, firstName);
            stmt.setString(3, lastName);
            stmt.setObject(4, userId);

            int rowsUpdated = stmt.executeUpdate();
            return rowsUpdated > 0;

        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean updateUserPhoneNumber(UUID userId, String phoneNumber) {
        try (Connection conn = DriverManager.getConnection(DB_URL, DB_USER, DB_PASSWORD);
             PreparedStatement stmt = conn.prepareStatement(UPDATE_PHONE_NUMBER_SQL)) {

            stmt.setString(1, phoneNumber);
            stmt.setObject(2, userId);

            int rowsUpdated = stmt.executeUpdate();
            return rowsUpdated > 0;

        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    public List<User> getFriendsList(UUID userId) {
        try (Connection conn = DriverManager.getConnection(DB_URL, DB_USER, DB_PASSWORD);
             PreparedStatement stmt = conn.prepareStatement(GET_FRIENDS_SQL)) {

            stmt.setObject(1, userId);
            var rs = stmt.executeQuery();

            List<User> friends = new ArrayList<>();
            while (rs.next()) {
                User friend = new User();
                friend.setUserId((UUID) rs.getObject("user_id"));
                friend.setEmail(rs.getString("email"));
                friend.setFirstName(rs.getString("firstName"));
                friend.setLastName(rs.getString("lastName"));
                friends.add(friend);
            }
            return friends;

        } catch (Exception e) {
            log.error("Error getting friends list {}", e.getMessage());
            return List.of(); // Return empty list on error
        }
    }

    public Optional<User> getUser(UUID userId) {
        try (Connection conn = DriverManager.getConnection(DB_URL, DB_USER, DB_PASSWORD);
             PreparedStatement stmt = conn.prepareStatement(GET_USER_SQL)) {
            stmt.setObject(1, userId);
            var rs = stmt.executeQuery();
            if (rs.next()) {
                return Optional.of(
                    new User()
                        .email(rs.getString("email"))
                        .userId((UUID) rs.getObject("user_id"))
                        .firstName(rs.getString("firstName"))
                        .lastName(rs.getString("lastName"))
                        .username(rs.getString("username")));
            } else {
                throw new SQLException("No such user id");
            }

        } catch (SQLException e) {
            log.error("Error getting (non-self) user: {}", e.getMessage());
            return Optional.empty();
        }
    }

}
