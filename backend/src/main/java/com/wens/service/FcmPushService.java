package com.wens.service;

import com.google.auth.oauth2.GoogleCredentials;
import com.google.firebase.FirebaseApp;
import com.google.firebase.FirebaseOptions;
import com.google.firebase.messaging.AndroidConfig;
import com.google.firebase.messaging.BatchResponse;
import com.google.firebase.messaging.FirebaseMessaging;
import com.google.firebase.messaging.FirebaseMessagingException;
import com.google.firebase.messaging.MessagingErrorCode;
import com.google.firebase.messaging.MulticastMessage;
import com.google.firebase.messaging.Notification;
import com.google.firebase.messaging.SendResponse;
import com.wens.repository.DeviceTokenRepository;
import jakarta.annotation.PostConstruct;
import java.io.FileInputStream;
import java.io.IOException;
import java.io.InputStream;
import java.util.ArrayList;
import java.util.Collection;
import java.util.List;
import java.util.Map;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.autoconfigure.condition.ConditionalOnExpression;
import org.springframework.stereotype.Service;

/** Sends the push messages through Firebase Cloud Messaging. Active when a service account file is configured. */
@Service
@ConditionalOnExpression("!'${wens.fcm.credentials-file:}'.isEmpty()")
public class FcmPushService implements PushService {

    private static final Logger log = LoggerFactory.getLogger(FcmPushService.class);
    /** FCM accepts at most 500 tokens in one multicast. */
    static final int BATCH = 500;

    private final String credentialsFile;
    private final DeviceTokenRepository tokens;
    private FirebaseMessaging messaging;

    public FcmPushService(@Value("${wens.fcm.credentials-file}") String credentialsFile, DeviceTokenRepository tokens) {
        this.credentialsFile = credentialsFile;
        this.tokens = tokens;
    }

    @PostConstruct
    void init() throws IOException {
        try (InputStream in = new FileInputStream(credentialsFile)) {
            FirebaseOptions options = FirebaseOptions.builder().setCredentials(GoogleCredentials.fromStream(in)).build();
            FirebaseApp app = FirebaseApp.getApps().isEmpty() ? FirebaseApp.initializeApp(options) : FirebaseApp.getInstance();
            this.messaging = FirebaseMessaging.getInstance(app);
        }
    }

    @Override
    public void send(Collection<String> targets, String title, String body, Map<String, String> data, boolean highPriority) {
        List<String> all = new ArrayList<>(targets);
        for (int i = 0; i < all.size(); i += BATCH) {
            sendBatch(all.subList(i, Math.min(i + BATCH, all.size())), title, body, data, highPriority);
        }
    }

    private void sendBatch(List<String> batch, String title, String body, Map<String, String> data, boolean highPriority) {
        try {
            BatchResponse r = messaging.sendEachForMulticast(build(batch, title, body, data, highPriority));
            removeDeadTokens(batch, r.getResponses());
            log.info("Push [{}]: {} sent, {} failed", highPriority ? "high" : "normal", r.getSuccessCount(), r.getFailureCount());
        } catch (FirebaseMessagingException | RuntimeException e) {
            // A push failure must not undo the alert that caused it; the alert stays in the inbox.
            log.error("Push failed", e);
        }
    }

    static MulticastMessage build(List<String> batch, String title, String body, Map<String, String> data, boolean highPriority) {
        return MulticastMessage.builder()
                .addAllTokens(batch)
                .setNotification(Notification.builder().setTitle(title).setBody(body).build())
                .putAllData(data)
                .setAndroidConfig(AndroidConfig.builder()
                        .setPriority(highPriority ? AndroidConfig.Priority.HIGH : AndroidConfig.Priority.NORMAL)
                        .build())
                .build();
    }

    /** UNREGISTERED means the app was removed or reinstalled, so the token is deleted. */
    private void removeDeadTokens(List<String> batch, List<SendResponse> responses) {
        List<String> dead = new ArrayList<>();
        for (int i = 0; i < responses.size(); i++) {
            SendResponse sr = responses.get(i);
            if (!sr.isSuccessful() && sr.getException() != null
                    && sr.getException().getMessagingErrorCode() == MessagingErrorCode.UNREGISTERED) {
                dead.add(batch.get(i));
            }
        }
        if (!dead.isEmpty()) {
            tokens.deleteByFcmTokenIn(dead);
        }
    }
}
