import { describe, expect, it } from "vitest";
import { parseEnvironment } from "../../src/config/env";

const uniqueProductionSecrets = {
  JWT_ACCESS_SECRET: "a".repeat(32),
  JWT_REFRESH_SECRET: "b".repeat(32),
  OTP_HASH_SECRET: "c".repeat(32),
};

describe("environment configuration", () => {
  it("rejects production configuration that retains development service defaults", () => {
    expect(() =>
      parseEnvironment({
        NODE_ENV: "production",
        ...uniqueProductionSecrets,
        POSTGRES_PASSWORD: "gofast_dev_password",
        DATABASE_URL:
          "postgres://gofast_user:gofast_dev_password@db:5432/gofast_db",
        REDIS_URL: "redis://redis:6379",
      }),
    ).toThrow("must not use development defaults");
  });

  it("accepts production configuration with distinct secrets and service settings", () => {
    expect(
      parseEnvironment({
        NODE_ENV: "production",
        ...uniqueProductionSecrets,
        POSTGRES_PASSWORD: "a-production-password",
        DATABASE_URL:
          "postgres://gofast_user:a-production-password@db.prod:5432/gofast_db",
        REDIS_URL: "redis://redis.prod:6379",
        ADMIN_EMAIL: "administrator@example.org",
        ADMIN_PASSWORD: "ProductionAdminPassword123!",
        OTP_DELIVERY_PROVIDER: "whatsapp",
        WHATSAPP_ACCESS_TOKEN: "production-access-token",
        WHATSAPP_PHONE_NUMBER_ID: "123456789",
        WHATSAPP_OTP_TEMPLATE_NAME: "gofast_otp",
      }).NODE_ENV,
    ).toBe("production");
  });

  it("requires complete WhatsApp configuration when that provider is selected", () => {
    expect(() =>
      parseEnvironment({
        ...uniqueProductionSecrets,
        OTP_DELIVERY_PROVIDER: "whatsapp",
      }),
    ).toThrow("WhatsApp OTP delivery requires");
  });
});
