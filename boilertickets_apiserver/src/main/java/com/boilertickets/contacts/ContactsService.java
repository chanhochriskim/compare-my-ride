package com.boilertickets.contacts;

import com.boilertickets.auth.services.AuthDBConn;
import com.boilertickets.model.User;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.UUID;
import java.util.stream.Collectors;

@Service
public class ContactsService {

    private final AuthDBConn authDBConn;

    @Autowired
    public ContactsService(AuthDBConn authDBConn) {
        this.authDBConn = authDBConn;
    }

    public List<UUID> getUuidsByPhoneNumbers(List<String> phoneNumbers) {
        List<User> users = authDBConn.getUsersByPhoneNumbers(phoneNumbers);
        return users.stream()
                .map(User::getUserId)
                .collect(Collectors.toList());
    }
}
