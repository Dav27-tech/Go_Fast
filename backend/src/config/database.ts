import { Pool } from "pg";
import { env } from "./env";

export const database = new Pool({
  connectionString: env.DATABASE_URL,
});

export async function checkDatabaseConnection(): Promise<void> {
  await database.query("SELECT 1");
}

database.on("error", (error) => {
  console.error("Unexpected PostgreSQL pool error:", error);
});
