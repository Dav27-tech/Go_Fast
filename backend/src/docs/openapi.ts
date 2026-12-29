const errorResponse = {
  description: "Request failed",
  content: {
    "application/json": {
      schema: {
        type: "object",
        properties: {
          error: {
            type: "object",
            properties: {
              code: { type: "string" },
              message: { type: "string" },
            },
            required: ["code", "message"],
          },
        },
        required: ["error"],
      },
    },
  },
};

const jsonRequest = (schema: Record<string, unknown>) => ({
  required: true,
  content: {
    "application/json": { schema },
  },
});

const dataResponse = (description: string, schema?: Record<string, unknown>) => ({
  description,
  content: {
    "application/json": {
      schema: schema ?? {
        type: "object",
        properties: { data: { type: "object" } },
      },
    },
  },
});

export const openApiDocument = {
  openapi: "3.0.3",
  info: {
    title: "GOFAST API",
    version: "1.0.0",
    description:
      "OTP delivery uses the configured provider. Development mode can log OTPs; WhatsApp mode uses a Meta-approved authentication template.",
  },
  servers: [{ url: "http://localhost:3000", description: "Local Compose API" }],
  tags: [
    { name: "Health" },
    { name: "Authentication" },
    { name: "Users" },
  ],
  components: {
    securitySchemes: {
      bearerAuth: {
        type: "http",
        scheme: "bearer",
        bearerFormat: "JWT",
      },
    },
    schemas: {
      Phone: {
        type: "string",
        pattern: "^\\+[1-9][0-9]{1,14}$",
        example: "+243991234567",
      },
      OtpCode: {
        type: "string",
        pattern: "^[0-9]{6}$",
        example: "123456",
      },
      RegistrationRequest: {
        type: "object",
        additionalProperties: false,
        required: [
          "fullName",
          "phone",
          "language",
          "accountType",
          "whatsappOptIn",
        ],
        properties: {
          fullName: { type: "string", minLength: 1, maxLength: 150 },
          phone: { $ref: "#/components/schemas/Phone" },
          language: { type: "string", enum: ["fr", "en"] },
          accountType: { type: "string", enum: ["passenger", "driver"] },
          whatsappOptIn: {
            type: "boolean",
            enum: [true],
            description:
              "Confirm that the user agrees to receive GOFAST verification messages on WhatsApp.",
          },
        },
      },
      OtpVerificationRequest: {
        type: "object",
        additionalProperties: false,
        required: ["phone", "code"],
        properties: {
          phone: { $ref: "#/components/schemas/Phone" },
          code: { $ref: "#/components/schemas/OtpCode" },
        },
      },
      LoginRequest: {
        type: "object",
        additionalProperties: false,
        required: ["phone", "whatsappOptIn"],
        properties: {
          phone: { $ref: "#/components/schemas/Phone" },
          whatsappOptIn: {
            type: "boolean",
            enum: [true],
            description:
              "Confirm that the user agrees to receive GOFAST verification messages on WhatsApp.",
          },
        },
      },
      AdminLoginRequest: {
        type: "object",
        additionalProperties: false,
        required: ["email", "password"],
        properties: {
          email: { type: "string", format: "email", maxLength: 254 },
          password: {
            type: "string",
            minLength: 1,
            maxLength: 72,
            description: "Maximum 72 UTF-8 bytes.",
          },
        },
      },
      RefreshRequest: {
        type: "object",
        additionalProperties: false,
        required: ["refreshToken"],
        properties: {
          refreshToken: { type: "string", minLength: 1, maxLength: 128 },
        },
      },
      ProfileUpdateRequest: {
        type: "object",
        additionalProperties: false,
        minProperties: 1,
        properties: {
          fullName: { type: "string", minLength: 1, maxLength: 150 },
          language: { type: "string", enum: ["fr", "en"] },
        },
      },
      OtpRequested: {
        type: "object",
        properties: {
          data: {
            type: "object",
            properties: {
              status: { type: "string", example: "otp_requested" },
              expiresInSeconds: { type: "integer", example: 300 },
              resendAfterSeconds: { type: "integer", example: 45 },
            },
            required: ["status", "expiresInSeconds", "resendAfterSeconds"],
          },
        },
        required: ["data"],
      },
      SessionResponse: {
        type: "object",
        properties: {
          data: {
            type: "object",
            properties: {
              user: { type: "object" },
              tokens: {
                type: "object",
                properties: {
                  accessToken: { type: "string" },
                  refreshToken: { type: "string" },
                  tokenType: { type: "string", example: "Bearer" },
                  expiresIn: { type: "integer" },
                  refreshExpiresIn: { type: "integer" },
                },
                required: [
                  "accessToken",
                  "refreshToken",
                  "tokenType",
                  "expiresIn",
                  "refreshExpiresIn",
                ],
              },
            },
            required: ["user", "tokens"],
          },
        },
        required: ["data"],
      },
    },
  },
  paths: {
    "/health": {
      get: {
        tags: ["Health"],
        summary: "Check API health",
        responses: {
          "200": {
            description: "API is running",
            content: {
              "application/json": {
                schema: {
                  type: "object",
                  properties: {
                    status: { type: "string", example: "ok" },
                    service: { type: "string", example: "gofast-api" },
                  },
                  required: ["status", "service"],
                },
              },
            },
          },
        },
      },
    },
    "/v1/auth/otp/request": {
      post: {
        tags: ["Authentication"],
        summary: "Request a passenger or driver registration OTP",
        description:
          "The client must obtain the user's WhatsApp opt-in before requesting a code. Development mode may print the OTP in API logs; WhatsApp mode sends a Meta-approved authentication template. The OTP is never returned in this response.",
        requestBody: jsonRequest({
          $ref: "#/components/schemas/RegistrationRequest",
        }),
        responses: {
          "202": dataResponse("OTP request accepted", {
            $ref: "#/components/schemas/OtpRequested",
          }),
          "400": errorResponse,
          "409": errorResponse,
          "429": errorResponse,
          "503": errorResponse,
        },
      },
    },
    "/v1/auth/otp/verify": {
      post: {
        tags: ["Authentication"],
        summary: "Verify registration OTP and create the account",
        requestBody: jsonRequest({
          $ref: "#/components/schemas/OtpVerificationRequest",
        }),
        responses: {
          "201": dataResponse("Account created"),
          "400": errorResponse,
          "409": errorResponse,
          "410": errorResponse,
          "429": errorResponse,
        },
      },
    },
    "/v1/auth/login/request": {
      post: {
        tags: ["Authentication"],
        summary: "Request an OTP for an existing account",
        description:
          "Requires the user's WhatsApp opt-in. Returns a generic accepted response. In development, an eligible account's OTP may be printed in API logs; WhatsApp mode sends the account-language authentication template.",
        requestBody: jsonRequest({
          $ref: "#/components/schemas/LoginRequest",
        }),
        responses: {
          "202": dataResponse("OTP request accepted", {
            $ref: "#/components/schemas/OtpRequested",
          }),
          "400": errorResponse,
          "429": errorResponse,
          "503": errorResponse,
        },
      },
    },
    "/v1/auth/login/verify": {
      post: {
        tags: ["Authentication"],
        summary: "Verify login OTP and issue access/refresh tokens",
        requestBody: jsonRequest({
          $ref: "#/components/schemas/OtpVerificationRequest",
        }),
        responses: {
          "200": dataResponse("Authenticated session", {
            $ref: "#/components/schemas/SessionResponse",
          }),
          "400": errorResponse,
          "401": errorResponse,
        },
      },
    },
    "/v1/auth/admin/login": {
      post: {
        tags: ["Authentication"],
        summary: "Authenticate an administrator with email and password",
        requestBody: jsonRequest({
          $ref: "#/components/schemas/AdminLoginRequest",
        }),
        responses: {
          "200": dataResponse("Authenticated administrator session", {
            $ref: "#/components/schemas/SessionResponse",
          }),
          "400": errorResponse,
          "401": errorResponse,
        },
      },
    },
    "/v1/auth/refresh": {
      post: {
        tags: ["Authentication"],
        summary: "Rotate refresh token and issue a new session",
        requestBody: jsonRequest({
          $ref: "#/components/schemas/RefreshRequest",
        }),
        responses: {
          "200": dataResponse("Rotated session", {
            $ref: "#/components/schemas/SessionResponse",
          }),
          "400": errorResponse,
          "401": errorResponse,
        },
      },
    },
    "/v1/users/me": {
      get: {
        tags: ["Users"],
        summary: "Get the authenticated user's profile",
        security: [{ bearerAuth: [] }],
        responses: {
          "200": dataResponse("User profile"),
          "401": errorResponse,
          "404": errorResponse,
        },
      },
      patch: {
        tags: ["Users"],
        summary: "Update the authenticated user's name and/or language",
        description:
          "Phone number and user ID cannot be changed through this endpoint.",
        security: [{ bearerAuth: [] }],
        requestBody: jsonRequest({
          $ref: "#/components/schemas/ProfileUpdateRequest",
        }),
        responses: {
          "200": dataResponse("Updated profile"),
          "400": errorResponse,
          "401": errorResponse,
          "404": errorResponse,
        },
      },
    },
  },
};
