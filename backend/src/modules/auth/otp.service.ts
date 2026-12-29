import { createHmac, randomInt } from "node:crypto";
import { env } from "../../config/env";
import { redis } from "../../config/redis";
import { ApiError } from "../../utils/api-error";
import {
  storedOtpSchema,
  type OtpRequestInput,
} from "./auth.schemas";
import { WhatsAppOtpSender } from "./whatsapp-otp.sender";

const requestLimitScript = `
  if redis.call("EXISTS", KEYS[1]) == 1 then
    return -1
  end

  local current = tonumber(redis.call("GET", KEYS[2]) or "0")
  if current >= tonumber(ARGV[3]) then
    return -2
  end

  local nextCount = redis.call("INCR", KEYS[2])
  if current == 0 then
    redis.call("EXPIRE", KEYS[2], ARGV[2])
  end
  redis.call("SET", KEYS[1], "1", "EX", ARGV[1])
  return nextCount
`;

const verificationScript = `
  local record = redis.call("GET", KEYS[1])
  if not record then
    return -1
  end

  local maxAttempts = tonumber(ARGV[2])
  local attempts = tonumber(redis.call("GET", KEYS[2]) or "0")
  if attempts >= maxAttempts then
    redis.call("DEL", KEYS[1])
    return -2
  end

  local payload = cjson.decode(record)
  if payload.purpose ~= ARGV[4] then
    return -1
  end

  attempts = redis.call("INCR", KEYS[2])
  if attempts == 1 then
    redis.call("EXPIRE", KEYS[2], ARGV[3])
  end

  if payload.codeHash ~= ARGV[1] then
    if attempts >= maxAttempts then
      redis.call("DEL", KEYS[1])
      return -2
    end
    return -3
  end

  redis.call("DEL", KEYS[1], KEYS[2])
  return record
`;

const storeChallengeScript = `
  redis.call("SET", KEYS[1], ARGV[1], "EX", ARGV[2])
  redis.call("DEL", KEYS[2])
  return 1
`;

type OtpPurpose = "registration" | "login";
type StoredOtp = ReturnType<typeof storedOtpSchema.parse>;
type OtpRecord =
  | Omit<Extract<StoredOtp, { purpose: "registration" }>, "codeHash">
  | Omit<Extract<StoredOtp, { purpose: "login" }>, "codeHash">;

interface OtpServiceOptions {
  hashSecret?: string;
  otpTtlSeconds?: number;
  resendCooldownSeconds?: number;
  requestLimit?: number;
  requestWindowSeconds?: number;
  maxAttempts?: number;
  keyPrefix?: string;
  logOtp?: (phone: string, code: string, purpose: OtpPurpose) => void;
  sendOtp?: (
    phone: string,
    code: string,
    language: "fr" | "en",
    purpose: OtpPurpose,
  ) => Promise<void>;
}

export interface OtpIssueResult {
  expiresInSeconds: number;
  resendAfterSeconds: number;
}

type OtpRedisClient = Pick<typeof redis, "eval" | "del">;

export class OtpService {
  private readonly hashSecret: string;
  private readonly otpTtlSeconds: number;
  private readonly resendCooldownSeconds: number;
  private readonly requestLimit: number;
  private readonly requestWindowSeconds: number;
  private readonly maxAttempts: number;
  private readonly keyPrefix: string;
  private readonly logOtp?: OtpServiceOptions["logOtp"];
  private readonly sendOtp: NonNullable<OtpServiceOptions["sendOtp"]>;

  constructor(
    private readonly client: OtpRedisClient = redis,
    options: OtpServiceOptions = {},
  ) {
    this.hashSecret = options.hashSecret ?? env.OTP_HASH_SECRET;
    this.otpTtlSeconds = options.otpTtlSeconds ?? 300;
    this.resendCooldownSeconds = options.resendCooldownSeconds ?? 45;
    this.requestLimit = options.requestLimit ?? 3;
    this.requestWindowSeconds = options.requestWindowSeconds ?? 900;
    this.maxAttempts = options.maxAttempts ?? 5;
    this.keyPrefix = options.keyPrefix ?? "gofast:authentication:v1";
    const whatsappSender =
      env.OTP_DELIVERY_PROVIDER === "whatsapp"
        ? new WhatsAppOtpSender()
        : undefined;
    this.logOtp =
      options.logOtp ??
      (env.NODE_ENV === "development" && !whatsappSender
        ? (phone, code, purpose) =>
            console.info("Development OTP:", { purpose, phone, code })
        : undefined);
    this.sendOtp =
      options.sendOtp ??
      (whatsappSender
        ? (phone, code, language) =>
            whatsappSender.send(phone, code, language)
        : async (phone, code, _language, purpose) => {
            this.logOtp?.(phone, code, purpose);
          });
  }

  async issue(
    phone: string,
    registration: OtpRequestInput,
  ): Promise<OtpIssueResult> {
    return this.issueChallenge(
      phone,
      "registration",
      {
        purpose: "registration",
        fullName: registration.fullName,
        language: registration.language,
        accountType: registration.accountType,
      },
      true,
      registration.language,
    );
  }

  async issueLogin(
    phone: string,
    eligibleToAuthenticate: boolean,
    language: "fr" | "en" = "fr",
  ): Promise<OtpIssueResult> {
    return this.issueChallenge(
      phone,
      "login",
      { purpose: "login" },
      eligibleToAuthenticate,
      language,
    );
  }

  async verify(
    phone: string,
    code: string,
  ): Promise<
    Omit<
      Extract<StoredOtp, { purpose: "registration" }>,
      "purpose" | "codeHash"
    >
  > {
    const record = await this.verifyChallenge(phone, code, "registration");
    if (record.purpose !== "registration") {
      throw new Error("Stored registration verification data has the wrong purpose");
    }

    return {
      fullName: record.fullName,
      language: record.language,
      accountType: record.accountType,
    };
  }

  async verifyLogin(phone: string, code: string): Promise<void> {
    await this.verifyChallenge(phone, code, "login");
  }

  async clear(phone: string, purpose: OtpPurpose): Promise<void> {
    const keys = this.keys(phone, purpose);
    await this.withRedis(() =>
      this.client.del([
        keys.otp,
        keys.attempts,
        keys.cooldown,
        keys.requestWindow,
      ]),
    );
  }

  private async issueChallenge(
    phone: string,
    purpose: OtpPurpose,
    record: OtpRecord,
    shouldIssue: boolean,
    language: "fr" | "en",
  ): Promise<OtpIssueResult> {
    const keys = this.keys(phone, purpose);
    await this.reserveRequest(keys);

    if (shouldIssue) {
      const code = String(randomInt(100_000, 1_000_000));
      const otpRecord: StoredOtp = {
        ...record,
        codeHash: this.hashCode(phone, code),
      };

      await this.withRedis(() =>
        this.client.eval(storeChallengeScript, {
          keys: [keys.otp, keys.attempts],
          arguments: [JSON.stringify(otpRecord), String(this.otpTtlSeconds)],
        }),
      );
      try {
        await this.sendOtp(phone, code, language, purpose);
      } catch (error) {
        try {
          await this.withRedis(() =>
            this.client.del([keys.otp, keys.attempts]),
          );
        } catch (cleanupError) {
          throw new ApiError(
            503,
            "OTP_DELIVERY_FAILED",
            "The verification code could not be delivered",
            undefined,
            { cause: new AggregateError([error, cleanupError]) },
          );
        }

        throw new ApiError(
          503,
          "OTP_DELIVERY_FAILED",
          "The verification code could not be delivered",
          undefined,
          { cause: error },
        );
      }
    }

    return {
      expiresInSeconds: this.otpTtlSeconds,
      resendAfterSeconds: this.resendCooldownSeconds,
    };
  }

  private async reserveRequest(
    keys: ReturnType<OtpService["keys"]>,
  ): Promise<void> {
    const requestCount = await this.withRedis(() =>
      this.client.eval(requestLimitScript, {
        keys: [keys.cooldown, keys.requestWindow],
        arguments: [
          String(this.resendCooldownSeconds),
          String(this.requestWindowSeconds),
          String(this.requestLimit),
        ],
      }),
    );

    if (Number(requestCount) === -1) {
      throw new ApiError(
        429,
        "OTP_RESEND_TOO_SOON",
        `Please wait ${this.resendCooldownSeconds} seconds before requesting another code`,
      );
    }
    if (Number(requestCount) === -2) {
      throw new ApiError(
        429,
        "OTP_REQUEST_LIMIT_EXCEEDED",
        "Too many verification codes requested; try again later",
      );
    }
  }

  private async verifyChallenge(
    phone: string,
    code: string,
    purpose: OtpPurpose,
  ): Promise<StoredOtp> {
    const keys = this.keys(phone, purpose);
    const result = await this.withRedis(() =>
      this.client.eval(verificationScript, {
        keys: [keys.otp, keys.attempts],
        arguments: [
          this.hashCode(phone, code),
          String(this.maxAttempts),
          String(this.otpTtlSeconds),
          purpose,
        ],
      }),
    );
    const resultCode = Number(result);

    if (resultCode === -1) {
      throw new ApiError(410, "OTP_EXPIRED", "The verification code has expired");
    }
    if (resultCode === -2) {
      throw new ApiError(
        429,
        "OTP_ATTEMPTS_EXCEEDED",
        "Too many incorrect verification attempts",
      );
    }
    if (resultCode === -3) {
      throw new ApiError(400, "OTP_INVALID", "The verification code is incorrect");
    }

    let payload: unknown;
    try {
      payload = JSON.parse(String(result));
    } catch (error) {
      throw new Error("Stored verification data is invalid", { cause: error });
    }
    const parsedRecord = storedOtpSchema.safeParse(payload);
    if (!parsedRecord.success) {
      throw new Error("Stored verification data is invalid");
    }
    return parsedRecord.data;
  }

  private keys(
    phone: string,
    purpose: OtpPurpose,
  ): {
    otp: string;
    attempts: string;
    cooldown: string;
    requestWindow: string;
  } {
    const phoneDigest = createHmac("sha256", this.hashSecret)
      .update(`phone:${phone}`)
      .digest("hex");
    const prefix = `${this.keyPrefix}:${purpose}:${phoneDigest}`;

    return {
      otp: `${prefix}:otp`,
      attempts: `${prefix}:attempts`,
      cooldown: `${prefix}:cooldown`,
      requestWindow: `${prefix}:requests`,
    };
  }

  private hashCode(phone: string, code: string): string {
    return createHmac("sha256", this.hashSecret)
      .update(`otp:${phone}:${code}`)
      .digest("hex");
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
        "OTP_SERVICE_UNAVAILABLE",
        "Verification is temporarily unavailable",
        undefined,
        { cause: error },
      );
    }
  }
}
