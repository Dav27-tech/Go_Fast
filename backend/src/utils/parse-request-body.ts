import { z } from "zod";
import { ApiError } from "./api-error";

export function parseRequestBody<T>(schema: z.ZodType<T>, body: unknown): T {
  const result = schema.safeParse(body);

  if (!result.success) {
    throw new ApiError(
      400,
      "VALIDATION_ERROR",
      "Request body is invalid",
      result.error.issues.map((issue) => ({
        field: issue.path.join("."),
        message: issue.message,
      })),
    );
  }

  return result.data;
}
