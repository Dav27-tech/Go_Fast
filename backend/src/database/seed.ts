import bcrypt from "bcryptjs";
import type { Pool } from "pg";
import { checkDatabaseConnection, database } from "../config/database";
import { env } from "../config/env";

const roleNames = ["passenger", "driver", "admin", "support"];
const passwordHashRounds = 12;

export async function seedRoles(pool: Pool = database): Promise<void> {
  await pool.query(
    `INSERT INTO roles (name)
     SELECT role_name
     FROM unnest($1::VARCHAR[]) AS role_to_seed(role_name)
     ON CONFLICT (name) DO NOTHING`,
    [roleNames],
  );
}

export async function seedAdmin(
  pool: Pool = database,
  email = env.ADMIN_EMAIL,
  password = env.ADMIN_PASSWORD,
): Promise<void> {
  const normalizedEmail = email.trim().toLowerCase();
  const passwordHash = await bcrypt.hash(password, passwordHashRounds);
  const result = await pool.query<{ id: string }>(
    `INSERT INTO users (
       role_id,
       full_name,
       phone,
       email,
       password_hash,
       language,
       status
     )
     SELECT roles.id, 'GOFAST Administrator', NULL, $1, $2, 'fr', 'active'
     FROM roles
     WHERE roles.name = 'admin'
     ON CONFLICT (email) WHERE email IS NOT NULL
     DO UPDATE SET
       password_hash = EXCLUDED.password_hash,
       status = 'active',
       updated_at = now()
     WHERE users.role_id = (
       SELECT id FROM roles WHERE name = 'admin'
     )
     RETURNING id`,
    [normalizedEmail, passwordHash],
  );

  if (result.rowCount !== 1) {
    throw new Error(
      `Unable to seed admin "${normalizedEmail}": email is assigned to a non-admin account or the admin role is missing`,
    );
  }
}

async function main(): Promise<void> {
  try {
    await checkDatabaseConnection();
    await seedRoles();
    await seedAdmin();
    console.info(
      `Seeded application roles and admin account "${env.ADMIN_EMAIL}".`,
    );
  } finally {
    await database.end();
  }
}

if (require.main === module) {
  void main().catch((error: unknown) => {
    console.error("Database seeding failed:", error);
    process.exitCode = 1;
  });
}
