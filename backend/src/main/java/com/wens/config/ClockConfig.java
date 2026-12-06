package com.wens.config;

import java.time.Clock;
import java.time.ZoneId;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

/** Doses are scheduled in the local time of the patient, so the server uses one configured zone. */
@Configuration
public class ClockConfig {

    @Bean
    Clock clock(@Value("${wens.timezone:Africa/Cairo}") String zone) {
        return Clock.system(ZoneId.of(zone));
    }
}
