package com.boilertickets.auth;

import java.nio.ByteBuffer;
import java.util.Base64;
import java.util.Optional;
import java.util.UUID;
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

    
    public static String uuidToBase64(UUID uuid) {
        // Create a ByteBuffer to hold the UUID's 16 bytes
        ByteBuffer byteBuffer = ByteBuffer.allocate(16);

        // Put the most significant bits and least significant bits into the buffer
        byteBuffer.putLong(uuid.getMostSignificantBits());
        byteBuffer.putLong(uuid.getLeastSignificantBits());

        // Get the byte array from the buffer
        byte[] uuidBytes = byteBuffer.array();

        // Encode the byte array to a Base64 URL-safe string without padding
        return Base64.getUrlEncoder().withoutPadding().encodeToString(uuidBytes);
    }

    public static UUID base64ToUuid(String base64String) {
        // Decode the Base64 string to a byte array
        byte[] decodedBytes = Base64.getUrlDecoder().decode(base64String);

        // Create a ByteBuffer from the decoded byte array
        ByteBuffer byteBuffer = ByteBuffer.wrap(decodedBytes);

        // Reconstruct the UUID from the most significant bits and least significant bits
        return new UUID(byteBuffer.getLong(), byteBuffer.getLong());
    }
}
