import express from "express";
import type { Router } from "express";
import swaggerUi from "swagger-ui-express";
import { createAuthRouter } from "./modules/auth/auth.routes";
import { errorHandler } from "./middlewares/error-handler";
import { requestLogger } from "./middlewares/request-logger";
import { createUserRouter } from "./modules/users/user.routes";
import { openApiDocument } from "./docs/openapi";

export function createApp(
  authRouter: Router = createAuthRouter(),
  userRouter: Router = createUserRouter(),
) {
  const app = express();

  app.use(requestLogger);
  app.use(express.json());
  app.use("/v1/auth", authRouter);
  app.use("/v1/users", userRouter);
  app.get("/api-docs.json", (_request, response) => {
    response.json(openApiDocument);
  });
  app.use(
    "/api-docs",
    swaggerUi.serve,
    swaggerUi.setup(openApiDocument, {
      explorer: true,
      customSiteTitle: "GOFAST API Documentation",
    }),
  );

  app.get("/health", (_request, response) => {
    response.status(200).json({
      status: "ok",
      service: "gofast-api",
    });
  });

  app.use((_request, response) => {
    response.status(404).json({
      error: {
        code: "NOT_FOUND",
        message: "Not found",
      },
    });
  });

  app.use(errorHandler);

  return app;
}

export const app = createApp();
