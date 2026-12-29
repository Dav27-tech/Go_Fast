import { Router } from "express";
import { authenticate } from "../../middlewares/authenticate";
import { createUserProfileController } from "./user-profile.controller";
import { UserProfileService } from "./user-profile.service";

export function createUserRouter(
  service: UserProfileService = new UserProfileService(),
): Router {
  const router = Router();
  const controller = createUserProfileController(service);

  router.get("/me", authenticate, controller.getMe);
  router.patch("/me", authenticate, controller.updateMe);

  return router;
}
