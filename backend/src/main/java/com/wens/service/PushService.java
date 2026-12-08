package com.wens.service;

import java.util.Collection;
import java.util.Map;

/** Sends a push message to devices. The FCM client plugs in here once the Firebase project exists. */
public interface PushService {

    /** @param highPriority true for SOS, so battery optimization does not delay it (BR-08) */
    void send(Collection<String> tokens, String title, String body, Map<String, String> data, boolean highPriority);
}
