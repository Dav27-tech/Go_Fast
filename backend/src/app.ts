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
  app.use((request, response, next) => {
    const origin = request.get("origin");
    if (process.env.NODE_ENV === "production" || !origin) {
      next();
      return;
    }

    let parsedOrigin: URL;
    try {
      parsedOrigin = new URL(origin);
    } catch {
      next();
      return;
    }

    if (
      !["localhost", "127.0.0.1", "[::1]"].includes(parsedOrigin.hostname) ||
      !["http:", "https:"].includes(parsedOrigin.protocol)
    ) {
      next();
      return;
    }

    response.setHeader("Access-Control-Allow-Origin", origin);
    response.vary("Origin");
    response.setHeader(
      "Access-Control-Allow-Methods",
      "GET, POST, PATCH, DELETE, OPTIONS",
    );
    response.setHeader(
      "Access-Control-Allow-Headers",
      "Content-Type, Authorization",
    );

    if (request.method === "OPTIONS") {
      response.sendStatus(204);
      return;
    }

    next();
  });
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
