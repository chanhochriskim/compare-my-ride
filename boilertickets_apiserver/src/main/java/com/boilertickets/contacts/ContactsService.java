package com.boilertickets.contacts;

import com.boilertickets.auth.services.AuthDBConn;
import com.boilertickets.contacts.api.model.ContactInfo;
import com.boilertickets.model.User;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.stream.Collectors;

@Service
public class ContactsService {

    private final AuthDBConn authDBConn;

    @Autowired
    public ContactsService(AuthDBConn authDBConn) {
        this.authDBConn = authDBConn;
    }

    public List<ContactInfo> getUsersByPhoneNumbers(List<String> phoneNumbers) {
        List<User> users = authDBConn.getUsersByPhoneNumbers(phoneNumbers);
        return users.stream()
                .map(user -> {
                    ContactInfo contactInfo = new ContactInfo();
                    contactInfo.setUsername(user.getUsername());
                    contactInfo.setFirstName(user.getFirstName());
                    contactInfo.setLastName(user.getLastName());
                    return contactInfo;
                })
                .collect(Collectors.toList());
    }
}
