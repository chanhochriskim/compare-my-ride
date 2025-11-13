package com.boilertickets.contacts;

import com.boilertickets.contacts.api.ContactsApi;
import com.boilertickets.contacts.api.model.ContactInfo;
import com.boilertickets.contacts.api.model.UserContactsRequest;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RestController;

import jakarta.validation.Valid;
import java.util.List;

@RestController
public class ContactsAPI implements ContactsApi {

    private final ContactsService contactsService;

    @Autowired
    public ContactsAPI(ContactsService contactsService) {
        this.contactsService = contactsService;
    }

    @Override
    public ResponseEntity<List<ContactInfo>> contactsGetUsersByPhoneNumbersPost(@Valid @RequestBody UserContactsRequest userContactsRequest) {
        return ResponseEntity.ok(contactsService.getUsersByPhoneNumbers(userContactsRequest.getPhoneNumbers()));
    }
}
