import { z } from "zod";

export const updateUserProfileSchema = z
  .object({
    fullName: z.string().trim().min(1).max(150).optional(),
    language: z.enum(["fr", "en"]).optional(),
  })
  .strict()
  .refine(
    (profile) =>
      profile.fullName !== undefined || profile.language !== undefined,
    { message: "At least one profile field must be provided" },
  );

export type UpdateUserProfileInput = z.infer<typeof updateUserProfileSchema>;
