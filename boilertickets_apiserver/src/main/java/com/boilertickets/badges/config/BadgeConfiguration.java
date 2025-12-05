package com.boilertickets.badges.config;

import com.boilertickets.badges.BadgeDB;
import com.boilertickets.badges.BadgeDBPostgres;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

@Configuration
public class BadgeConfiguration {

    @Bean
    public BadgeDB badgeDB() {
        return BadgeDBPostgres.getInstance().orElseThrow();
    }
}
