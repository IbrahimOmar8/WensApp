package com.wens;

import static org.hamcrest.Matchers.hasSize;
import static org.hamcrest.Matchers.matchesPattern;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.web.servlet.MockMvc;

@SpringBootTest(properties = {
        "spring.datasource.url=jdbc:h2:mem:sprint1;MODE=MySQL;DATABASE_TO_LOWER=TRUE",
        "spring.datasource.username=sa",
        "spring.datasource.password=",
        "spring.flyway.enabled=true",
        "spring.jpa.hibernate.ddl-auto=none"
})
@AutoConfigureMockMvc
class Sprint1FlowTest {

    @Autowired MockMvc mvc;
    @Autowired ObjectMapper json;
    @Autowired JdbcTemplate jdbc;

    private JsonNode doPost(String url, String token, String body, int expected) throws Exception {
        var req = post(url).contentType(MediaType.APPLICATION_JSON).content(body);
        if (token != null) req.header("Authorization", "Bearer " + token);
        String res = mvc.perform(req).andExpect(status().is(expected)).andReturn().getResponse().getContentAsString();
        return res.isEmpty() ? null : json.readTree(res);
    }

    private JsonNode doGet(String url, String token, int expected) throws Exception {
        String res = mvc.perform(get(url).header("Authorization", "Bearer " + token))
                .andExpect(status().is(expected)).andReturn().getResponse().getContentAsString();
        return res.isEmpty() ? null : json.readTree(res);
    }

    private String register(String email, String role) throws Exception {
        String body = """
                {"fullName":"User %s","email":"%s","password":"password123","role":"%s"}""".formatted(email, email, role);
        return doPost("/api/auth/register", null, body, 201).get("token").asText();
    }

    @Test
    void registerValidatesAndRejectsDuplicates() throws Exception {
        doPost("/api/auth/register", null,
                "{\"fullName\":\"A\",\"email\":\"bad\",\"password\":\"short\",\"role\":\"CAREGIVER\"}", 400);
        register("dup@example.com", "CAREGIVER");
        doPost("/api/auth/register", null,
                "{\"fullName\":\"A\",\"email\":\"DUP@example.com\",\"password\":\"password123\",\"role\":\"CAREGIVER\"}", 409);
    }

    @Test
    void loginChecksPassword() throws Exception {
        register("login@example.com", "CAREGIVER");
        JsonNode ok = doPost("/api/auth/login", null, "{\"email\":\"login@example.com\",\"password\":\"password123\"}", 200);
        org.junit.jupiter.api.Assertions.assertEquals("CAREGIVER", ok.get("user").get("role").asText());
        doPost("/api/auth/login", null, "{\"email\":\"login@example.com\",\"password\":\"wrong-password\"}", 401);
    }

    @Test
    void invalidTokenIsRejected() throws Exception {
        mvc.perform(get("/api/patients").header("Authorization", "Bearer not-a-token")).andExpect(status().isUnauthorized());
    }

    @Test
    void caregiverCreatesPatientInvitesAndPatientLinks() throws Exception {
        String caregiver = register("cg1@example.com", "CAREGIVER");
        String patientUser = register("pt1@example.com", "PATIENT");

        long patientId = doPost("/api/patients", caregiver, "{\"fullName\":\"Hassan\"}", 201).get("id").asLong();
        doGet("/api/patients", caregiver, 200);
        mvc.perform(get("/api/patients").header("Authorization", "Bearer " + caregiver))
                .andExpect(jsonPath("$", hasSize(1))).andExpect(jsonPath("$[0].linked").value(false));

        doGet("/api/me/patient", patientUser, 404);

        String code = doPost("/api/patients/" + patientId + "/invite-code", caregiver, "", 200).get("code").asText();
        org.junit.jupiter.api.Assertions.assertTrue(code.matches("\\d{6}"));

        doPost("/api/link", patientUser, "{\"code\":\"000000\"}", 400);
        doPost("/api/link", patientUser, "{\"code\":\"abc\"}", 400);
        doPost("/api/link", patientUser, "{\"code\":\"" + code + "\"}", 200);
        // the code works once
        String other = register("pt2@example.com", "PATIENT");
        doPost("/api/link", other, "{\"code\":\"" + code + "\"}", 400);

        mvc.perform(get("/api/me/patient").header("Authorization", "Bearer " + patientUser))
                .andExpect(status().isOk()).andExpect(jsonPath("$.linked").value(true));
        // the patient device can read the profile but not change it
        doGet("/api/patients/" + patientId + "/profile", patientUser, 200);
        mvc.perform(put("/api/patients/" + patientId + "/profile").header("Authorization", "Bearer " + patientUser)
                .contentType(MediaType.APPLICATION_JSON).content("{\"fullName\":\"X\"}")).andExpect(status().isForbidden());
    }

    @Test
    void expiredCodeIsRejected() throws Exception {
        String caregiver = register("cg2@example.com", "CAREGIVER");
        String patientUser = register("pt3@example.com", "PATIENT");
        long id = doPost("/api/patients", caregiver, "{\"fullName\":\"Sami\"}", 201).get("id").asLong();
        String code = doPost("/api/patients/" + id + "/invite-code", caregiver, "", 200).get("code").asText();
        jdbc.update("UPDATE patient_profile SET invite_expires_at = DATEADD('HOUR', -1, CURRENT_TIMESTAMP) WHERE id = ?", id);
        doPost("/api/link", patientUser, "{\"code\":\"" + code + "\"}", 400);
    }

    @Test
    void secondCaregiverCanLinkWithCode() throws Exception {
        String first = register("cg3@example.com", "CAREGIVER");
        String second = register("cg4@example.com", "CAREGIVER");
        long id = doPost("/api/patients", first, "{\"fullName\":\"Laila\"}", 201).get("id").asLong();
        doGet("/api/patients/" + id + "/profile", second, 404);
        String code = doPost("/api/patients/" + id + "/invite-code", first, "", 200).get("code").asText();
        doPost("/api/link", second, "{\"code\":\"" + code + "\"}", 200);
        doGet("/api/patients/" + id + "/profile", second, 200);
    }

    @Test
    void usersCannotReachUnlinkedPatients() throws Exception {
        String owner = register("cg5@example.com", "CAREGIVER");
        String stranger = register("cg6@example.com", "CAREGIVER");
        long id = doPost("/api/patients", owner, "{\"fullName\":\"Omar\"}", 201).get("id").asLong();
        doGet("/api/patients/" + id + "/profile", stranger, 404);
        doGet("/api/patients/" + id + "/contacts", stranger, 404);
        doPost("/api/patients/" + id + "/invite-code", stranger, "", 404);
        mvc.perform(put("/api/patients/" + id + "/profile").header("Authorization", "Bearer " + stranger)
                .contentType(MediaType.APPLICATION_JSON).content("{\"fullName\":\"X\"}")).andExpect(status().isNotFound());
    }

    @Test
    void profileAndContacts() throws Exception {
        String cg = register("cg7@example.com", "CAREGIVER");
        long id = doPost("/api/patients", cg, "{\"fullName\":\"Nadia\"}", 201).get("id").asLong();

        mvc.perform(put("/api/patients/" + id + "/profile").header("Authorization", "Bearer " + cg)
                .contentType(MediaType.APPLICATION_JSON)
                .content("{\"fullName\":\"Nadia Ali\",\"bloodType\":\"A+\",\"diagnosis\":\"Alzheimer\",\"allergies\":\"Penicillin\","
                        + "\"doctorName\":\"Dr. Samir\",\"doctorPhone\":\"0100\",\"dateOfBirth\":\"1950-03-02\"}"))
                .andExpect(status().isOk()).andExpect(jsonPath("$.bloodType").value("A+"));
        mvc.perform(get("/api/patients/" + id + "/profile").header("Authorization", "Bearer " + cg))
                .andExpect(jsonPath("$.diagnosis").value("Alzheimer")).andExpect(jsonPath("$.dateOfBirth").value("1950-03-02"));

        long first = 0;
        for (int i = 1; i <= 5; i++) {
            JsonNode c = doPost("/api/patients/" + id + "/contacts", cg,
                    "{\"name\":\"C" + i + "\",\"phone\":\"010" + i + "\",\"relationship\":\"Son\"}", 201);
            if (i == 1) first = c.get("id").asLong();
        }
        doPost("/api/patients/" + id + "/contacts", cg, "{\"name\":\"C6\",\"phone\":\"0106\"}", 409);
        doPost("/api/patients/" + id + "/contacts", cg, "{\"name\":\"\",\"phone\":\"\"}", 400);
        mvc.perform(get("/api/patients/" + id + "/contacts").header("Authorization", "Bearer " + cg))
                .andExpect(jsonPath("$", hasSize(5)));
        mvc.perform(delete("/api/patients/" + id + "/contacts/" + first).header("Authorization", "Bearer " + cg))
                .andExpect(status().isNoContent());
        mvc.perform(get("/api/patients/" + id + "/contacts").header("Authorization", "Bearer " + cg))
                .andExpect(jsonPath("$", hasSize(4)));
    }

    @Test
    void patientAccountsCannotCreatePatients() throws Exception {
        String pt = register("pt4@example.com", "PATIENT");
        doPost("/api/patients", pt, "{\"fullName\":\"Nope\"}", 403);
    }
}
