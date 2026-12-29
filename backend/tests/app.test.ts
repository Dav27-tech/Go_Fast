import { describe, expect, it } from "vitest";
import request from "supertest";
import { app } from "../src/app";

describe("HTTP application", () => {
  it("returns the service health response", async () => {
    const response = await request(app).get("/health");

    expect(response.status).toBe(200);
    expect(response.body).toEqual({
      status: "ok",
      service: "gofast-api",
    });
  });

  it("returns a JSON 404 for unknown routes", async () => {
    const response = await request(app).get("/does-not-exist");

    expect(response.status).toBe(404);
    expect(response.body).toEqual({
      error: {
        code: "NOT_FOUND",
        message: "Not found",
      },
    });
  });

  it("allows local browser origins to preflight API requests", async () => {
    const response = await request(app)
      .options("/v1/auth/login/request")
      .set("Origin", "http://localhost:54321")
      .set("Access-Control-Request-Method", "POST")
      .set("Access-Control-Request-Headers", "content-type");

    expect(response.status).toBe(204);
    expect(response.headers["access-control-allow-origin"]).toBe(
      "http://localhost:54321",
    );
    expect(response.headers["access-control-allow-methods"]).toContain("POST");
    expect(response.headers["access-control-allow-headers"]).toContain(
      "Content-Type",
    );
  });

  it("does not grant browser access to non-local origins", async () => {
    const response = await request(app)
      .options("/v1/auth/login/request")
      .set("Origin", "https://untrusted.example")
      .set("Access-Control-Request-Method", "POST");

    expect(response.headers["access-control-allow-origin"]).toBeUndefined();
  });

  it("requires explicit WhatsApp opt-in for phone OTP requests", async () => {
    const response = await request(app)
      .post("/v1/auth/login/request")
      .send({ phone: "+243991234567" });

    expect(response.status).toBe(400);
    expect(response.body.error.code).toBe("VALIDATION_ERROR");
  });

  it("serves the OpenAPI definition and browser API documentation", async () => {
    const specification = await request(app).get("/api-docs.json");
    const documentation = await request(app).get("/api-docs/");

    expect(specification.status).toBe(200);
    expect(specification.body.paths["/v1/auth/otp/request"]).toBeDefined();
    expect(specification.body.paths["/v1/auth/admin/login"]).toBeDefined();
    expect(specification.body.paths["/v1/users/me"]).toBeDefined();
    expect(documentation.status).toBe(200);
    expect(documentation.text).toContain("GOFAST API Documentation");
  });

  it("returns HTTP 413 for oversized JSON bodies", async () => {
    const response = await request(app)
      .post("/v1/auth/login/request")
      .set("Content-Type", "application/json")
      .send(JSON.stringify({ value: "x".repeat(101 * 1024) }));

    expect(response.status).toBe(413);
    expect(response.body.error.code).toBe("PAYLOAD_TOO_LARGE");
  });
});
