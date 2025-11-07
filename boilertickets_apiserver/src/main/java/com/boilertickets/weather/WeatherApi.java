package com.boilertickets.weather;

import com.boilertickets.events.EventDB;
import com.boilertickets.events.EventDBPostgres;
import com.boilertickets.model.Event; // Importing Event model
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.client.RestTemplate;

import java.util.Optional;
import java.util.UUID;

/**
 * Controller for handling weather API requests.
 */
@RestController
@RequestMapping("/api/weather") // Base path for weather API
public class WeatherApi {

    Logger l = LoggerFactory.getLogger(WeatherApi.class);

    private static final EventDB eventDB = EventDBPostgres.getInstance().orElse(null);

    private static final String googleApiKey = "YOUR_GOOGLE_WEATHER_API_KEY_HERE";

    //private static final String googleApiKey = System.getenv("GOOGLE_WEATHER_API_KEY");

    /**
     * API endpoint to get weather for a specific event.
     * Accessible via GET request to /api/weather/{eventId}
     *
     * @param eventId The UUID of the event, extracted from the URL path
     * @return A ResponseEntity containing the raw JSON weather data or an error message
     */
    @GetMapping("/{eventId}")
    public ResponseEntity<String> getWeatherForEvent(@PathVariable UUID eventId) {

        if (eventDB == null) {
            l.error("Could not build db connection");
            return ResponseEntity.status(HttpStatus.SERVICE_UNAVAILABLE).body("Database not available");
        }

        if (googleApiKey == null || googleApiKey.isEmpty()) {
            l.error("GOOGLE_WEATHER_API_KEY environment variable not set");
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body("Weather service is not configured");
        }

        try {
            // We can still get the event to make sure it exists
            Optional<Event> opEvent = eventDB.getEventByID(eventId);

            if (opEvent.isEmpty()) {
                l.warn("Weather request for unknown eventId: {}", eventId);
                return ResponseEntity.status(HttpStatus.NOT_FOUND).body("Event not found with id " + eventId);
            }

            // Get latitude and longitude from the eventDB using the new methods
            Optional<Double> opLatitude = eventDB.getEventLatitude(eventId);
            Optional<Double> opLongitude = eventDB.getEventLongitude(eventId);

            if (opLatitude.isEmpty() || opLongitude.isEmpty()) {
                l.error("Could not retrieve lat/lon for eventId: {}", eventId);
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body("Could not retrieve event location");
            }

            double latitude = opLatitude.get();
            double longitude = opLongitude.get();


            // Build the Google Weather API URL
            String weatherApiUrl = String.format(
                    "https://api.google-weather-placeholder.com/v1/forecast?lat=%f&lon=%f&key=%s",
                    latitude, longitude, googleApiKey
            );
            
            l.info("Fetching weather for eventId {} from URL: {}", eventId, weatherApiUrl);

            // Make the external API call
            RestTemplate restTemplate = new RestTemplate();
            ResponseEntity<String> weatherResponse = restTemplate.getForEntity(weatherApiUrl, String.class);

            return ResponseEntity.ok(weatherResponse.getBody());

        } catch (Exception e) {
            l.error("Error fetching weather for eventId {}: {}", eventId, e.getMessage());
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body("An error occurred while fetching weather data: " + e.getMessage());
        }
    }
}