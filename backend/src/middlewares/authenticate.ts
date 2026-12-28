import type { RequestHandler } from "express";
import jwt from "jsonwebtoken";
import { z } from "zod";
import { env } from "../config/env";
import { ApiError } from "../utils/api-error";
import {
  applicationRoles,
  type AuthenticatedUser,
} from "../types/authenticated-user";

const accessClaimsSchema = z.object({
  sub: z.string().uuid(),
  role: z.enum(applicationRoles),
  iat: z.number().int().nonnegative(),
  exp: z.number().int().positive(),
});

export const authenticate: RequestHandler = (request, _response, next) => {
  const authorization = request.get("authorization");
  const match = authorization?.match(/^Bearer ([^\s]+)$/i);
  if (!match) {
    next(
      new ApiError(
        401,
        "AUTHENTICATION_REQUIRED",
        "A valid Bearer access token is required",
      ),
    );
    return;
  }

  let authenticatedUser: AuthenticatedUser | undefined;
  let expired = false;
  try {
    const claims = jwt.verify(match[1], env.JWT_ACCESS_SECRET, {
      algorithms: ["HS256"],
    });
    const parsedClaims =
      typeof claims === "string" ? null : accessClaimsSchema.safeParse(claims);

    if (parsedClaims?.success) {
      authenticatedUser = {
        id: parsedClaims.data.sub,
        role: parsedClaims.data.role,
      };
    }
  } catch (error) {
    expired = error instanceof jwt.TokenExpiredError;
  }

  if (!authenticatedUser) {
    next(
      new ApiError(
        401,
        expired ? "ACCESS_TOKEN_EXPIRED" : "INVALID_ACCESS_TOKEN",
        expired ? "Access token has expired" : "Access token is invalid",
      ),
    );
    return;
  }

  request.user = authenticatedUser;
  next();
};
