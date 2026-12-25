package com.wens;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyBoolean;
import static org.mockito.ArgumentMatchers.anyMap;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.ArgumentMatchers.argThat;
import static org.mockito.Mockito.times;
import static org.mockito.Mockito.verify;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.wens.service.AppointmentReminderService;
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
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.request.MockHttpServletRequestBuilder;

@SpringBootTest(properties = {
        "spring.datasource.url=jdbc:h2:mem:appointments;MODE=MySQL;DATABASE_TO_LOWER=TRUE",
        "spring.datasource.username=sa",
        "spring.datasource.password=",
        "spring.flyway.enabled=true",
        "spring.jpa.hibernate.ddl-auto=none"
})
@AutoConfigureMockMvc
class AppointmentTest {

    @Autowired MockMvc mvc;
    @Autowired ObjectMapper json;
    @Autowired AppointmentReminderService reminders;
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

    private record Setup(String caregiver, String device, long patientId) { }

    private Setup setup(String prefix) throws Exception {
        String cg = register(prefix + "-cg@example.com", "CAREGIVER");
        String device = register(prefix + "-pt@example.com", "PATIENT");
        long pid = call(post("/api/patients"), cg, "{\"fullName\":\"Hassan\"}", 201).get("id").asLong();
        String code = call(post("/api/patients/" + pid + "/invite-code"), cg, null, 200).get("code").asText();
        call(post("/api/link"), device, "{\"code\":\"" + code + "\"}", 200);
        call(post("/api/devices"), cg, "{\"fcmToken\":\"cg-token-" + prefix + "\"}", 204);
        call(post("/api/devices"), device, "{\"fcmToken\":\"pt-token-" + prefix + "\"}", 204);
        return new Setup(cg, device, pid);
    }

    private String body(String title, LocalDateTime at) {
        return "{\"title\":\"" + title + "\",\"dateTime\":\"" + at.withNano(0) + "\",\"place\":\"Clinic\"}";
    }

    private JsonNode add(Setup s, String title, LocalDateTime at) throws Exception {
        return call(post("/api/patients/" + s.patientId() + "/appointments"), s.caregiver(), body(title, at), 201);
    }

    @Test
    void caregiverManagesAppointmentsAndThePatientCanRead() throws Exception {
        Setup s = setup("ap1");
        LocalDateTime soon = LocalDateTime.now(clock).plusDays(3);
        long id = add(s, "Neurologist", soon).get("id").asLong();
        add(s, "Blood test", soon.minusDays(1));

        JsonNode list = call(get("/api/patients/" + s.patientId() + "/appointments"), s.device(), null, 200);
        assertEquals(2, list.size());
        assertEquals("Blood test", list.get(0).get("title").asText());   // soonest first

        JsonNode updated = call(put("/api/appointments/" + id), s.caregiver(), body("Neurologist visit", soon.plusHours(2)), 200);
        assertEquals("Neurologist visit", updated.get("title").asText());

        call(delete("/api/appointments/" + id), s.caregiver(), null, 204);
        assertEquals(1, call(get("/api/patients/" + s.patientId() + "/appointments"), s.caregiver(), null, 200).size());
    }

    @Test
    void rulesAndAccess() throws Exception {
        Setup s = setup("ap2");
        // past date
        call(post("/api/patients/" + s.patientId() + "/appointments"), s.caregiver(),
                body("Old", LocalDateTime.now(clock).minusDays(1)), 400);
        // missing title
        call(post("/api/patients/" + s.patientId() + "/appointments"), s.caregiver(),
                "{\"dateTime\":\"" + LocalDateTime.now(clock).plusDays(2).withNano(0) + "\"}", 400);
        // the patient device cannot create
        call(post("/api/patients/" + s.patientId() + "/appointments"), s.device(),
                body("X", LocalDateTime.now(clock).plusDays(2)), 403);
        // a caregiver who is not linked gets 404 and cannot change an appointment
        long id = add(s, "Visit", LocalDateTime.now(clock).plusDays(2)).get("id").asLong();
        String other = register("ap2-other@example.com", "CAREGIVER");
        call(get("/api/patients/" + s.patientId() + "/appointments"), other, null, 404);
        call(delete("/api/appointments/" + id), other, null, 404);
    }

    @Test
    void remindersGoOutOncePerStep() throws Exception {
        Setup s = setup("ap3");
        add(s, "Tomorrow visit", LocalDateTime.now(clock).plusHours(20));

        assertEquals(1, reminders.sendDue());
        verify(push).send(argThat((Collection<String> t) -> t.contains("cg-token-ap3") && t.contains("pt-token-ap3")),
                org.mockito.ArgumentMatchers.eq("Appointment tomorrow"), anyString(), anyMap(), anyBoolean());
        assertEquals(0, reminders.sendDue());   // nothing new until the hour step

        // an appointment that is already inside the last hour gets only the hour reminder
        add(s, "Soon visit", LocalDateTime.now(clock).plusMinutes(40));
        assertEquals(1, reminders.sendDue());
        verify(push).send(any(), org.mockito.ArgumentMatchers.eq("Appointment in 1 hour"), anyString(), anyMap(), anyBoolean());
        assertEquals(0, reminders.sendDue());
        verify(push, times(2)).send(any(), anyString(), anyString(), anyMap(), anyBoolean());
    }
}
