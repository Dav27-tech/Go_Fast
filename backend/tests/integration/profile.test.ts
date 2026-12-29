import { randomUUID } from "node:crypto";
import jwt from "jsonwebtoken";
import { afterAll, beforeAll, describe, expect, it } from "vitest";
import { Pool } from "pg";
import request from "supertest";
import { env } from "../../src/config/env";
import { createApp } from "../../src/app";
import { authenticate } from "../../src/middlewares/authenticate";
import { authorizeRoles } from "../../src/middlewares/authorize-roles";
import { runMigrations } from "../../src/database/migrate";
import { seedRoles } from "../../src/database/seed";
import { UserProfileRepository } from "../../src/modules/users/user-profile.repository";
import { createUserRouter } from "../../src/modules/users/user.routes";
import { UserProfileService } from "../../src/modules/users/user-profile.service";
import { JwtService } from "../../src/utils/jwt";

const adminPool = new Pool({
  connectionString: env.DATABASE_URL,
  connectionTimeoutMillis: 3_000,
});
const testDatabaseName = `gofast_profile_${randomUUID().replace(/-/g, "")}`;

let testPool: Pool;
let databaseCreated = false;
let app: ReturnType<typeof createApp>;

async function createUser(
  phone: string,
  fullName: string,
  roleName: "passenger" | "driver" | "admin" | "support" = "passenger",
): Promise<string> {
  const role = await testPool.query<{ id: string }>(
    "SELECT id FROM roles WHERE name = $1",
    [roleName],
  );
  const result = await testPool.query<{ id: string }>(
    `INSERT INTO users (role_id, full_name, phone, language, status)
     VALUES ($1, $2, $3, 'fr', 'active')
     RETURNING id`,
    [role.rows[0].id, fullName, phone],
  );
  return result.rows[0].id;
}

function authorization(userId: string, role = "passenger"): string {
  return `Bearer ${new JwtService().createAccessToken({
    id: userId,
    role,
  })}`;
}

beforeAll(async () => {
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

  const profileService = new UserProfileService(
    new UserProfileRepository(testPool),
  );
  const usersRouter = createUserRouter(profileService);
  usersRouter.get(
    "/admin-only",
    authenticate,
    authorizeRoles("admin"),
    (_request, response) => response.status(204).end(),
  );
  app = createApp(undefined, usersRouter);
}, 60_000);

afterAll(async () => {
  try {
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
    }
  }
}, 15_000);

describe("authenticated user profiles", () => {
  it("returns HTTP 401 when authentication is missing, invalid, or expired", async () => {
    const userId = randomUUID();
    const missing = await request(app).get("/v1/users/me");
    const invalid = await request(app)
      .get("/v1/users/me")
      .set("Authorization", "Bearer invalid-token");
    const expiredToken = jwt.sign(
      { role: "passenger" },
      env.JWT_ACCESS_SECRET,
      { subject: userId, expiresIn: -1 },
    );
    const expired = await request(app)
      .get("/v1/users/me")
      .set("Authorization", `Bearer ${expiredToken}`);

    expect(missing.status).toBe(401);
    expect(invalid.status).toBe(401);
    expect(expired.status).toBe(401);
    expect(expired.body.error.code).toBe("ACCESS_TOKEN_EXPIRED");
  });

  it("returns HTTP 403 when a valid user role lacks permission", async () => {
    const userId = await createUser("+243990000001", "Passenger User");

    const response = await request(app)
      .get("/v1/users/admin-only")
      .set("Authorization", authorization(userId));

    expect(response.status).toBe(403);
    expect(response.body.error.code).toBe("INSUFFICIENT_PERMISSIONS");
  });

  it("retrieves only the profile identified by the authenticated token", async () => {
    const ownerId = await createUser("+243990000002", "Owner Profile");
    const otherId = await createUser("+243990000003", "Other Profile");

    const response = await request(app)
      .get(`/v1/users/me?userId=${otherId}`)
      .set("Authorization", authorization(ownerId));

    expect(response.status).toBe(200);
    expect(response.body.data).toMatchObject({
      id: ownerId,
      fullName: "Owner Profile",
      phone: "+243990000002",
      role: "passenger",
    });
    expect(response.body.data.id).not.toBe(otherId);

    const updatedOwner = await request(app)
      .patch(`/v1/users/me?userId=${otherId}`)
      .set("Authorization", authorization(ownerId))
      .send({ fullName: "Owner Updated" });
    const otherProfile = await testPool.query<{ fullName: string }>(
      "SELECT full_name AS \"fullName\" FROM users WHERE id = $1",
      [otherId],
    );

    expect(updatedOwner.status).toBe(200);
    expect(updatedOwner.body.data).toMatchObject({
      id: ownerId,
      fullName: "Owner Updated",
    });
    expect(otherProfile.rows[0].fullName).toBe("Other Profile");
  });

  it("updates only the authenticated user's name and preferred language", async () => {
    const userId = await createUser("+243990000004", "Before Update");

    const response = await request(app)
      .patch("/v1/users/me")
      .set("Authorization", authorization(userId))
      .send({ fullName: " Updated Name ", language: "en" });

    expect(response.status).toBe(200);
    expect(response.body.data).toMatchObject({
      id: userId,
      fullName: "Updated Name",
      phone: "+243990000004",
      language: "en",
    });
  });

  it("rejects phone changes and invalid profile data", async () => {
    const userId = await createUser("+243990000005", "Unchanged User");
    const token = authorization(userId);

    const phoneChange = await request(app)
      .patch("/v1/users/me")
      .set("Authorization", token)
      .send({ phone: "+243990000006" });
    const invalid = await request(app)
      .patch("/v1/users/me")
      .set("Authorization", token)
      .send({ fullName: "  ", language: "sw" });
    const suppliedId = await request(app)
      .patch("/v1/users/me")
      .set("Authorization", token)
      .send({ fullName: "Not Allowed", userId: randomUUID() });

    expect(phoneChange.status).toBe(400);
    expect(phoneChange.body.error.code).toBe("VALIDATION_ERROR");
    expect(invalid.status).toBe(400);
    expect(invalid.body.error.code).toBe("VALIDATION_ERROR");
    expect(suppliedId.status).toBe(400);
    expect(suppliedId.body.error.code).toBe("VALIDATION_ERROR");

    const unchanged = await request(app)
      .get("/v1/users/me")
      .set("Authorization", token);
    expect(unchanged.body.data).toMatchObject({
      fullName: "Unchanged User",
      phone: "+243990000005",
      language: "fr",
    });
  });

  it("returns 404 for a valid token whose user no longer exists", async () => {
    const response = await request(app)
      .get("/v1/users/me")
      .set("Authorization", authorization(randomUUID()));

    expect(response.status).toBe(404);
    expect(response.body.error.code).toBe("USER_NOT_FOUND");
  });
});
