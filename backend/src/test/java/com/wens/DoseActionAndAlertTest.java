package com.wens;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyBoolean;
import static org.mockito.ArgumentMatchers.anyMap;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.ArgumentMatchers.argThat;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.wens.service.MissedDoseService;
import com.wens.service.PushService;
import java.time.Clock;
import java.time.LocalDateTime;
import java.util.Collection;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.mock.mockito.MockBean;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.request.MockHttpServletRequestBuilder;

@SpringBootTest(properties = {
        "spring.datasource.url=jdbc:h2:mem:doses;MODE=MySQL;DATABASE_TO_LOWER=TRUE",
        "spring.datasource.username=sa",
        "spring.datasource.password=",
        "spring.flyway.enabled=true",
        "spring.jpa.hibernate.ddl-auto=none"
})
@AutoConfigureMockMvc
class DoseActionAndAlertTest {

    @Autowired MockMvc mvc;
    @Autowired ObjectMapper json;
    @Autowired JdbcTemplate jdbc;
    @Autowired MissedDoseService missed;
    @Autowired Clock clock;
    @MockBean PushService push;

    private JsonNode call(MockHttpServletRequestBuilder req, String token, String body, int expected) throws Exception {
        req.header("Authorization", "Bearer " + token);
        if (body != null) req.contentType(MediaType.APPLICATION_JSON).content(body);
        String res = mvc.perform(req).andExpect(status().is(expected)).andReturn().getResponse().getContentAsString();
        return res.isEmpty() ? null : json.readTree(res);
    }

    private String register(String email, String role) throws Exception {
        String body = """
                {"fullName":"User","email":"%s","password":"password123","role":"%s"}""".formatted(email, role);
        String res = mvc.perform(post("/api/auth/register").contentType(MediaType.APPLICATION_JSON).content(body))
                .andExpect(status().isCreated()).andReturn().getResponse().getContentAsString();
        return json.readTree(res).get("token").asText();
    }

    /** A patient with a medicine, one caregiver and one linked patient device. */
    private record Setup(String caregiver, String device, long patientId, long scheduleId) { }

    private Setup setup(String prefix) throws Exception {
        String cg = register(prefix + "-cg@example.com", "CAREGIVER");
        String device = register(prefix + "-pt@example.com", "PATIENT");
        long pid = call(post("/api/patients"), cg, "{\"fullName\":\"Hassan\"}", 201).get("id").asLong();
        String code = call(post("/api/patients/" + pid + "/invite-code"), cg, null, 200).get("code").asText();
        call(post("/api/link"), device, "{\"code\":\"" + code + "\"}", 200);
        JsonNode med = call(post("/api/patients/" + pid + "/medications"), cg,
                "{\"name\":\"Donepezil\",\"dosage\":\"5 mg\",\"schedules\":[{\"timeOfDay\":\"08:00\"}]}", 201);
        return new Setup(cg, device, pid, med.get("schedules").get(0).get("id").asLong());
    }

    private long dose(Setup s, LocalDateTime at) {
        jdbc.update("INSERT INTO dose_log (schedule_id, scheduled_at, status) VALUES (?, ?, 'PENDING')", s.scheduleId(), at);
        return jdbc.queryForObject("SELECT id FROM dose_log WHERE schedule_id = ? AND scheduled_at = ?", Long.class,
                s.scheduleId(), at);
    }

    private LocalDateTime minutesAgo(int m) {
        return LocalDateTime.now(clock).minusMinutes(m).withSecond(0).withNano(0);
    }

    private String doseStatus(long doseId) {
        return jdbc.queryForObject("SELECT status FROM dose_log WHERE id = ?", String.class, doseId);
    }

    @Test
    void patientTakesADoseAndTheUserIsSaved() throws Exception {
        Setup s = setup("a1");
        long id = dose(s, minutesAgo(5));
        JsonNode r = call(post("/api/doses/" + id + "/action"), s.device(), "{\"action\":\"TAKEN\"}", 200);
        assertEquals("TAKEN", r.get("status").asText());
        assertEquals(1, jdbc.queryForObject("SELECT COUNT(*) FROM dose_log WHERE id = ? AND action_by IS NOT NULL AND action_at IS NOT NULL",
                Integer.class, id));
        // a final status cannot be changed
        call(post("/api/doses/" + id + "/action"), s.device(), "{\"action\":\"SKIPPED\"}", 409);
        call(post("/api/doses/" + id + "/action"), s.device(), "{\"action\":\"TAKEN\"}", 409);
    }

    @Test
    void skipAndSnoozeLimit() throws Exception {
        Setup s = setup("a2");
        long skipped = dose(s, minutesAgo(1));
        call(post("/api/doses/" + skipped + "/action"), s.device(), "{\"action\":\"SKIPPED\"}", 200);
        assertEquals("SKIPPED", doseStatus(skipped));

        long snoozed = dose(s, minutesAgo(2));
        for (int i = 1; i <= 3; i++) {
            JsonNode r = call(post("/api/doses/" + snoozed + "/action"), s.device(), "{\"action\":\"SNOOZE\"}", 200);
            assertEquals(i, r.get("snoozeCount").asInt());
            assertEquals("PENDING", r.get("status").asText());
        }
        call(post("/api/doses/" + snoozed + "/action"), s.device(), "{\"action\":\"SNOOZE\"}", 409);
        call(post("/api/doses/" + snoozed + "/action"), s.device(), "{\"action\":\"TAKEN\"}", 200);
    }

    @Test
    void queuedOfflineActionKeepsItsTimeButNeverTheFuture() throws Exception {
        Setup s = setup("a3");
        long id = dose(s, minutesAgo(20));
        LocalDateTime phoneTime = minutesAgo(15);
        call(post("/api/doses/" + id + "/action"), s.device(),
                "{\"action\":\"TAKEN\",\"actionAt\":\"" + phoneTime + "\"}", 200);
        assertEquals(1, jdbc.queryForObject("SELECT COUNT(*) FROM dose_log WHERE id = ? AND action_at = ?", Integer.class, id, phoneTime));

        long future = dose(s, minutesAgo(10));
        call(post("/api/doses/" + future + "/action"), s.device(),
                "{\"action\":\"TAKEN\",\"actionAt\":\"" + LocalDateTime.now(clock).plusDays(2) + "\"}", 200);
        assertEquals(0, jdbc.queryForObject("SELECT COUNT(*) FROM dose_log WHERE id = ? AND action_at > ?", Integer.class,
                future, LocalDateTime.now(clock).plusMinutes(1)));
    }

    @Test
    void onlyLinkedUsersCanAct() throws Exception {
        Setup s = setup("a4");
        String stranger = register("a4-stranger@example.com", "CAREGIVER");
        long id = dose(s, minutesAgo(5));
        call(post("/api/doses/" + id + "/action"), stranger, "{\"action\":\"TAKEN\"}", 404);
        call(post("/api/doses/9999999/action"), s.caregiver(), "{\"action\":\"TAKEN\"}", 404);
        call(post("/api/doses/" + id + "/action"), s.caregiver(), "{\"action\":\"BAD\"}", 400);
        // a caregiver can record the dose as given
        call(post("/api/doses/" + id + "/action"), s.caregiver(), "{\"action\":\"TAKEN\"}", 200);
    }

    @Test
    void overdueDosesBecomeMissedAndAlertTheCaregivers() throws Exception {
        Setup s = setup("m1");
        call(post("/api/devices"), s.caregiver(), "{\"fcmToken\":\"token-caregiver-m1\"}", 204);
        call(post("/api/devices"), s.device(), "{\"fcmToken\":\"token-patient-m1\"}", 204);

        long late = dose(s, minutesAgo(31));
        long recent = dose(s, minutesAgo(10));
        long snoozedOnce = dose(s, minutesAgo(35));     // deadline is 40 minutes after the scheduled time
        call(post("/api/doses/" + snoozedOnce + "/action"), s.device(), "{\"action\":\"SNOOZE\"}", 200);
        long acted = dose(s, minutesAgo(90));
        call(post("/api/doses/" + acted + "/action"), s.device(), "{\"action\":\"TAKEN\"}", 200);

        assertEquals(1, missed.markMissed());
        assertEquals("MISSED", doseStatus(late));
        assertEquals("PENDING", doseStatus(recent));
        assertEquals("PENDING", doseStatus(snoozedOnce));
        assertEquals("TAKEN", doseStatus(acted));
        // running the job again does nothing
        assertEquals(0, missed.markMissed());

        // The caregiver gets the push, the patient device does not.
        verify(push).send(argThat((Collection<String> t) -> t.contains("token-caregiver-m1") && !t.contains("token-patient-m1")),
                anyString(), anyString(), anyMap(), anyBoolean());

        JsonNode inbox = call(get("/api/patients/" + s.patientId() + "/alerts"), s.caregiver(), null, 200);
        assertEquals(1, inbox.size());
        assertEquals("MISSED_DOSE", inbox.get(0).get("type").asText());
        assertEquals("OPEN", inbox.get(0).get("status").asText());

        long alertId = inbox.get(0).get("id").asLong();
        call(post("/api/alerts/" + alertId + "/ack"), s.device(), null, 403);
        call(post("/api/alerts/" + alertId + "/ack"), register("m1-other@example.com", "CAREGIVER"), null, 404);
        JsonNode acked = call(post("/api/alerts/" + alertId + "/ack"), s.caregiver(), null, 200);
        assertEquals("ACKNOWLEDGED", acked.get("status").asText());
        call(get("/api/patients/" + s.patientId() + "/alerts"), s.device(), null, 403);
    }

    @Test
    void aMissedDoseCanStillBeRecordedAsGiven() throws Exception {
        Setup s = setup("m2");
        long id = dose(s, minutesAgo(45));
        missed.markMissed();
        assertEquals("MISSED", doseStatus(id));
        call(post("/api/doses/" + id + "/action"), s.caregiver(), "{\"action\":\"SKIPPED\"}", 409);
        call(post("/api/doses/" + id + "/action"), s.caregiver(), "{\"action\":\"TAKEN\"}", 200);
        assertEquals("TAKEN", doseStatus(id));
    }

    @Test
    void caregiverWithoutTokenStillGetsTheAlert() throws Exception {
        Setup s = setup("m3");
        dose(s, minutesAgo(60));
        missed.markMissed();
        verify(push, never()).send(any(), anyString(), anyString(), anyMap(), anyBoolean());
        assertEquals(1, call(get("/api/patients/" + s.patientId() + "/alerts"), s.caregiver(), null, 200).size());
    }

    @Test
    void deviceTokenIsRegisteredOnceAndMovesToTheLastUser() throws Exception {
        String a = register("d1@example.com", "CAREGIVER");
        String b = register("d2@example.com", "CAREGIVER");
        call(post("/api/devices"), a, "{\"fcmToken\":\"shared-phone-token\"}", 204);
        call(post("/api/devices"), a, "{\"fcmToken\":\"shared-phone-token\"}", 204);
        call(post("/api/devices"), b, "{\"fcmToken\":\"shared-phone-token\"}", 204);
        assertEquals(1, jdbc.queryForObject("SELECT COUNT(*) FROM device_token WHERE fcm_token = 'shared-phone-token'", Integer.class));
        call(post("/api/devices"), b, "{\"fcmToken\":\"\"}", 400);
    }

    @Test
    void logoutRemovesOnlyTheTokenOfThatUser() throws Exception {
        String a = register("d3@example.com", "CAREGIVER");
        String b = register("d4@example.com", "CAREGIVER");
        call(post("/api/devices"), a, "{\"fcmToken\":\"token-of-a\"}", 204);
        call(delete("/api/devices/token-of-a"), b, null, 204);
        assertEquals(1, jdbc.queryForObject("SELECT COUNT(*) FROM device_token WHERE fcm_token = 'token-of-a'", Integer.class));
        call(delete("/api/devices/token-of-a"), a, null, 204);
        assertEquals(0, jdbc.queryForObject("SELECT COUNT(*) FROM device_token WHERE fcm_token = 'token-of-a'", Integer.class));
    }
}
