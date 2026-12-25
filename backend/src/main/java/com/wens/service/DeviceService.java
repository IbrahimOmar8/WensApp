package com.wens.service;

import com.wens.dto.AlertDtos.DeviceRequest;
import com.wens.entity.DeviceToken;
import com.wens.repository.DeviceTokenRepository;
import com.wens.security.AuthUser;
import java.time.Clock;
import java.time.LocalDateTime;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@Transactional
public class DeviceService {

    private final DeviceTokenRepository tokens;
    private final Clock clock;

    public DeviceService(DeviceTokenRepository tokens, Clock clock) {
        this.tokens = tokens;
        this.clock = clock;
    }

    /** Registers the FCM token of this phone for the signed-in user. Calling it again only refreshes it. */
    public void register(AuthUser user, DeviceRequest r) {
        LocalDateTime now = LocalDateTime.now(clock);
        String platform = r.platform() == null || r.platform().isBlank() ? "ANDROID" : r.platform();
        tokens.findByFcmToken(r.fcmToken()).ifPresentOrElse(
                t -> t.assign(user.id(), platform, now),
                () -> tokens.save(new DeviceToken(user.id(), r.fcmToken(), platform, now)));
    }

    /** Removes the token of this phone when the user logs out, so the next user does not get the previous user's alerts. */
    public void unregister(AuthUser user, String fcmToken) {
        tokens.findByFcmToken(fcmToken).filter(t -> t.getUserId().equals(user.id())).ifPresent(tokens::delete);
    }
}
