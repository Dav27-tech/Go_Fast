import type { RequestHandler } from "express";
import { ApiError } from "../utils/api-error";
import type { ApplicationRole } from "../types/authenticated-user";

export function authorizeRoles(
  ...allowedRoles: ApplicationRole[]
): RequestHandler {
  if (allowedRoles.length === 0) {
    throw new Error("At least one authorized role must be specified");
  }

  return (request, _response, next) => {
    if (!request.user) {
      next(
        new ApiError(
          401,
          "AUTHENTICATION_REQUIRED",
          "Authentication is required",
        ),
      );
      return;
    }

    if (!allowedRoles.includes(request.user.role)) {
      next(
        new ApiError(
          403,
          "INSUFFICIENT_PERMISSIONS",
          "You do not have permission to access this resource",
        ),
      );
      return;
    }

    next();
  };
}
