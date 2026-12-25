package com.wens;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.mockito.ArgumentMatchers.anyMap;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.ArgumentMatchers.argThat;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.verify;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.wens.service.LocationService;
import com.wens.service.PushService;
import java.time.Clock;
import java.time.LocalDate;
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
        "spring.datasource.url=jdbc:h2:mem:sprint4;MODE=MySQL;DATABASE_TO_LOWER=TRUE",
        "spring.datasource.username=sa",
        "spring.datasource.password=",
        "spring.flyway.enabled=true",
        "spring.jpa.hibernate.ddl-auto=none"
})
@AutoConfigureMockMvc
class LocationSosReportTest {

    @Autowired MockMvc mvc;
    @Autowired ObjectMapper json;
    @Autowired JdbcTemplate jdbc;
    @Autowired LocationService locationService;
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

    private record Setup(String caregiver, String device, long patientId, long scheduleId) { }

    private Setup setup(String prefix) throws Exception {
        String cg = register(prefix + "-cg@example.com", "CAREGIVER");
        String device = register(prefix + "-pt@example.com", "PATIENT");
        long pid = call(post("/api/patients"), cg, "{\"fullName\":\"Hassan\"}", 201).get("id").asLong();
        String code = call(post("/api/patients/" + pid + "/invite-code"), cg, null, 200).get("code").asText();
        call(post("/api/link"), device, "{\"code\":\"" + code + "\"}", 200);
        call(post("/api/devices"), cg, "{\"fcmToken\":\"cg-" + prefix + "\"}", 204);
        JsonNode med = call(post("/api/patients/" + pid + "/medications"), cg,
                "{\"name\":\"Donepezil\",\"dosage\":\"5 mg\",\"schedules\":[{\"timeOfDay\":\"08:00\"}]}", 201);
        return new Setup(cg, device, pid, med.get("schedules").get(0).get("id").asLong());
    }

    private void dose(Setup s, LocalDateTime at, String status) {
        jdbc.update("INSERT INTO dose_log (schedule_id, scheduled_at, status) VALUES (?, ?, ?)", s.scheduleId(), at, status);
    }

    @Test
    void patientSendsLocationAndCaregiverReadsTheLatest() throws Exception {
        Setup s = setup("l1");
        call(get("/api/patients/" + s.patientId() + "/location/latest"), s.caregiver(), null, 404);   // nothing yet

        call(post("/api/patients/" + s.patientId() + "/location"), s.device(),
                "{\"latitude\":30.0444,\"longitude\":31.2357,\"batteryLevel\":80}", 204);
        call(post("/api/patients/" + s.patientId() + "/location"), s.device(),
                "{\"latitude\":30.05,\"longitude\":31.24,\"batteryLevel\":79}", 204);

        JsonNode latest = call(get("/api/patients/" + s.patientId() + "/location/latest"), s.caregiver(), null, 200);
        assertEquals(30.05, latest.get("latitude").asDouble(), 0.0001);
        assertEquals(79, latest.get("batteryLevel").asInt());
    }

    @Test
    void locationRules() throws Exception {
        Setup s = setup("l2");
        String path = "/api/patients/" + s.patientId() + "/location";
        call(post(path), s.caregiver(), "{\"latitude\":30,\"longitude\":31}", 403);       // caregivers do not send
        call(post(path), s.device(), "{\"latitude\":120,\"longitude\":31}", 400);          // out of range
        call(get(path + "/latest"), s.device(), null, 403);                                // the device does not read
        String other = register("l2-other@example.com", "CAREGIVER");
        call(get(path + "/latest"), other, null, 404);                                     // not linked
    }

    @Test
    void oldLocationsAreRemoved() throws Exception {
        Setup s = setup("l3");
        jdbc.update("INSERT INTO location_record (patient_id, latitude, longitude, recorded_at) VALUES (?, 30, 31, ?)",
                s.patientId(), LocalDateTime.now(clock).minusDays(8));
        call(post("/api/patients/" + s.patientId() + "/location"), s.device(), "{\"latitude\":30,\"longitude\":31}", 204);
        assertEquals(1, locationService.purgeOld());
        assertEquals(1, jdbc.queryForObject("SELECT COUNT(*) FROM location_record WHERE patient_id = ?", Integer.class, s.patientId()));
    }

    @Test
    void sosCreatesAnAlertAndAHighPriorityPush() throws Exception {
        Setup s = setup("s1");
        JsonNode alert = call(post("/api/patients/" + s.patientId() + "/sos"), s.device(),
                "{\"latitude\":30.0444,\"longitude\":31.2357}", 201);
        assertEquals("SOS", alert.get("type").asText());

        verify(push).send(argThat((Collection<String> t) -> t.contains("cg-s1")), eq("SOS"), anyString(),
                argThat(m -> "SOS".equals(m.get("type")) && "30.0444".equals(m.get("lat"))), eq(true));

        JsonNode inbox = call(get("/api/patients/" + s.patientId() + "/alerts"), s.caregiver(), null, 200);
        assertEquals("SOS", inbox.get(0).get("type").asText());
        // the location of the SOS is also the last known location
        assertEquals(30.0444, call(get("/api/patients/" + s.patientId() + "/location/latest"), s.caregiver(), null, 200)
                .get("latitude").asDouble(), 0.0001);
    }

    @Test
    void sosWorksWithoutALocationAndOnlyFromThePatientDevice() throws Exception {
        Setup s = setup("s2");
        call(post("/api/patients/" + s.patientId() + "/sos"), s.device(), null, 201);
        call(post("/api/patients/" + s.patientId() + "/sos"), s.caregiver(), "{}", 403);
        verify(push).send(argThat((Collection<String> t) -> t.contains("cg-s2")), eq("SOS"), anyString(), anyMap(), eq(true));
    }

    @Test
    void adherenceReportCountsDosesPerMedicineAndDay() throws Exception {
        Setup s = setup("r1");
        LocalDate d1 = LocalDate.now(clock).minusDays(2);
        LocalDate d2 = LocalDate.now(clock).minusDays(1);
        dose(s, d1.atTime(8, 0), "TAKEN");
        dose(s, d2.atTime(8, 0), "TAKEN");
        // the unique key is (schedule, time), so use a second time on the second day
        dose(s, d2.atTime(9, 0), "MISSED");
        dose(s, d1.atTime(9, 0), "SKIPPED");
        dose(s, LocalDate.now(clock).plusDays(1).atTime(8, 0), "PENDING");   // future, not counted

        JsonNode r = call(get("/api/patients/" + s.patientId() + "/reports/adherence?from=" + d1 + "&to=" + LocalDate.now(clock)),
                s.caregiver(), null, 200);
        assertEquals(2, r.get("totals").get("taken").asInt());
        assertEquals(1, r.get("totals").get("skipped").asInt());
        assertEquals(1, r.get("totals").get("missed").asInt());
        assertEquals(50, r.get("percent").asInt());
        assertEquals(1, r.get("medications").size());
        assertEquals("Donepezil", r.get("medications").get(0).get("name").asText());
        assertEquals(2, r.get("days").size());
        assertEquals(50, r.get("days").get(1).get("percent").asInt());   // day 2: 1 taken, 1 missed
    }

    @Test
    void reportRules() throws Exception {
        Setup s = setup("r2");
        String base = "/api/patients/" + s.patientId() + "/reports/adherence";
        call(get(base + "?from=2030-02-01&to=2030-01-01"), s.caregiver(), null, 400);
        call(get(base + "?from=2029-01-01&to=2030-01-01"), s.caregiver(), null, 400);   // longer than 92 days
        call(get(base), s.device(), null, 403);
        JsonNode empty = call(get(base), s.caregiver(), null, 200);                    // default: last 7 days
        assertEquals(0, empty.get("percent").asInt());
    }
}
