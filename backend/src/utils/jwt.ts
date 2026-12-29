import jwt from "jsonwebtoken";
import { env } from "../config/env";
import { durationToSeconds } from "./token-duration";

export interface JwtIdentity {
  id: string;
  role: string;
}

export class JwtService {
  private readonly accessLifetimeSeconds = durationToSeconds(
    env.JWT_ACCESS_EXPIRES_IN,
  );

  createAccessToken(identity: JwtIdentity): string {
    return jwt.sign(
      { role: identity.role },
      env.JWT_ACCESS_SECRET,
      {
        subject: identity.id,
        expiresIn: this.accessLifetimeSeconds,
      },
    );
  }

  get accessExpiresInSeconds(): number {
    return this.accessLifetimeSeconds;
  }
}
