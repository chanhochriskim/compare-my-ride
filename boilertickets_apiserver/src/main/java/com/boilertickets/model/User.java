package com.boilertickets.model;

import java.sql.ResultSet;
import java.util.Collection;
import java.util.List;

import com.boilertickets.social.api.model.UserProfile;
import org.springframework.security.core.GrantedAuthority;
import org.springframework.security.core.userdetails.UserDetails;

import com.boilertickets.auth.api.model.UserDTO;

public class User implements UserDetails {

    public boolean accountVerified = true;

    private java.util.UUID _UserId;

    public java.util.UUID getUserId() {
        return this._UserId;
    }

    public void setUserId(java.util.UUID value) {
        this._UserId = value;
    }

    public User userId(java.util.UUID value) {
        this._UserId = value;
        return this;
    }

    private String _UserName;

    @Override
    @Override
    /*
     * Username is email for login purposes
     */
    public String getUsername() {
        return this._Email;
    }

    public String getActualUsername() {
    public String getActualUsername() {
        return this._UserName;
    }

    public void setUserName(String value) {
        this._UserName = value;
    }

    public User username(String value) {
        this._UserName = value;
        return this;
    }

    private String _FirstName;

    public String getFirstName() {
        return this._FirstName;
    }

    public void setFirstName(String value) {
        this._FirstName = value;
    }

    public User firstName(String value) {
        this._FirstName = value;
        return this;
    }

    private String _LastName;

    public String getLastName() {
        return this._LastName;
    }

    public void setLastName(String value) {
        this._LastName = value;
    }

    public User lastName(String value) {
        this._LastName = value;
        return this;
    }

    private String _Email;

    public String getEmail() {
        return this._Email;
    }

    public void setEmail(String value) {
        this._Email = value;
    }

    public User email(String value) {
        this._Email = value;
        return this;
    }

    private String _PhoneNumber;

    public String getPhoneNumber() {
        return this._PhoneNumber;
    }

    public void setPhoneNumber(String value) {
        this._PhoneNumber = value;
    }

    public User phoneNumber(String value) {
        this._PhoneNumber = value;
        return this;
    }

    private byte[] _PasswordHash;

    public byte[] getPasswordHash() {
        return this._PasswordHash;
    }

    public void setPasswordHash(byte[] value) {
        this._PasswordHash = value;
    }

    public User passwordHash(byte[] value) {
        this._PasswordHash = value;
        return this;
    }

    @Override
    public String getPassword() {
        return new String(this._PasswordHash);
    }

    private byte[] _PasswordSalt;

    public byte[] getPasswordSalt() {
        return this._PasswordSalt;
    }

    public void setPasswordSalt(byte[] value) {
        this._PasswordSalt = value;
    }

    public User(java.util.UUID UserId_, String UserName_, String FirstName_, String LastName_, String Email_,
            String PhoneNumber_, byte[] PasswordHash_, byte[] PasswordSalt_) {
        this._UserId = UserId_;
        this._UserName = UserName_;
        this._FirstName = FirstName_;
        this._LastName = LastName_;
        this._Email = Email_;
        this._PhoneNumber = PhoneNumber_;
        this._PasswordHash = PasswordHash_;
        this._PasswordSalt = PasswordSalt_;
    }

    public User(ResultSet results) throws Exception {
        this._UserId = results.getObject("user_id", java.util.UUID.class);
        this._UserName = results.getString("username");
        this._FirstName = results.getString("firstName");
        this._LastName = results.getString("lastName");
        this._Email = results.getString("email");
        this._PhoneNumber = results.getString("phone_number");
        this._PasswordHash = results.getBytes("password_hash");
        this._PasswordSalt = results.getBytes("password_salt");
    }

    public static UserDTO toDTO(User u) {
        if (u == null) {
            return null;
        }
        try {
            return new UserDTO()
                    .userId(u.getUserId())
                    .email(u.getEmail())
                    .firstname(u.getFirstName())
                    .lastname(u.getLastName())
                    .username(u.getUsername());
        } catch (NullPointerException e) {
            return null;
        }
    }

    public User() {
        // empty constructor
    }

    public UserProfile toUserProfile() {
        return new UserProfile()
            .id(this._UserId)
            .username(this._UserName)
            .firstName(this._FirstName)
            .lastName(this._LastName)
            .email(this._Email);
    }

    /**
     * Returns a user's granted authorities
     * TODO: Ignoring as RBAC is not MVP
     */
    @Override
    public Collection<? extends GrantedAuthority> getAuthorities() {
        return List.of();
    }

}
