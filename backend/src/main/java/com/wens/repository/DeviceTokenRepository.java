package com.wens.repository;

import com.wens.entity.DeviceToken;
import java.util.Collection;
import java.util.List;
import java.util.Optional;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.data.jpa.repository.JpaRepository;

public interface DeviceTokenRepository extends JpaRepository<DeviceToken, Long> {
    Optional<DeviceToken> findByFcmToken(String fcmToken);
    List<DeviceToken> findByUserIdIn(Collection<Long> userIds);

    /** Tokens that FCM reports as no longer valid (the app was removed or reinstalled). */
    @Transactional
    void deleteByFcmTokenIn(Collection<String> tokens);
}
