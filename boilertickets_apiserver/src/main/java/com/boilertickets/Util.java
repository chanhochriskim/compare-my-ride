package com.boilertickets;

import java.nio.ByteBuffer;
import java.util.Optional;
import java.util.UUID;

import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;

import com.boilertickets.model.UserAuthDetail;

public class Util {

    public static byte[] convertUUIDToBytes(UUID uuid) {
        ByteBuffer bb = ByteBuffer.wrap(new byte[16]);
        bb.putLong(uuid.getMostSignificantBits());
        bb.putLong(uuid.getLeastSignificantBits());
        return bb.array();
    }

    public static Optional<UserAuthDetail> getCurrentUser() {
        try {
            Authentication authentication = SecurityContextHolder.getContext().getAuthentication();
            UserAuthDetail user = (UserAuthDetail) authentication.getPrincipal();
            return Optional.of(user);
        } catch (Exception e) {
            return Optional.<UserAuthDetail>empty();
        }
    }
}
