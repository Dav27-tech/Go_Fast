import { z } from "zod";

export const internationalPhoneSchema = z
  .string()
  .regex(/^\+[1-9]\d{1,14}$/, "Phone number must use international E.164 format");

export const loginRequestSchema = z
  .object({
    phone: internationalPhoneSchema,
    whatsappOptIn: z.literal(true),
  })
  .strict();

export const adminLoginSchema = z
  .object({
    email: z.string().trim().email().max(254).transform((email) => email.toLowerCase()),
    password: z
      .string()
      .min(1)
      .refine((password) => Buffer.byteLength(password, "utf8") <= 72),
  })
  .strict();

export const loginVerificationSchema = z
  .object({
    phone: internationalPhoneSchema,
    code: z.string().regex(/^\d{6}$/, "Code must contain six digits"),
  })
  .strict();

export const refreshTokenSchema = z
  .object({
    refreshToken: z.string().min(1).max(128),
  })
  .strict();

export const otpRequestSchema = z
  .object({
    fullName: z.string().trim().min(1).max(150),
    phone: internationalPhoneSchema,
    language: z.enum(["fr", "en"]),
    accountType: z.enum(["passenger", "driver"]),
    whatsappOptIn: z.literal(true),
  })
  .strict();

export const otpVerificationSchema = z
  .object({
    phone: internationalPhoneSchema,
    code: z.string().regex(/^\d{6}$/, "Code must contain six digits"),
  })
  .strict();

export const storedOtpSchema = z.discriminatedUnion("purpose", [
  z
    .object({
      purpose: z.literal("registration"),
      fullName: z.string().min(1).max(150),
      language: z.enum(["fr", "en"]),
      accountType: z.enum(["passenger", "driver"]),
      codeHash: z.string().regex(/^[a-f0-9]{64}$/),
    })
    .strict(),
  z
    .object({
      purpose: z.literal("login"),
      codeHash: z.string().regex(/^[a-f0-9]{64}$/),
    })
    .strict(),
]);

export type OtpRequestInput = z.infer<typeof otpRequestSchema>;
export type OtpVerificationInput = z.infer<typeof otpVerificationSchema>;
export type LoginVerificationInput = z.infer<typeof loginVerificationSchema>;
export type AdminLoginInput = z.infer<typeof adminLoginSchema>;
