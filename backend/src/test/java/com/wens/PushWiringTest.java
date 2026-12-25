package com.wens;

import static org.junit.jupiter.api.Assertions.assertInstanceOf;

import com.wens.service.LoggingPushService;
import com.wens.service.PushService;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;

/** Without a Firebase service account file the app must still start and fall back to logging. */
@SpringBootTest(properties = {
        "spring.datasource.url=jdbc:h2:mem:push;MODE=MySQL;DATABASE_TO_LOWER=TRUE",
        "spring.datasource.username=sa",
        "spring.datasource.password=",
        "spring.flyway.enabled=true",
        "spring.jpa.hibernate.ddl-auto=none"
})
class PushWiringTest {

    @Autowired PushService push;

    @Test
    void loggingIsUsedWhenFcmIsNotConfigured() {
        assertInstanceOf(LoggingPushService.class, push);
    }
}
