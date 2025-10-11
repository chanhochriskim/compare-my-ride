package com.boilertickets.auth;

import java.util.Optional;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

import com.boilertickets.auth.api.model.AuthRequest;
import com.boilertickets.auth.api.model.UserCreate;

public class AuthUtil {

    private static final Pattern NAMEPATTERN = Pattern.compile("^[a-zA-Z-]{2,}$");
    private static final Pattern PASSWORDPATTERN = Pattern.compile(
            "^[a-zA-Z!\\@\\#\\$\\%\\^\\&\\*\\(\\)\\-\\+\\=\\_\\`\\~\\/\\?\\.\\,\\<\\>\"\\'\\:\\;\\|\\{\\}\\[\\]]{2,}$");

    public static Optional<String> ValidateUserCreate(UserCreate userCreate) {

        Matcher firstNameMatcher = NAMEPATTERN.matcher(userCreate.getFirstname());
        if (!firstNameMatcher.matches()) {
            return Optional.of("Invalid firstName");
        }
        Matcher lastNameMatcher = NAMEPATTERN.matcher(userCreate.getLastname());
        if (!lastNameMatcher.matches()) {
            return Optional.of("Invalid lastName");
        }
        Matcher userNameMatcher = NAMEPATTERN.matcher(userCreate.getUsername());
        if (!userNameMatcher.matches()) {
            return Optional.of("Invalid username");

        }
        Matcher passwordMatcher = PASSWORDPATTERN.matcher(userCreate.getPassword());
        if (!passwordMatcher.matches()) {
            return Optional.of("Invalid password");
        }
        return Optional.empty();
    }

    public static Optional<String> ValidateUserLogin(AuthRequest authRequest) {
        Matcher passwordMatcher = PASSWORDPATTERN.matcher(authRequest.getPassword());
        if (!passwordMatcher.matches()) {
            return Optional.of("Invalid password");
        }
        return Optional.empty();
    }
}
