package com.wens.service;

import java.util.Collection;
import java.util.Map;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.boot.autoconfigure.condition.ConditionalOnMissingBean;
import org.springframework.stereotype.Service;

/** Used until FCM is configured: it only writes the message to the log. */
@Service
@ConditionalOnMissingBean(value = PushService.class, ignored = LoggingPushService.class)
public class LoggingPushService implements PushService {

    private static final Logger log = LoggerFactory.getLogger(LoggingPushService.class);

    @Override
    public void send(Collection<String> tokens, String title, String body, Map<String, String> data, boolean highPriority) {
        log.info("Push to {} device(s) [{}]: {} - {}", tokens.size(), highPriority ? "high" : "normal", title, body);
    }
}
