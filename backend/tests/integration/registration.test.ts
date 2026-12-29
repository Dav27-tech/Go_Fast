import { randomInt, randomUUID } from "node:crypto";
import { afterAll, beforeAll, describe, expect, it } from "vitest";
import { createClient } from "redis";
import request from "supertest";
import { Pool } from "pg";
import { env } from "../../src/config/env";
import { createApp } from "../../src/app";
import { runMigrations } from "../../src/database/migrate";
import { seedRoles } from "../../src/database/seed";
import { createAuthRouter } from "../../src/modules/auth/auth.routes";
import { OtpService } from "../../src/modules/auth/otp.service";
import { RegistrationRepository } from "../../src/modules/auth/registration.repository";
import { RegistrationService } from "../../src/modules/auth/registration.service";

const adminPool = new Pool({
  connectionString: env.DATABASE_URL,
  connectionTimeoutMillis: 3_000,
});
const testRedis = createClient({
  url: env.REDIS_URL,
  socket: {
    connectTimeout: 3_000,
    reconnectStrategy: false,
  },
});
const testDatabaseName = `gofast_registration_${randomUUID().replace(/-/g, "")}`;
const testRunPrefix = `gofast:test:registration:${randomUUID()}`;
const otpCodes = new Map<string, string>();
const testPhones = new Set<string>();

let testPool: Pool;
let otpService: OtpService;
let testApp: ReturnType<typeof createApp>;
let databaseCreated = false;

function createRegistrationApp(
  options: ConstructorParameters<typeof OtpService>[1] = {},
): { app: ReturnType<typeof createApp>; otp: OtpService } {
  const otp = new OtpService(testRedis, {
    hashSecret: "registration-integration-test-hash-secret",
    keyPrefix: testRunPrefix,
    logOtp: (phone, code) => otpCodes.set(phone, code),
    ...options,
  });
  const service = new RegistrationService(
    new RegistrationRepository(testPool),
    otp,
  );
  return { app: createApp(createAuthRouter(service)), otp };
}

function wrongCode(phone: string): string {
  return otpCodes.get(phone) === "111111" ? "222222" : "111111";
}

function sleep(milliseconds: number): Promise<void> {
  return new Promise((resolve) => setTimeout(resolve, milliseconds));
}

function newPhone(): string {
  const phone = `+243${String(randomInt(100_000_000, 1_000_000_000))}`;
  testPhones.add(phone);
  return phone;
}

function registrationPayload(
  phone: string,
  accountType: "passenger" | "driver" = "passenger",
) {
  return {
    fullName: "Integration Test User",
    phone,
    language: "fr",
    accountType,
    whatsappOptIn: true,
  };
}

async function requestCode(
  app: ReturnType<typeof createApp>,
  phone: string,
  accountType: "passenger" | "driver" = "passenger",
) {
  return request(app)
    .post("/v1/auth/otp/request")
    .send(registrationPayload(phone, accountType));
}

async function verifyCode(
  app: ReturnType<typeof createApp>,
  phone: string,
  code = otpCodes.get(phone) ?? "000000",
) {
  return request(app).post("/v1/auth/otp/verify").send({ phone, code });
}

beforeAll(async () => {
  testRedis.on("error", (error) => {
    console.error("Registration test Redis error:", error);
  });
  await testRedis.connect();
  await adminPool.query(`CREATE DATABASE "${testDatabaseName}"`);
  databaseCreated = true;

  const testDatabaseUrl = new URL(env.DATABASE_URL);
  testDatabaseUrl.pathname = `/${testDatabaseName}`;
  testPool = new Pool({
    connectionString: testDatabaseUrl.toString(),
    connectionTimeoutMillis: 3_000,
  });

  await runMigrations("up", { pool: testPool });
  await seedRoles(testPool);
  const registration = createRegistrationApp();
  testApp = registration.app;
  otpService = registration.otp;
}, 60_000);

afterAll(async () => {
  try {
    if (otpService) {
      await Promise.all(
        [...testPhones].map((phone) =>
          otpService.clear(phone, "registration"),
        ),
      );
    }
    if (testPool) {
      try {
        await runMigrations("down", { pool: testPool, all: true });
      } finally {
        await testPool.end();
      }
    }
  } finally {
    try {
      if (databaseCreated) {
        await adminPool.query(
          `DROP DATABASE IF EXISTS "${testDatabaseName}" WITH (FORCE)`,
        );
      }
    } finally {
      await adminPool.end();
      if (testRedis.isOpen) {
        await testRedis.quit();
      }
    }
  }
}, 15_000);

describe("passenger and driver registration", () => {
  it("requests an OTP without returning the verification code", async () => {
    const phone = newPhone();
    const response = await requestCode(testApp, phone);

    expect(response.status).toBe(202);
    expect(response.body.data).toMatchObject({
      status: "otp_requested",
      expiresInSeconds: 300,
      resendAfterSeconds: 45,
    });
    expect(response.body.data.code).toBeUndefined();
    expect(otpCodes.get(phone)).toMatch(/^\d{6}$/);
  });

  it("registers a passenger only after OTP verification and assigns its role", async () => {
    const phone = newPhone();
    await requestCode(testApp, phone);

    const response = await verifyCode(testApp, phone);
    const savedUser = await testPool.query<{
      role: string;
      status: string;
      driverProfileCount: string;
    }>(
      `SELECT roles.name AS role, users.status,
              COUNT(driver_profiles.id)::TEXT AS "driverProfileCount"
       FROM users
       JOIN roles ON roles.id = users.role_id
       LEFT JOIN driver_profiles ON driver_profiles.user_id = users.id
       WHERE users.phone = $1
       GROUP BY roles.name, users.status`,
      [phone],
    );

    expect(response.status).toBe(201);
    expect(response.body.data.accountType).toBe("passenger");
    expect(response.body.data).not.toHaveProperty("accessToken");
    expect(savedUser.rows[0]).toEqual({
      role: "passenger",
      status: "active",
      driverProfileCount: "0",
    });
    await expect(verifyCode(testApp, phone)).resolves.toMatchObject({
      status: 410,
    });
  });

  it("registers a driver with a pending, offline driver profile", async () => {
    const phone = newPhone();
    await requestCode(testApp, phone, "driver");

    const response = await verifyCode(testApp, phone);
    const savedDriver = await testPool.query<{
      role: string;
      verificationStatus: string;
      isOnline: boolean;
    }>(
      `SELECT roles.name AS role,
              driver_profiles.verification_status AS "verificationStatus",
              driver_profiles.is_online AS "isOnline"
       FROM users
       JOIN roles ON roles.id = users.role_id
       JOIN driver_profiles ON driver_profiles.user_id = users.id
       WHERE users.phone = $1`,
      [phone],
    );

    expect(response.status).toBe(201);
    expect(response.body.data).toMatchObject({
      accountType: "driver",
      driverVerificationStatus: "pending",
    });
    expect(savedDriver.rows[0]).toEqual({
      role: "driver",
      verificationStatus: "pending",
      isOnline: false,
    });
  });

  it("rejects an incorrect OTP and accepts the correct code", async () => {
    const phone = newPhone();
    await requestCode(testApp, phone);

    const invalid = await verifyCode(testApp, phone, wrongCode(phone));
    expect(invalid.status).toBe(400);
    expect(invalid.body.error.code).toBe("OTP_INVALID");

    const valid = await verifyCode(testApp, phone);
    expect(valid.status).toBe(201);
  });

  it("rejects expired OTPs", async () => {
    const phone = newPhone();
    const { app, otp } = createRegistrationApp({ otpTtlSeconds: 1 });
    await requestCode(app, phone);
    await sleep(1_100);

    const response = await verifyCode(app, phone);
    expect(response.status).toBe(410);
    expect(response.body.error.code).toBe("OTP_EXPIRED");
    await otp.clear(phone, "registration");
  });

  it("removes an undelivered challenge while retaining request limits", async () => {
    const phone = newPhone();
    const { app, otp } = createRegistrationApp({
      sendOtp: async () => {
        throw new Error("test provider failure");
      },
    });

    const deliveryFailure = await requestCode(app, phone);
    const invalidatedChallenge = await verifyCode(app, phone);
    const rateLimitedRetry = await requestCode(app, phone);

    expect(deliveryFailure.status).toBe(503);
    expect(deliveryFailure.body.error.code).toBe("OTP_DELIVERY_FAILED");
    expect(invalidatedChallenge.status).toBe(410);
    expect(rateLimitedRetry.status).toBe(429);
    await otp.clear(phone, "registration");
  });

  it("limits verification attempts and invalidates the challenge at the limit", async () => {
    const phone = newPhone();
    await requestCode(testApp, phone);

    for (let attempt = 0; attempt < 4; attempt += 1) {
      const response = await verifyCode(testApp, phone, wrongCode(phone));
      expect(response.status).toBe(400);
    }

    const lastAttempt = await verifyCode(testApp, phone, wrongCode(phone));
    expect(lastAttempt.status).toBe(429);
    expect(lastAttempt.body.error.code).toBe("OTP_ATTEMPTS_EXCEEDED");
    expect((await verifyCode(testApp, phone)).status).toBe(410);
  });

  it("rejects duplicate phone numbers and invalid registration data", async () => {
    const duplicatePhone = newPhone();
    const existing = await testPool.query<{ id: string }>(
      "SELECT id FROM roles WHERE name = 'passenger'",
    );
    await testPool.query(
      `INSERT INTO users (role_id, full_name, phone, language, status)
       VALUES ($1, 'Existing User', $2, 'fr', 'active')`,
      [existing.rows[0].id, duplicatePhone],
    );

    const duplicate = await requestCode(testApp, duplicatePhone);
    expect(duplicate.status).toBe(409);
    expect(duplicate.body.error.code).toBe("PHONE_ALREADY_REGISTERED");

    const invalid = await request(testApp)
      .post("/v1/auth/otp/request")
      .send({ ...registrationPayload("0990000001"), accountType: "unknown" });
    expect(invalid.status).toBe(400);
    expect(invalid.body.error.code).toBe("VALIDATION_ERROR");

    const noConsent = await request(testApp)
      .post("/v1/auth/otp/request")
      .send({ ...registrationPayload("0990000002"), whatsappOptIn: false });
    expect(noConsent.status).toBe(400);
    expect(noConsent.body.error.code).toBe("VALIDATION_ERROR");
  });

  it("applies the resend cooldown", async () => {
    const phone = newPhone();
    expect((await requestCode(testApp, phone)).status).toBe(202);

    const repeated = await requestCode(testApp, phone);
    expect(repeated.status).toBe(429);
    expect(repeated.body.error.code).toBe("OTP_RESEND_TOO_SOON");
  });

  it("limits OTP requests within the configured request window", async () => {
    const phone = newPhone();
    const { app } = createRegistrationApp({
      resendCooldownSeconds: 1,
      requestLimit: 2,
      requestWindowSeconds: 60,
    });

    expect((await requestCode(app, phone)).status).toBe(202);
    await sleep(1_100);
    expect((await requestCode(app, phone)).status).toBe(202);
    await sleep(1_100);

    const limited = await requestCode(app, phone);
    expect(limited.status).toBe(429);
    expect(limited.body.error.code).toBe("OTP_REQUEST_LIMIT_EXCEEDED");
  });

  it("rejects malformed JSON bodies with HTTP 400", async () => {
    const response = await request(testApp)
      .post("/v1/auth/otp/request")
      .set("Content-Type", "application/json")
      .send('{"phone":');

    expect(response.status).toBe(400);
    expect(response.body.error.code).toBe("INVALID_JSON");
  });
});
