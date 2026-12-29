import type { RequestHandler } from "express";
import { parseRequestBody } from "../../utils/parse-request-body";
import { ApiError } from "../../utils/api-error";
import { UserProfileService } from "./user-profile.service";
import { updateUserProfileSchema } from "./user.schemas";

export function createUserProfileController(
  service: UserProfileService,
): {
  getMe: RequestHandler;
  updateMe: RequestHandler;
} {
  return {
    getMe: async (request, response) => {
      if (!request.user) {
        throw new ApiError(
          401,
          "AUTHENTICATION_REQUIRED",
          "Authentication is required",
        );
      }

      const profile = await service.getProfile(request.user.id);
      response.status(200).json({ data: profile });
    },
    updateMe: async (request, response) => {
      if (!request.user) {
        throw new ApiError(
          401,
          "AUTHENTICATION_REQUIRED",
          "Authentication is required",
        );
      }

      const input = parseRequestBody(updateUserProfileSchema, request.body);
      const profile = await service.updateProfile(request.user.id, input);
      response.status(200).json({ data: profile });
    },
  };
}
