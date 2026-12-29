import { createHmac, randomBytes } from "node:crypto";
import { redis } from "../../config/redis";
import { env } from "../../config/env";
import { ApiError } from "../../utils/api-error";
import { durationToSeconds } from "../../utils/token-duration";

const refreshRotationScript = `
  if redis.call("GET", KEYS[1]) ~= ARGV[1] then
    return 0
  end

  if redis.call("EXISTS", KEYS[2]) == 1 then
    return -1
  end

  redis.call("SET", KEYS[2], ARGV[1], "EX", ARGV[2])
  redis.call("DEL", KEYS[1])
  return 1
`;

interface RefreshTokenServiceOptions {
  secret?: string;
  expiresInSeconds?: number;
  keyPrefix?: string;
}

type RefreshRedisClient = Pick<typeof redis, "eval" | "get" | "set" | "del">;

export class RefreshTokenService {
  private readonly secret: string;
  private readonly ttlSeconds: number;
  private readonly keyPrefix: string;

  constructor(
    private readonly client: RefreshRedisClient = redis,
    options: RefreshTokenServiceOptions = {},
  ) {
    this.secret = options.secret ?? env.JWT_REFRESH_SECRET;
    this.ttlSeconds =
      options.expiresInSeconds ??
      durationToSeconds(env.JWT_REFRESH_EXPIRES_IN);
    this.keyPrefix = options.keyPrefix ?? "gofast:auth:refresh:v1";
  }

  async issue(userId: string): Promise<string> {
    for (let attempt = 0; attempt < 3; attempt += 1) {
      const token = randomBytes(32).toString("base64url");
      const result = await this.withRedis(() =>
        this.client.set(this.key(token), userId, {
          EX: this.ttlSeconds,
          NX: true,
        }),
      );
      if (result === "OK") {
        return token;
      }
    }

    throw new Error("Unable to allocate a unique refresh token");
  }

  async getUserId(token: string): Promise<string> {
    const key = this.key(token);
    const userId = await this.withRedis(() => this.client.get(key));
    if (!userId) {
      throw this.invalidTokenError();
    }
    return userId;
  }

  async rotate(token: string, userId: string): Promise<string> {
    const oldKey = this.key(token);
    for (let attempt = 0; attempt < 3; attempt += 1) {
      const nextToken = randomBytes(32).toString("base64url");
      const result = await this.withRedis(() =>
        this.client.eval(refreshRotationScript, {
          keys: [oldKey, this.key(nextToken)],
          arguments: [userId, String(this.ttlSeconds)],
        }),
      );

      if (Number(result) === 1) {
        return nextToken;
      }
      if (Number(result) === 0) {
        throw this.invalidTokenError();
      }
    }

    throw new Error("Unable to rotate refresh token");
  }

  async revoke(token: string): Promise<void> {
    await this.withRedis(() => this.client.del(this.key(token)));
  }

  get expiresInSeconds(): number {
    return this.ttlSeconds;
  }

  private key(token: string): string {
    if (!/^[A-Za-z0-9_-]{43}$/.test(token)) {
      throw this.invalidTokenError();
    }

    const digest = createHmac("sha256", this.secret)
      .update(token)
      .digest("hex");
    return `${this.keyPrefix}:${digest}`;
  }

  private invalidTokenError(): ApiError {
    return new ApiError(
      401,
      "INVALID_REFRESH_TOKEN",
      "Refresh token is invalid or expired",
    );
  }

  private async withRedis<T>(operation: () => Promise<T>): Promise<T> {
    try {
      return await operation();
    } catch (error) {
      if (error instanceof ApiError) {
        throw error;
      }

      throw new ApiError(
        503,
        "AUTH_TOKEN_STORE_UNAVAILABLE",
        "Authentication is temporarily unavailable",
        undefined,
        { cause: error },
      );
    }
  }
}
