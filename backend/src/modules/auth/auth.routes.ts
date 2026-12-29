import { Router } from "express";
import { createAuthController } from "./auth.controller";
import { AuthenticationService } from "./authentication.service";
import { RegistrationService } from "./registration.service";

export function createAuthRouter(
  registrationService: RegistrationService = new RegistrationService(),
  authenticationService: AuthenticationService = new AuthenticationService(),
): Router {
  const router = Router();
  const controller = createAuthController(
    registrationService,
    authenticationService,
  );

  router.post("/otp/request", controller.requestOtp);
  router.post("/otp/verify", controller.verifyOtp);
  router.post("/login/request", controller.requestLoginOtp);
  router.post("/login/verify", controller.verifyLoginOtp);
  router.post("/admin/login", controller.loginAdmin);
  router.post("/refresh", controller.refresh);

  return router;
}
