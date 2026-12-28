import { readFile, readdir } from "node:fs/promises";
import { join } from "node:path";
import type { Pool, PoolClient } from "pg";
import { checkDatabaseConnection, database } from "../config/database";

type MigrationDirection = "up" | "down";

interface Migration {
  id: string;
  upFile: string;
  downFile: string;
}

interface MigrationOptions {
  pool?: Pool;
  migrationsDirectory?: string;
  all?: boolean;
}

const migrationLock = [1196576846, 1] as const;
const defaultMigrationsDirectory = join(
  process.cwd(),
  "src",
  "database",
  "migrations",
);

async function loadMigrations(directory: string): Promise<Migration[]> {
  const files = await readdir(directory);
  const upFiles = files.filter((file) => /^\d+_[a-z0-9_]+\.up\.sql$/.test(file));

  const migrations = upFiles.map((upFile) => {
    const id = upFile.slice(0, -".up.sql".length);
    const downFile = `${id}.down.sql`;

    if (!files.includes(downFile)) {
      throw new Error(`Missing rollback SQL for migration "${id}"`);
    }

    return { id, upFile, downFile };
  });

  return migrations.sort((left, right) => {
    const leftNumber = Number(left.id.split("_", 1)[0]);
    const rightNumber = Number(right.id.split("_", 1)[0]);
    return leftNumber - rightNumber || left.id.localeCompare(right.id);
  });
}

async function executeMigration(
  client: PoolClient,
  migration: Migration,
  direction: MigrationDirection,
  directory: string,
): Promise<void> {
  const migrationFile =
    direction === "up" ? migration.upFile : migration.downFile;
  const sql = await readFile(join(directory, migrationFile), "utf8");

  await client.query("BEGIN");
  try {
    await client.query(sql);

    if (direction === "up") {
      await client.query("INSERT INTO schema_migrations (id) VALUES ($1)", [
        migration.id,
      ]);
    } else {
      await client.query("DELETE FROM schema_migrations WHERE id = $1", [
        migration.id,
      ]);
    }

    await client.query("COMMIT");
  } catch (error) {
    await client.query("ROLLBACK");
    throw new Error(`Failed to run ${direction} migration "${migration.id}"`, {
      cause: error,
    });
  }
}

export async function runMigrations(
  direction: MigrationDirection,
  options: MigrationOptions = {},
): Promise<string[]> {
  const pool = options.pool ?? database;
  const directory = options.migrationsDirectory ?? defaultMigrationsDirectory;
  const migrations = await loadMigrations(directory);
  const client = await pool.connect();
  let lockAcquired = false;

  try {
    await client.query("SELECT pg_advisory_lock($1, $2)", [...migrationLock]);
    lockAcquired = true;
    await client.query(`
      CREATE TABLE IF NOT EXISTS schema_migrations (
        id TEXT PRIMARY KEY,
        applied_at TIMESTAMPTZ NOT NULL DEFAULT now()
      )
    `);

    const appliedResult = await client.query<{ id: string }>(
      "SELECT id FROM schema_migrations ORDER BY id",
    );
    const appliedIds = new Set(appliedResult.rows.map(({ id }) => id));
    const knownIds = new Set(migrations.map(({ id }) => id));
    const unknownMigrations = [...appliedIds].filter((id) => !knownIds.has(id));

    if (unknownMigrations.length > 0) {
      throw new Error(
        `Database contains migrations missing from this build: ${unknownMigrations.join(", ")}`,
      );
    }

    const pendingUp = migrations.filter(({ id }) => !appliedIds.has(id));
    const pendingDown = migrations
      .filter(({ id }) => appliedIds.has(id))
      .reverse();
    const pending =
      direction === "up"
        ? pendingUp
        : options.all
          ? pendingDown
          : pendingDown.slice(0, 1);
    const completed: string[] = [];

    for (const migration of pending) {
      await executeMigration(client, migration, direction, directory);
      completed.push(migration.id);
    }

    return completed;
  } finally {
    try {
      if (lockAcquired) {
        await client.query("SELECT pg_advisory_unlock($1, $2)", [...migrationLock]);
      }
    } finally {
      client.release();
    }
  }
}

async function main(): Promise<void> {
  const direction = process.argv[2];
  const all = process.argv.includes("--all");

  if (direction !== "up" && direction !== "down") {
    throw new Error("Usage: migrate.ts <up|down> [--all]");
  }

  try {
    await checkDatabaseConnection();
    const completed = await runMigrations(direction, { all });
    console.info(
      completed.length > 0
        ? `${direction === "up" ? "Applied" : "Rolled back"} migrations: ${completed.join(", ")}`
        : "No migrations to run.",
    );
  } finally {
    await database.end();
  }
}

if (require.main === module) {
  void main().catch((error: unknown) => {
    console.error("Database migration failed:", error);
    process.exitCode = 1;
  });
}
