package com.boilertickets.model;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.UUID;
import java.time.OffsetDateTime;

public class Notification {
    private UUID _EventID;
    private UUID _UserID;
    private OffsetDateTime prefTime;
    private String message;

    public Notification(ResultSet rs) throws SQLException {
        this._EventID = (UUID) rs.getObject("event_id");
        this._UserID = (UUID) rs.getObject("user_id");
        this.prefTime = (OffsetDateTime) rs.getObject("send_time");
        this.message = rs.getString("message");
    }

    public UUID getEventId() {
        return _EventID;
    }

    public UUID getUserId() {
        return _UserID;
    }

    public OffsetDateTime getSendTime() {
        return prefTime;
    }

    public String getMessage() {
        return message;
    }

}
