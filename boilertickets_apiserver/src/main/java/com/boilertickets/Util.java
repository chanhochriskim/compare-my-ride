package com.boilertickets;

import java.nio.ByteBuffer;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

import org.slf4j.LoggerFactory;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;

import com.boilertickets.events.api.model.ExternalTicketOffering;
import com.boilertickets.events.api.model.InternalTicketOffering;
import com.boilertickets.model.User;

public class Util {

    public static byte[] convertUUIDToBytes(UUID uuid) {
        ByteBuffer bb = ByteBuffer.wrap(new byte[16]);
        bb.putLong(uuid.getMostSignificantBits());
        bb.putLong(uuid.getLeastSignificantBits());
        return bb.array();
    }

    public static Optional<User> getCurrentUser() {
        try {
            Authentication authentication = SecurityContextHolder.getContext().getAuthentication();
            if (authentication == null || authentication.getPrincipal() == null) {
                return Optional.<User>empty();
            }
            User user = (User) authentication.getPrincipal();
            return Optional.of(user);
        } catch (Exception e) {
            return Optional.<User>empty();
        }
    }

    public static List<ExternalTicketOffering> externalTicketOfferingFromJson(String string) {
        LoggerFactory.getLogger(Util.class).warn("externalTicketOfferingFromJson not implemented");
        return List.of();
    }

    public static List<InternalTicketOffering> internalTicketOfferingFromJson(String string) {
        // TODO Auto-generated method stub
        LoggerFactory.getLogger(Util.class).warn("internalTicketOfferingFromJson not implemented");
        return List.of();
    }

    public static String internalTicketOfferingToJson(List<InternalTicketOffering> ticketOfferings) {
        LoggerFactory.getLogger(Util.class).warn("internalTicketOfferingToJson not implemented");
        return "{}";
    }

    public static String externalTicketOfferingToJson(List<ExternalTicketOffering> ticketOfferings) {
        LoggerFactory.getLogger(Util.class).warn("externalTicketOfferingToJson not implemented");
        return "{}";
    }
}
