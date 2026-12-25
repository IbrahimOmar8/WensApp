package com.wens.entity;

import jakarta.persistence.*;
import java.time.LocalDateTime;

@Entity
@Table(name = "device_token")
public class DeviceToken {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "user_id", nullable = false)
    private Long userId;

    @Column(name = "fcm_token", nullable = false, unique = true)
    private String fcmToken;

    @Column(nullable = false)
    private String platform = "ANDROID";

    @Column(name = "updated_at", nullable = false)
    private LocalDateTime updatedAt;

    protected DeviceToken() { }

    public DeviceToken(Long userId, String fcmToken, String platform, LocalDateTime now) {
        this.userId = userId;
        this.fcmToken = fcmToken;
        this.platform = platform;
        this.updatedAt = now;
    }

    /** A token moves to the user who logged in last on that phone. */
    public void assign(Long userId, String platform, LocalDateTime now) {
        this.userId = userId;
        this.platform = platform;
        this.updatedAt = now;
    }

    public Long getUserId() { return userId; }
    public String getFcmToken() { return fcmToken; }
}
