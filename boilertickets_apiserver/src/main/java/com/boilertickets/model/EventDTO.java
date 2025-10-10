package com.boilertickets.model;

import java.util.ArrayList;
import java.util.UUID;

import com.boilertickets.events.api.model.EventCreate;

import java.time.*;

public class EventDTO {
    private java.util.UUID _EventID; // assigned at creation; should never change
    private EventType eventType; // false if public event; true if private event
    private String name;
    private int nURLS;
    private ArrayList<String> urlList; // list of urls to ticket pages
    private LocalDate eventDate;
    private LocalTime startTime;
    private double latitude;
    private double longitude;
    private String description;

    // if anyone thinks a bool would be easier than just do that ig
    public enum EventType {
        PUBLIC,
        PRIVATE;
    }

    public EventDTO(String name, EventType eventType, LocalDate eventDate, LocalTime startTime,
            ArrayList<String> urlList) {
        this.eventType = eventType;
        this.name = name;
        this.urlList = urlList;
        this.eventDate = eventDate;
        this.startTime = startTime;
        this.nURLS = urlList.size();
        _EventID = UUID.randomUUID();
    }

    public java.util.UUID getEventID() {
        return _EventID;
    }

    public void setEventID(java.util.UUID _EventID) {
        this._EventID = _EventID;
    }

    public EventType getEventType() {
        return eventType;
    }

    /*
     * priv only has two states: usuers can turn private event public, or public
     * event private
     */
    public void flipEventType() {
        if (eventType == EventType.PUBLIC) {
            eventType = EventType.PRIVATE;
        } else {
            eventType = EventType.PUBLIC;
        }
    }

    public ArrayList<String> getURLList() {
        return urlList;
    }

    public String getEventURL(int n) {
        return urlList.get(n);
    }

    public void addURL(String url) {
        urlList.add(url);
        nURLS++;
    }

    public int getNURLS() {
        return nURLS;
    }

    public String getName() {
        return name;
    }

    public void setName(String name) {
        this.name = name;
    }

    public LocalTime getStartTime() {
        return startTime;
    }

    public void setStartTime(LocalTime startTime) {
        this.startTime = startTime;
    }

    public LocalDate getEventDate() {
        return eventDate;
    }

    public void setEventDate(LocalDate eventDate) {
        this.eventDate = eventDate;
    }

    public EventDTO(EventCreate ec) {
        this.name = ec.getName();
        this.description = ec.getDescription();
        this.eventDate = ec.getDateTime().toLocalDate();
        this.startTime = ec.getDateTime().toLocalTime();
        this._EventID = UUID.randomUUID();
        this.urlList = new ArrayList<String>();
        this.nURLS = 0;
        this.eventType = ec.getPrivate() ? EventType.PRIVATE : EventType.PUBLIC;
    }
}
