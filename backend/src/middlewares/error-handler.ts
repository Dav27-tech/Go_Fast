import type { ErrorRequestHandler } from "express";
import { ApiError } from "../utils/api-error";

export const errorHandler: ErrorRequestHandler = (error, _request, response, _next) => {
  const bodyParserErrorType =
    typeof error === "object" &&
    error !== null &&
    "type" in error
      ? error.type
      : undefined;

  if (bodyParserErrorType === "entity.parse.failed") {
    response.status(400).json({
      error: {
        code: "INVALID_JSON",
        message: "Request body must contain valid JSON",
      },
    });
    return;
  }

  if (bodyParserErrorType === "entity.too.large") {
    response.status(413).json({
      error: {
        code: "PAYLOAD_TOO_LARGE",
        message: "Request body exceeds the allowed size",
      },
    });
    return;
  }

  if (error instanceof ApiError) {
    if (error.statusCode >= 500) {
      console.error("Request failed:", error.cause ?? error);
    }

    response.status(error.statusCode).json({
      error: {
        code: error.code,
        message: error.message,
        ...(error.details === undefined ? {} : { details: error.details }),
      },
    });
    return;
  }

  console.error("Unhandled request error:", error);
  response.status(500).json({
    error: {
      code: "INTERNAL_SERVER_ERROR",
      message: "Internal server error",
    },
  });
};
