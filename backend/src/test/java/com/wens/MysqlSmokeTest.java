package com.wens;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.condition.EnabledIfEnvironmentVariable;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.web.servlet.MockMvc;

/**
 * Runs the Flyway migrations on a real MySQL and lets Hibernate validate the entities against
 * the schema (ddl-auto is the default, validate). The other tests use H2, so this is the check
 * that production MySQL works. It runs only when WENS_MYSQL_URL is set, for example in CI:
 * WENS_MYSQL_URL=jdbc:mysql://localhost:3306/wens WENS_MYSQL_USER=wens WENS_MYSQL_PASSWORD=wens mvn test -Dtest=MysqlSmokeTest
 */
@EnabledIfEnvironmentVariable(named = "WENS_MYSQL_URL", matches = ".+")
@SpringBootTest(properties = {
        "spring.datasource.url=${WENS_MYSQL_URL}",
        "spring.datasource.username=${WENS_MYSQL_USER:wens}",
        "spring.datasource.password=${WENS_MYSQL_PASSWORD:wens}",
        "spring.flyway.enabled=true",
        "spring.flyway.clean-disabled=false"
})
@AutoConfigureMockMvc
class MysqlSmokeTest {

    @Autowired MockMvc mvc;
    @Autowired ObjectMapper json;
    @Autowired JdbcTemplate jdbc;

    private String register(String email, String role) throws Exception {
        String res = mvc.perform(post("/api/auth/register").contentType(MediaType.APPLICATION_JSON)
                        .content("{\"fullName\":\"User\",\"email\":\"" + email + "\",\"password\":\"password123\",\"role\":\"" + role + "\"}"))
                .andExpect(status().isCreated()).andReturn().getResponse().getContentAsString();
        return json.readTree(res).get("token").asText();
    }

    private JsonNode call(org.springframework.test.web.servlet.request.MockHttpServletRequestBuilder req, String token, String body, int expected) throws Exception {
        req.header("Authorization", "Bearer " + token);
        if (body != null) req.contentType(MediaType.APPLICATION_JSON).content(body);
        String res = mvc.perform(req).andExpect(status().is(expected)).andReturn().getResponse().getContentAsString();
        return res.isEmpty() ? null : json.readTree(res);
    }

    @Test
    void schemaIsValidAndTheMainFlowWorks() throws Exception {
        assertEquals(3, jdbc.queryForObject("SELECT COUNT(*) FROM flyway_schema_history WHERE success = 1", Integer.class));

        String suffix = String.valueOf(System.nanoTime());
        String cg = register("mysql-cg-" + suffix + "@example.com", "CAREGIVER");
        String device = register("mysql-pt-" + suffix + "@example.com", "PATIENT");
        long pid = call(post("/api/patients"), cg, "{\"fullName\":\"Hassan\"}", 201).get("id").asLong();
        String code = call(post("/api/patients/" + pid + "/invite-code"), cg, null, 200).get("code").asText();
        call(post("/api/link"), device, "{\"code\":\"" + code + "\"}", 200);
        call(post("/api/patients/" + pid + "/medications"), cg,
                "{\"name\":\"Donepezil\",\"dosage\":\"5 mg\",\"schedules\":[{\"timeOfDay\":\"08:00\"}]}", 201);
        // the dose rows are generated on the first read of a day
        JsonNode doses = call(get("/api/patients/" + pid + "/doses"), device, null, 200);
        assertEquals(1, doses.size());
        call(post("/api/patients/" + pid + "/sos"), device, "{\"latitude\":30.0444,\"longitude\":31.2357}", 201);
        assertEquals("SOS", call(get("/api/patients/" + pid + "/alerts"), cg, null, 200).get(0).get("type").asText());
        call(post("/api/patients/" + pid + "/appointments"), cg,
                "{\"title\":\"Visit\",\"dateTime\":\"2099-01-01T10:00:00\"}", 201);
        call(get("/api/patients/" + pid + "/reports/adherence"), cg, null, 200);
    }
}
