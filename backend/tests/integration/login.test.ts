import { randomInt, randomUUID } from "node:crypto";
import jwt from "jsonwebtoken";
import { afterAll, beforeAll, describe, expect, it } from "vitest";
import { Pool } from "pg";
import { createClient } from "redis";
import request from "supertest";
import { env } from "../../src/config/env";
import { createApp } from "../../src/app";
import { runMigrations } from "../../src/database/migrate";
import { seedAdmin, seedRoles } from "../../src/database/seed";
import { AuthenticationRepository } from "../../src/modules/auth/authentication.repository";
import { AuthenticationService } from "../../src/modules/auth/authentication.service";
import { createAuthRouter } from "../../src/modules/auth/auth.routes";
import { OtpService } from "../../src/modules/auth/otp.service";
import { RefreshTokenService } from "../../src/modules/auth/refresh-token.service";
import { RegistrationRepository } from "../../src/modules/auth/registration.repository";
import { RegistrationService } from "../../src/modules/auth/registration.service";
import { JwtService } from "../../src/utils/jwt";
import { durationToSeconds } from "../../src/utils/token-duration";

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
const testDatabaseName = `gofast_login_${randomUUID().replace(/-/g, "")}`;
const testRunPrefix = `gofast:test:login:${randomUUID()}`;
const otpCodes = new Map<string, string>();
const testPhones = new Set<string>();
const otpStores = new Set<OtpService>();
const issuedRefreshTokens: Array<{
  store: RefreshTokenService;
  token: string;
}> = [];

let testPool: Pool;
let databaseCreated = false;
let schemaReady = false;

function createLoginApp(options: {
  otpTtlSeconds?: number;
  refreshTtlSeconds?: number;
} = {}): {
  app: ReturnType<typeof createApp>;
  otp: OtpService;
  refreshTokens: RefreshTokenService;
} {
  const otp = new OtpService(testRedis, {
    hashSecret: "login-integration-otp-hash-secret",
    keyPrefix: testRunPrefix,
    otpTtlSeconds: options.otpTtlSeconds,
    logOtp: (phone, code, purpose) => {
      if (purpose === "login") {
        otpCodes.set(phone, code);
      }
    },
  });
  otpStores.add(otp);
  const refreshTokens = new RefreshTokenService(testRedis, {
    secret: "login-integration-refresh-hash-secret",
    expiresInSeconds: options.refreshTtlSeconds ?? 3600,
    keyPrefix: testRunPrefix,
  });

  const authenticationService = new AuthenticationService(
    new AuthenticationRepository(testPool),
    otp,
    new JwtService(),
    refreshTokens,
  );
  const registrationService = new RegistrationService(
    new RegistrationRepository(testPool),
    otp,
  );

  return {
    app: createApp(createAuthRouter(registrationService, authenticationService)),
    otp,
    refreshTokens,
  };
}

function newPhone(): string {
  const phone = `+243${String(randomInt(100_000_000, 1_000_000_000))}`;
  testPhones.add(phone);
  return phone;
}

async function createUser(
  phone: string,
  roleName: "passenger" | "driver" = "passenger",
  status = "active",
  verificationStatus = "approved",
): Promise<string> {
  const role = await testPool.query<{ id: string }>(
    "SELECT id FROM roles WHERE name = $1",
    [roleName],
  );
  const user = await testPool.query<{ id: string }>(
    `INSERT INTO users (role_id, full_name, phone, language, status)
     VALUES ($1, 'Login Test User', $2, 'fr', $3)
     RETURNING id`,
    [role.rows[0].id, phone, status],
  );

  if (roleName === "driver") {
    await testPool.query(
      `INSERT INTO driver_profiles (user_id, verification_status)
       VALUES ($1, $2)`,
      [user.rows[0].id, verificationStatus],
    );
  }
  return user.rows[0].id;
}

async function requestLogin(
  app: ReturnType<typeof createApp>,
  phone: string,
) {
  return request(app)
    .post("/v1/auth/login/request")
    .send({ phone, whatsappOptIn: true });
}

async function verifyLogin(
  app: ReturnType<typeof createApp>,
  phone: string,
  code = otpCodes.get(phone) ?? "000000",
) {
  return request(app).post("/v1/auth/login/verify").send({ phone, code });
}

async function refreshSession(
  app: ReturnType<typeof createApp>,
  refreshToken: string,
) {
  return request(app)
    .post("/v1/auth/refresh")
    .send({ refreshToken });
}

function recordIssuedToken(
  store: RefreshTokenService,
  token: string | undefined,
): void {
  if (token) {
    issuedRefreshTokens.push({ store, token });
  }
}

function sleep(milliseconds: number): Promise<void> {
  return new Promise((resolve) => setTimeout(resolve, milliseconds));
}

beforeAll(async () => {
  testRedis.on("error", (error) => {
    console.error("Login test Redis error:", error);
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
  schemaReady = true;
  await seedRoles(testPool);
  await seedAdmin(testPool);
}, 60_000);

afterAll(async () => {
  try {
    await Promise.all([
      ...[...testPhones].map((phone) =>
        Promise.all(
          [...otpStores].map((store) => store.clear(phone, "login")),
        ),
      ),
      ...issuedRefreshTokens.map(({ store, token }) => store.revoke(token)),
    ]);
  } finally {
    try {
      if (testPool) {
        try {
          if (schemaReady) {
            await testPool.query("DELETE FROM users WHERE email = $1", [
              env.ADMIN_EMAIL,
            ]);
          }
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
  }
}, 15_000);

describe("OTP login and token lifecycle", () => {
  it("authenticates admins using email and password, not phone OTP", async () => {
    const { app, refreshTokens } = createLoginApp();
    const response = await request(app)
      .post("/v1/auth/admin/login")
      .send({
        email: env.ADMIN_EMAIL.toUpperCase(),
        password: env.ADMIN_PASSWORD,
      });
    const adminRefreshToken = response.body.data?.tokens?.refreshToken as
      | string
      | undefined;
    recordIssuedToken(refreshTokens, adminRefreshToken);
    const invalidPassword = await request(app)
      .post("/v1/auth/admin/login")
      .send({ email: env.ADMIN_EMAIL, password: "incorrect-password" });
    const refreshed = adminRefreshToken
      ? await refreshSession(app, adminRefreshToken)
      : undefined;
    const phoneLogin = await requestLogin(app, "+243991234567");

    expect(response.status).toBe(200);
    expect(response.body.data.user).toMatchObject({
      email: env.ADMIN_EMAIL,
      phone: null,
      role: "admin",
    });
    expect(response.body.data.tokens.accessToken).toEqual(expect.any(String));
    expect(refreshed?.status).toBe(200);
    recordIssuedToken(
      refreshTokens,
      refreshed?.body.data?.tokens?.refreshToken as string | undefined,
    );
    expect(invalidPassword.status).toBe(401);
    expect(invalidPassword.body.error.code).toBe("AUTHENTICATION_FAILED");
    expect(phoneLogin.status).toBe(202);
    expect(otpCodes.has("+243991234567")).toBe(false);
  });

  it("authenticates an active user and issues a short-lived access JWT", async () => {
    const phone = newPhone();
    const userId = await createUser(phone);
    const { app, refreshTokens } = createLoginApp();

    expect((await requestLogin(app, phone)).status).toBe(202);
    const response = await verifyLogin(app, phone);
    const tokens = response.body.data.tokens;
    recordIssuedToken(refreshTokens, tokens?.refreshToken);

    expect(response.status).toBe(200);
    expect(response.body.data.user).toMatchObject({
      id: userId,
      phone,
      role: "passenger",
    });
    expect(typeof tokens.accessToken).toBe("string");
    expect(typeof tokens.refreshToken).toBe("string");
    expect(tokens.tokenType).toBe("Bearer");
    expect(tokens.expiresIn).toBe(
      durationToSeconds(env.JWT_ACCESS_EXPIRES_IN),
    );
    expect(tokens.refreshExpiresIn).toBe(3600);

    const claims = jwt.verify(tokens.accessToken, env.JWT_ACCESS_SECRET);
    if (typeof claims === "string") {
      throw new Error("Access token did not contain a JWT claims object");
    }
    expect(claims).toMatchObject({
      sub: userId,
      role: "passenger",
    });
    expect(claims.iat).toEqual(expect.any(Number));
    expect(claims.exp).toBe(
      claims.iat! + durationToSeconds(env.JWT_ACCESS_EXPIRES_IN),
    );
  });

  it("returns generic responses for unknown phone numbers", async () => {
    const phone = newPhone();
    const knownPhone = newPhone();
    await createUser(knownPhone);
    const { app } = createLoginApp();

    const knownRequest = await requestLogin(app, knownPhone);
    const requested = await requestLogin(app, phone);
    const verified = await verifyLogin(app, phone);

    expect(requested.status).toBe(202);
    expect(requested.body).toEqual(knownRequest.body);
    expect(otpCodes.has(phone)).toBe(false);
    expect(verified.status).toBe(401);
    expect(verified.body.error.code).toBe("AUTHENTICATION_FAILED");
  });

  it("rejects incorrect and expired login OTPs without revealing account state", async () => {
    const incorrectPhone = newPhone();
    await createUser(incorrectPhone);
    const normal = createLoginApp();
    await requestLogin(normal.app, incorrectPhone);
    const incorrect = await verifyLogin(
      normal.app,
      incorrectPhone,
      otpCodes.get(incorrectPhone) === "111111" ? "222222" : "111111",
    );
    expect(incorrect.status).toBe(401);
    expect(incorrect.body.error.code).toBe("AUTHENTICATION_FAILED");

    const expiredPhone = newPhone();
    await createUser(expiredPhone);
    const shortOtp = createLoginApp({ otpTtlSeconds: 1 });
    await requestLogin(shortOtp.app, expiredPhone);
    await sleep(1_100);

    const expired = await verifyLogin(shortOtp.app, expiredPhone);
    expect(expired.status).toBe(401);
    expect(expired.body.error.code).toBe("AUTHENTICATION_FAILED");
    await shortOtp.otp.clear(expiredPhone, "login");
  });

  it("does not issue login OTPs for inactive or unapproved users", async () => {
    const inactivePhone = newPhone();
    await createUser(inactivePhone, "passenger", "inactive");
    const pendingPhone = newPhone();
    await createUser(pendingPhone, "driver", "active", "pending");
    const unsupportedPhone = newPhone();
    const unsupportedRole = await testPool.query<{ id: string }>(
      "INSERT INTO roles (name) VALUES ('unsupported_test') RETURNING id",
    );
    await testPool.query(
      `INSERT INTO users (role_id, full_name, phone, language, status)
       VALUES ($1, 'Unsupported Role User', $2, 'fr', 'active')`,
      [unsupportedRole.rows[0].id, unsupportedPhone],
    );
    const { app } = createLoginApp();

    for (const phone of [inactivePhone, pendingPhone, unsupportedPhone]) {
      const requested = await requestLogin(app, phone);
      const verified = await verifyLogin(app, phone);

      expect(requested.status).toBe(202);
      expect(otpCodes.has(phone)).toBe(false);
      expect(verified.status).toBe(401);
      expect(verified.body.error.code).toBe("AUTHENTICATION_FAILED");
    }
  });

  it("rotates refresh tokens and rejects reuse of the previous token", async () => {
    const phone = newPhone();
    await createUser(phone);
    const { app, refreshTokens } = createLoginApp();
    await requestLogin(app, phone);
    const login = await verifyLogin(app, phone);
    const firstRefreshToken = login.body.data.tokens.refreshToken as string;
    recordIssuedToken(refreshTokens, firstRefreshToken);

    const refreshed = await refreshSession(app, firstRefreshToken);
    const secondRefreshToken = refreshed.body.data.tokens.refreshToken as string;
    recordIssuedToken(refreshTokens, secondRefreshToken);
    const reused = await refreshSession(app, firstRefreshToken);

    expect(refreshed.status).toBe(200);
    expect(refreshed.body.data.tokens.accessToken).not.toBe(
      login.body.data.tokens.accessToken,
    );
    expect(secondRefreshToken).not.toBe(firstRefreshToken);
    expect(reused.status).toBe(401);
    expect(reused.body.error.code).toBe("INVALID_REFRESH_TOKEN");
  });

  it("rejects expired and malformed refresh tokens", async () => {
    const phone = newPhone();
    await createUser(phone);
    const shortRefresh = createLoginApp({ refreshTtlSeconds: 1 });
    await requestLogin(shortRefresh.app, phone);
    const login = await verifyLogin(shortRefresh.app, phone);
    const token = login.body.data.tokens.refreshToken as string;
    recordIssuedToken(shortRefresh.refreshTokens, token);
    await sleep(1_100);

    const expired = await refreshSession(shortRefresh.app, token);
    const malformed = await refreshSession(shortRefresh.app, "not-a-refresh-token");

    expect(expired.status).toBe(401);
    expect(expired.body.error.code).toBe("INVALID_REFRESH_TOKEN");
    expect(malformed.status).toBe(401);
    expect(malformed.body.error.code).toBe("INVALID_REFRESH_TOKEN");
  });
});
