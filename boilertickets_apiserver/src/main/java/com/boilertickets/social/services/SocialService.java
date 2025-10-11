package com.boilertickets.social.services;


import org.springframework.stereotype.Service;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;

// calls DB layer & does an actual update with the result. 
// ex: socialService.updateProfile(userid, email, firstname, lastname())
// note:
// 1. @Service (service bean) = marks this class as a service provider 


@Service
public class SocialService {

    private static final String DB_URL = "jdbc:postgresql://localhost:5432/boilertickets_db";
    private static final String DB_USER = System.getenv("PGUSER");       
    private static final String DB_PASSWORD = System.getenv("PGPASSWORD");     
    
    private static final String UPDATE_USER_SQL = "UPDATE users SET email = ?, firstName = ?, lastName = ?, updated_at = NOW() WHERE user_id = ?";
  
    public boolean updateUserAccountInfo(String userId, String email, String firstName, String lastName) {
        String sql = UPDATE_USER_SQL;

        // ***  we might have to move this to a DB connection class later (like AuthDBPostgres.java) since authdbpostgres uses getconnection wrapper?? ***
        try (Connection conn = DriverManager.getConnection(DB_URL, DB_USER, DB_PASSWORD);
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, email);
            stmt.setString(2, firstName);
            stmt.setString(3, lastName);
            stmt.setString(4, userId);

            int rowsUpdated = stmt.executeUpdate();
            return rowsUpdated > 0;

        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }
}
