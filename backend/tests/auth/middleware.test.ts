import { randomUUID } from "node:crypto";
import jwt from "jsonwebtoken";
import { Router } from "express";
import { describe, expect, it } from "vitest";
import request from "supertest";
import { createApp } from "../../src/app";
import { env } from "../../src/config/env";
import { authenticate } from "../../src/middlewares/authenticate";
import { authorizeRoles } from "../../src/middlewares/authorize-roles";
import { JwtService } from "../../src/utils/jwt";

const userId = randomUUID();
const router = Router();
router.get(
  "/admin-only",
  authenticate,
  authorizeRoles("admin"),
  (request, response) => response.status(200).json({ userId: request.user?.id }),
);
const app = createApp(undefined, router);

function token(role: string): string {
  return new JwtService().createAccessToken({ id: userId, role });
}

describe("authentication and role middleware", () => {
  it("rejects requests with missing, invalid, and expired access tokens", async () => {
    const missing = await request(app).get("/v1/users/admin-only");
    const invalid = await request(app)
      .get("/v1/users/admin-only")
      .set("Authorization", "Bearer invalid");
    const expiredToken = jwt.sign(
      { role: "admin" },
      env.JWT_ACCESS_SECRET,
      { subject: userId, expiresIn: -1 },
    );
    const expired = await request(app)
      .get("/v1/users/admin-only")
      .set("Authorization", `Bearer ${expiredToken}`);

    expect(missing.status).toBe(401);
    expect(invalid.status).toBe(401);
    expect(expired.status).toBe(401);
    expect(expired.body.error.code).toBe("ACCESS_TOKEN_EXPIRED");
  });

  it("returns 403 for a valid user role without the required permission", async () => {
    const passengerToken = token("passenger");
    const response = await request(app)
      .get("/v1/users/admin-only")
      .set("Authorization", `Bearer ${passengerToken}`);

    expect(response.status).toBe(403);
    expect(response.body.error.code).toBe("INSUFFICIENT_PERMISSIONS");
  });

  it("makes the verified identity available to the route", async () => {
    const adminToken = token("admin");
    const response = await request(app)
      .get("/v1/users/admin-only")
      .set("Authorization", `Bearer ${adminToken}`);

    expect(response.status).toBe(200);
    expect(response.body.userId).toBe(userId);
  });
});
