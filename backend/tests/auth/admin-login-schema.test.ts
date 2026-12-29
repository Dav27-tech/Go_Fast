import { describe, expect, it } from "vitest";
import { adminLoginSchema } from "../../src/modules/auth/auth.schemas";

describe("administrator login validation", () => {
  it("normalizes the email and accepts the password without altering it", () => {
    expect(
      adminLoginSchema.parse({
        email: " Admin@GoFast.dev ",
        password: "GofastAdminDev123!",
      }),
    ).toEqual({
      email: "admin@gofast.dev",
      password: "GofastAdminDev123!",
    });
  });

  it("rejects passwords beyond bcrypt's input byte limit", () => {
    expect(
      adminLoginSchema.safeParse({
        email: "admin@gofast.dev",
        password: "é".repeat(37),
      }).success,
    ).toBe(false);
  });
});
