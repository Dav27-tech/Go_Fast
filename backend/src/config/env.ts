import "dotenv/config";
import { z } from "zod";

const developmentAccessSecret =
  "gofast-development-access-secret-change-before-deploying";
const developmentRefreshSecret =
  "gofast-development-refresh-secret-change-before-deploying";
const developmentOtpHashSecret =
  "gofast-development-otp-hash-secret-change-before-deploying";
const developmentPostgresPassword = "gofast_dev_password";
const developmentDatabaseUrl =
  "postgres://gofast_user:gofast_dev_password@db:5432/gofast_db";
const developmentRedisUrl = "redis://redis:6379";
const developmentAdminEmail = "admin@gofast.dev";
const developmentAdminPassword = "GofastAdminDev123!";

const envSchema = z
  .object({
    NODE_ENV: z.enum(["development", "test", "production"]).default("development"),
    PORT: z.coerce.number().int().min(1).max(65535).default(3000),
    POSTGRES_DB: z.string().default("gofast_db"),
    POSTGRES_USER: z.string().default("gofast_user"),
    POSTGRES_PASSWORD: z.string().default("gofast_dev_password"),
    DATABASE_URL: z
      .url()
      .default("postgres://gofast_user:gofast_dev_password@db:5432/gofast_db"),
    REDIS_URL: z.url().default("redis://redis:6379"),
    JWT_ACCESS_SECRET: z.string().min(32).default(developmentAccessSecret),
    JWT_REFRESH_SECRET: z.string().min(32).default(developmentRefreshSecret),
    JWT_ACCESS_EXPIRES_IN: z.string().regex(/^[1-9]\d*[smhd]$/).default("15m"),
    JWT_REFRESH_EXPIRES_IN: z.string().regex(/^[1-9]\d*[smhd]$/).default("30d"),
    OTP_HASH_SECRET: z.string().min(32).default(developmentOtpHashSecret),
    ADMIN_EMAIL: z.string().email().transform((email) => email.toLowerCase()).default(developmentAdminEmail),
    ADMIN_PASSWORD: z
      .string()
      .min(12)
      .refine((password) => Buffer.byteLength(password, "utf8") <= 72)
      .default(developmentAdminPassword),
  })
  .superRefine((env, context) => {
    if (env.JWT_ACCESS_SECRET === env.JWT_REFRESH_SECRET) {
      context.addIssue({
        code: "custom",
        message: "Access and refresh token secrets must be different",
      });
    }

    if (
      new Set([
        env.JWT_ACCESS_SECRET,
        env.JWT_REFRESH_SECRET,
        env.OTP_HASH_SECRET,
      ]).size !== 3
    ) {
      context.addIssue({
        code: "custom",
        message: "Authentication secrets must be independently configured",
      });
    }

    if (
      env.NODE_ENV === "production" &&
      (env.JWT_ACCESS_SECRET === developmentAccessSecret ||
        env.JWT_REFRESH_SECRET === developmentRefreshSecret ||
        env.OTP_HASH_SECRET === developmentOtpHashSecret ||
        env.POSTGRES_PASSWORD === developmentPostgresPassword ||
        env.DATABASE_URL === developmentDatabaseUrl ||
        env.REDIS_URL === developmentRedisUrl ||
        env.ADMIN_EMAIL === developmentAdminEmail ||
        env.ADMIN_PASSWORD === developmentAdminPassword)
    ) {
      context.addIssue({
        code: "custom",
        message:
          "Production credentials, token secrets, database credentials, and service URLs must not use development defaults",
      });
    }
  });

export function parseEnvironment(environment: NodeJS.ProcessEnv) {
  const parsedEnv = envSchema.safeParse(environment);

  if (!parsedEnv.success) {
    throw new Error(
      `Invalid environment configuration: ${parsedEnv.error.message}`,
    );
  }

  return parsedEnv.data;
}

export const env = parseEnvironment(process.env);
