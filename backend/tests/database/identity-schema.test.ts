import { randomUUID } from "node:crypto";
import { afterAll, beforeAll, describe, expect, it } from "vitest";
import { Pool } from "pg";
import bcrypt from "bcryptjs";
import { env } from "../../src/config/env";
import { runMigrations } from "../../src/database/migrate";
import { seedAdmin, seedRoles } from "../../src/database/seed";

const adminPool = new Pool({
  connectionString: env.DATABASE_URL,
  connectionTimeoutMillis: 3_000,
});
let testPool: Pool | undefined;
let testDatabaseName: string | undefined;
let databaseCreated = false;
let schemaReady = false;

beforeAll(async () => {
  testDatabaseName = `gofast_test_${randomUUID().replace(/-/g, "")}`;
  await adminPool.query(`CREATE DATABASE "${testDatabaseName}"`);
  databaseCreated = true;

  const testDatabaseUrl = new URL(env.DATABASE_URL);
  testDatabaseUrl.pathname = `/${testDatabaseName}`;
  testPool = new Pool({
    connectionString: testDatabaseUrl.toString(),
    connectionTimeoutMillis: 3_000,
  });

  const applied = await runMigrations("up", { pool: testPool });
  expect(applied).toEqual([
    "001_enable_postgis",
    "002_identity_tables",
    "003_driver_profile_association",
    "004_admin_email_password_auth",
  ]);
  schemaReady = true;
  await seedRoles(testPool);
  await seedAdmin(testPool);
}, 60_000);

afterAll(async () => {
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
      if (databaseCreated && testDatabaseName) {
        await adminPool.query(
          `DROP DATABASE IF EXISTS "${testDatabaseName}" WITH (FORCE)`,
        );
      }
    } finally {
      await adminPool.end();
    }
  }
}, 15_000);

describe("identity database migrations", () => {
  it("does not reapply completed migrations", async () => {
    const applied = await runMigrations("up", { pool: testPool });

    expect(applied).toEqual([]);
  });

  it("installs PostGIS", async () => {
    const result = await testPool!.query<{ version: string }>(
      "SELECT postgis_full_version() AS version",
    );

    expect(result.rows[0].version).toContain("POSTGIS");
  });

  it("adds the optional UUID association identifier from the project definition", async () => {
    const column = await testPool!.query<{
      dataType: string;
      isNullable: string;
    }>(
      `SELECT data_type AS "dataType", is_nullable AS "isNullable"
       FROM information_schema.columns
       WHERE table_schema = 'public'
         AND table_name = 'driver_profiles'
         AND column_name = 'association_id'`,
    );

    expect(column.rows).toEqual([
      { dataType: "uuid", isNullable: "YES" },
    ]);
  });

  it("seeds the four supported roles without duplicates", async () => {
    await seedRoles(testPool);
    await seedRoles(testPool);

    const result = await testPool!.query<{ name: string }>(
      "SELECT name FROM roles ORDER BY name",
    );

    expect(result.rows.map(({ name }) => name)).toEqual([
      "admin",
      "driver",
      "passenger",
      "support",
    ]);
  });

  it("seeds an idempotent admin with email/password credentials and no phone", async () => {
    await seedAdmin(testPool);
    const result = await testPool!.query<{
      email: string;
      phone: string | null;
      passwordHash: string;
      role: string;
    }>(
      `SELECT users.email,
              users.phone,
              users.password_hash AS "passwordHash",
              roles.name AS role
       FROM users
       JOIN roles ON roles.id = users.role_id
       WHERE users.email = $1`,
      [env.ADMIN_EMAIL],
    );

    expect(result.rows).toHaveLength(1);
    expect(result.rows[0]).toMatchObject({
      email: env.ADMIN_EMAIL,
      phone: null,
      role: "admin",
    });
    expect(result.rows[0].passwordHash).not.toBe(env.ADMIN_PASSWORD);
    await expect(
      bcrypt.compare(env.ADMIN_PASSWORD, result.rows[0].passwordHash),
    ).resolves.toBe(true);
  });

  it("enforces unique international phone numbers", async () => {
    const role = await testPool!.query<{ id: string }>(
      "SELECT id FROM roles WHERE name = 'passenger'",
    );
    const insertUser = (phone: string) =>
      testPool!.query(
        `INSERT INTO users (role_id, full_name, phone, language, status)
         VALUES ($1, 'Test Passenger', $2, 'fr', 'active')`,
        [role.rows[0].id, phone],
      );
    const phone = "+243990000001";

    await insertUser(phone);
    await expect(insertUser(phone)).rejects.toMatchObject({ code: "23505" });
    await expect(insertUser("0990000001")).rejects.toMatchObject({
      code: "23514",
    });
  });

  it("enforces user-role and driver-profile foreign keys", async () => {
    await expect(
      testPool!.query(
        `INSERT INTO users (role_id, full_name, phone, language, status)
         VALUES ($1, 'Unknown Role', '+243990000002', 'fr', 'active')`,
        [randomUUID()],
      ),
    ).rejects.toMatchObject({ code: "23503" });

    await expect(
      testPool!.query(
        `INSERT INTO driver_profiles (user_id, verification_status)
         VALUES ($1, 'pending')`,
        [randomUUID()],
      ),
    ).rejects.toMatchObject({ code: "23503" });
  });

  it("rolls migrations back in reverse order and can reapply them", async () => {
    await testPool!.query("DELETE FROM users WHERE email = $1", [env.ADMIN_EMAIL]);
    const rolledBack = await runMigrations("down", {
      pool: testPool,
      all: true,
    });

    expect(rolledBack).toEqual([
      "004_admin_email_password_auth",
      "003_driver_profile_association",
      "002_identity_tables",
      "001_enable_postgis",
    ]);

    const tables = await testPool!.query<{ users: string | null }>(
      "SELECT to_regclass('users') AS users",
    );
    const extension = await testPool!.query<{ installed: boolean }>(
      "SELECT EXISTS (SELECT 1 FROM pg_extension WHERE extname = 'postgis') AS installed",
    );

    expect(tables.rows[0].users).toBeNull();
    expect(extension.rows[0].installed).toBe(false);
    await expect(runMigrations("up", { pool: testPool })).resolves.toEqual([
      "001_enable_postgis",
      "002_identity_tables",
      "003_driver_profile_association",
      "004_admin_email_password_auth",
    ]);
    await seedRoles(testPool);
  });
});
