package com.wens;

import static org.hamcrest.Matchers.hasSize;
import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import java.time.DayOfWeek;
import java.time.LocalDate;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.request.MockHttpServletRequestBuilder;

@SpringBootTest(properties = {
        "spring.datasource.url=jdbc:h2:mem:medication;MODE=MySQL;DATABASE_TO_LOWER=TRUE",
        "spring.datasource.username=sa",
        "spring.datasource.password=",
        "spring.flyway.enabled=true",
        "spring.jpa.hibernate.ddl-auto=none"
})
@AutoConfigureMockMvc
class MedicationFlowTest {

    @Autowired MockMvc mvc;
    @Autowired ObjectMapper json;
    @Autowired JdbcTemplate jdbc;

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

    private long patient(String caregiver) throws Exception {
        return call(post("/api/patients"), caregiver, "{\"fullName\":\"Hassan\"}", 201).get("id").asLong();
    }

    private static LocalDate nextDay(LocalDate from, DayOfWeek d) {
        LocalDate x = from.plusDays(1);
        while (x.getDayOfWeek() != d) x = x.plusDays(1);
        return x;
    }

    @Test
    void medicineWithSchedulesGivesTodayList() throws Exception {
        String cg = register("m1@example.com", "CAREGIVER");
        long pid = patient(cg);
        LocalDate monday = nextDay(LocalDate.now().plusDays(7), DayOfWeek.MONDAY);
        LocalDate tuesday = monday.plusDays(1);

        JsonNode med = call(post("/api/patients/" + pid + "/medications"), cg, """
                {"name":"Donepezil","dosage":"5 mg","instructions":"After breakfast",
                 "schedules":[{"timeOfDay":"08:00"},{"timeOfDay":"20:00","daysOfWeek":["MONDAY","WEDNESDAY"]}]}""", 201);
        assertEquals(2, med.get("schedules").size());

        // Monday: both times. Tuesday: only the daily one.
        mvc.perform(get("/api/patients/" + pid + "/doses?date=" + monday).header("Authorization", "Bearer " + cg))
                .andExpect(status().isOk()).andExpect(jsonPath("$", hasSize(2)))
                .andExpect(jsonPath("$[0].medicationName").value("Donepezil"))
                .andExpect(jsonPath("$[0].status").value("PENDING"))
                .andExpect(jsonPath("$[0].scheduledAt").value(monday + "T08:00:00"))
                .andExpect(jsonPath("$[1].scheduledAt").value(monday + "T20:00:00"));
        mvc.perform(get("/api/patients/" + pid + "/doses?date=" + tuesday).header("Authorization", "Bearer " + cg))
                .andExpect(jsonPath("$", hasSize(1)));
        // Asking again does not duplicate the rows.
        mvc.perform(get("/api/patients/" + pid + "/doses?date=" + monday).header("Authorization", "Bearer " + cg))
                .andExpect(jsonPath("$", hasSize(2)));
    }

    @Test
    void validationAndEditing() throws Exception {
        String cg = register("m2@example.com", "CAREGIVER");
        long pid = patient(cg);
        call(post("/api/patients/" + pid + "/medications"), cg, "{\"name\":\"\",\"dosage\":\"\"}", 400);
        call(post("/api/patients/" + pid + "/medications"), cg, "{\"name\":\"A\",\"dosage\":\"1\",\"schedules\":[{}]}", 400);

        long id = call(post("/api/patients/" + pid + "/medications"), cg, "{\"name\":\"Vit D\",\"dosage\":\"1 tab\"}", 201)
                .get("id").asLong();
        call(put("/api/medications/" + id), cg, "{\"name\":\"Vit D3\",\"dosage\":\"2 tabs\",\"instructions\":\"Noon\"}", 200);
        call(post("/api/medications/" + id + "/schedules"), cg, "{\"timeOfDay\":\"12:30\"}", 201);

        JsonNode list = call(get("/api/patients/" + pid + "/medications"), cg, null, 200);
        assertEquals(1, list.size());
        assertEquals("Vit D3", list.get(0).get("name").asText());
        assertEquals(1, list.get(0).get("schedules").size());
    }

    @Test
    void deletingKeepsHistoryAndRemovesFutureDoses() throws Exception {
        String cg = register("m3@example.com", "CAREGIVER");
        long pid = patient(cg);
        JsonNode med = call(post("/api/patients/" + pid + "/medications"), cg,
                "{\"name\":\"Memantine\",\"dosage\":\"10 mg\",\"schedules\":[{\"timeOfDay\":\"09:00\"}]}", 201);
        long medId = med.get("id").asLong();
        long scheduleId = med.get("schedules").get(0).get("id").asLong();

        LocalDate past = LocalDate.now().minusDays(3);
        jdbc.update("INSERT INTO dose_log (schedule_id, scheduled_at, status) VALUES (?, ?, 'TAKEN')",
                scheduleId, past.atTime(9, 0));
        LocalDate future = LocalDate.now().plusDays(2);
        call(get("/api/patients/" + pid + "/doses?date=" + future), cg, null, 200);
        assertEquals(1, jdbc.queryForObject("SELECT COUNT(*) FROM dose_log WHERE schedule_id = ? AND scheduled_at >= ?",
                Integer.class, scheduleId, future.atStartOfDay()));

        call(delete("/api/medications/" + medId), cg, null, 204);

        assertEquals(0, jdbc.queryForObject("SELECT COUNT(*) FROM dose_log WHERE schedule_id = ? AND scheduled_at >= ?",
                Integer.class, scheduleId, future.atStartOfDay()));
        JsonNode history = call(get("/api/patients/" + pid + "/doses?date=" + past), cg, null, 200);
        assertEquals(1, history.size());
        assertEquals("TAKEN", history.get(0).get("status").asText());
        assertEquals(0, call(get("/api/patients/" + pid + "/medications"), cg, null, 200).size());
        // An inactive medicine produces no new doses.
        assertEquals(0, call(get("/api/patients/" + pid + "/doses?date=" + future.plusDays(1)), cg, null, 200).size());
        call(delete("/api/medications/" + medId), cg, null, 404);
    }

    @Test
    void deletingASchedule() throws Exception {
        String cg = register("m4@example.com", "CAREGIVER");
        long pid = patient(cg);
        JsonNode med = call(post("/api/patients/" + pid + "/medications"), cg,
                "{\"name\":\"X\",\"dosage\":\"1\",\"schedules\":[{\"timeOfDay\":\"07:00\"},{\"timeOfDay\":\"19:00\"}]}", 201);
        LocalDate future = LocalDate.now().plusDays(3);
        assertEquals(2, call(get("/api/patients/" + pid + "/doses?date=" + future), cg, null, 200).size());
        call(delete("/api/schedules/" + med.get("schedules").get(0).get("id").asLong()), cg, null, 204);
        JsonNode doses = call(get("/api/patients/" + pid + "/doses?date=" + future), cg, null, 200);
        assertEquals(1, doses.size());
        assertEquals(future + "T19:00:00", doses.get(0).get("scheduledAt").asText());
    }

    @Test
    void accessRules() throws Exception {
        String cg = register("m5@example.com", "CAREGIVER");
        String stranger = register("m6@example.com", "CAREGIVER");
        String device = register("m7@example.com", "PATIENT");
        long pid = patient(cg);
        String code = call(post("/api/patients/" + pid + "/invite-code"), cg, null, 200).get("code").asText();
        call(post("/api/link"), device, "{\"code\":\"" + code + "\"}", 200);
        long medId = call(post("/api/patients/" + pid + "/medications"), cg, "{\"name\":\"A\",\"dosage\":\"1\"}", 201)
                .get("id").asLong();

        // The patient device can read but not change.
        call(get("/api/patients/" + pid + "/medications"), device, null, 200);
        call(get("/api/patients/" + pid + "/doses"), device, null, 200);
        call(post("/api/patients/" + pid + "/medications"), device, "{\"name\":\"B\",\"dosage\":\"1\"}", 403);
        call(delete("/api/medications/" + medId), device, null, 403);

        // A caregiver who is not linked sees nothing.
        call(get("/api/patients/" + pid + "/medications"), stranger, null, 404);
        call(get("/api/patients/" + pid + "/doses"), stranger, null, 404);
        call(post("/api/patients/" + pid + "/medications"), stranger, "{\"name\":\"B\",\"dosage\":\"1\"}", 404);
        call(put("/api/medications/" + medId), stranger, "{\"name\":\"B\",\"dosage\":\"1\"}", 404);
        call(delete("/api/medications/" + medId), stranger, null, 404);
    }
}
