package com.boilertickets.contacts;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/contacts")
public class ContactsController {

    private final ContactsService contactsService;

    @Autowired
    public ContactsController(ContactsService contactsService) {
        this.contactsService = contactsService;
    }

    @PostMapping("/getUuidsByPhoneNumbers")
    public ResponseEntity<List<UUID>> getUuidsByPhoneNumbers(@RequestBody UserContactsRequest request) {
        return ResponseEntity.ok(contactsService.getUuidsByPhoneNumbers(request.getPhoneNumbers()));
    }
}
