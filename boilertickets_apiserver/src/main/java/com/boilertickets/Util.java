package com.boilertickets;

import java.nio.ByteBuffer;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;

import com.boilertickets.events.api.model.ExternalTicketOffering;
import com.boilertickets.events.api.model.InternalTicketOffering;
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

    public static List<ExternalTicketOffering> externalTicketOfferingFromJson(String string) {
        // TODO Auto-generated method stub
        throw new UnsupportedOperationException("Unimplemented method 'externalTicketOfferingFromJson'");
    }

    public static List<InternalTicketOffering> internalTicketOfferingFromJson(String string) {
        // TODO Auto-generated method stub
        throw new UnsupportedOperationException("Unimplemented method 'internalTicketOfferingFromJson'");
    }

    public static String internalTicketOfferingToJson(List<InternalTicketOffering> ticketOfferings) {
        throw new UnsupportedOperationException("Unimplemented method 'internalTicketOfferintToJson'");
    }

    public static String externalTicketOfferingToJson(List<ExternalTicketOffering> ticketOfferings) {
        throw new UnsupportedOperationException("Unimplemented method 'externalTicketOfferintToJson'");
    }
}
