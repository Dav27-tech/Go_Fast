import { randomUUID } from "node:crypto";
import jwt from "jsonwebtoken";
import { describe, expect, it } from "vitest";
import { env } from "../../src/config/env";
import { JwtService } from "../../src/utils/jwt";
import { durationToSeconds } from "../../src/utils/token-duration";

describe("JWT access tokens", () => {
  it("signs a short-lived token with only the required identity claims", () => {
    const identity = {
      id: randomUUID(),
      role: "passenger",
    };
    const service = new JwtService();
    const token = service.createAccessToken(identity);
    const claims = jwt.verify(token, env.JWT_ACCESS_SECRET, {
      algorithms: ["HS256"],
    });

    if (typeof claims === "string") {
      throw new Error("Access token did not contain a JWT claims object");
    }

    expect(claims).toMatchObject({
      sub: identity.id,
      role: identity.role,
    });
    expect(claims.iat).toEqual(expect.any(Number));
    expect(claims.exp).toBe(
      claims.iat! + durationToSeconds(env.JWT_ACCESS_EXPIRES_IN),
    );
    expect(service.accessExpiresInSeconds).toBe(
      durationToSeconds(env.JWT_ACCESS_EXPIRES_IN),
    );
  });
});
