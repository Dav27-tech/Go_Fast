import type { RequestHandler } from "express";
import { ApiError } from "../../utils/api-error";
import { parseRequestBody } from "../../utils/parse-request-body";
import {
  adminLoginSchema,
  loginRequestSchema,
  loginVerificationSchema,
  otpRequestSchema,
  otpVerificationSchema,
  refreshTokenSchema,
} from "./auth.schemas";
import { AuthenticationService } from "./authentication.service";
import { RegistrationService } from "./registration.service";

export function createAuthController(
  registrationService: RegistrationService,
  authenticationService: AuthenticationService,
): {
  requestOtp: RequestHandler;
  verifyOtp: RequestHandler;
  requestLoginOtp: RequestHandler;
  verifyLoginOtp: RequestHandler;
  loginAdmin: RequestHandler;
  refresh: RequestHandler;
} {
  return {
    requestOtp: async (request, response) => {
      const input = parseRequestBody(otpRequestSchema, request.body);
      const result = await registrationService.requestOtp(input);

      response.status(202).json({
        data: {
          status: "otp_requested",
          expiresInSeconds: result.expiresInSeconds,
          resendAfterSeconds: result.resendAfterSeconds,
        },
      });
    },
    verifyOtp: async (request, response) => {
      const input = parseRequestBody(otpVerificationSchema, request.body);
      const user = await registrationService.verifyOtp(input);

      response.status(201).json({
        data: user,
      });
    },
    requestLoginOtp: async (request, response) => {
      const input = parseRequestBody(loginRequestSchema, request.body);
      const result = await authenticationService.requestLoginOtp(input.phone);

      response.status(202).json({
        data: {
          status: "otp_requested",
          expiresInSeconds: result.expiresInSeconds,
          resendAfterSeconds: result.resendAfterSeconds,
        },
      });
    },
    verifyLoginOtp: async (request, response) => {
      const input = parseRequestBody(loginVerificationSchema, request.body);
      const result = await authenticationService.verifyLoginOtp(
        input.phone,
        input.code,
      );

      response.status(200).json({ data: result });
    },
    loginAdmin: async (request, response) => {
      const input = parseRequestBody(adminLoginSchema, request.body);
      const result = await authenticationService.loginAdmin(input);

      response.status(200).json({ data: result });
    },
    refresh: async (request, response) => {
      const input = parseRequestBody(refreshTokenSchema, request.body);
      const result = await authenticationService.refreshSession(
        input.refreshToken,
      );

      response.status(200).json({ data: result });
    },
  };
}
