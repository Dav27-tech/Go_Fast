import bcrypt from "bcryptjs";
import { ApiError } from "../../utils/api-error";
import { JwtService } from "../../utils/jwt";
import type { AdminLoginInput } from "./auth.schemas";
import type { OtpIssueResult } from "./otp.service";
import { OtpService } from "./otp.service";
import {
  AuthenticationRepository,
  type AuthAccount,
} from "./authentication.repository";
import { RefreshTokenService } from "./refresh-token.service";
import { isApplicationRole } from "../../types/authenticated-user";

export interface AuthenticatedProfile {
  id: string;
  fullName: string;
  phone: string | null;
  email: string | null;
  language: string;
  role: string;
}

export interface SessionTokens {
  accessToken: string;
  refreshToken: string;
  tokenType: "Bearer";
  expiresIn: number;
  refreshExpiresIn: number;
}

export class AuthenticationService {
  constructor(
    private readonly repository = new AuthenticationRepository(),
    private readonly otpService = new OtpService(),
    private readonly jwtService = new JwtService(),
    private readonly refreshTokens = new RefreshTokenService(),
  ) {}

  async requestLoginOtp(phone: string): Promise<OtpIssueResult> {
    const account = await this.repository.findByPhone(phone);
    return this.otpService.issueLogin(
      phone,
      this.isEligibleForPhoneLogin(account),
      account?.language === "en" ? "en" : "fr",
    );
  }

  async loginAdmin(
    input: AdminLoginInput,
  ): Promise<{ user: AuthenticatedProfile; tokens: SessionTokens }> {
    const account = await this.repository.findByEmail(input.email);
    const passwordMatches =
      account?.passwordHash !== null &&
      account?.passwordHash !== undefined &&
      (await bcrypt.compare(input.password, account.passwordHash));

    if (
      !passwordMatches ||
      !account ||
      account.role !== "admin" ||
      account.status !== "active"
    ) {
      throw this.authenticationFailed();
    }

    const accessToken = this.jwtService.createAccessToken({
      id: account.id,
      role: account.role,
    });
    const refreshToken = await this.refreshTokens.issue(account.id);
    return this.createSession(account, accessToken, refreshToken);
  }

  async verifyLoginOtp(
    phone: string,
    code: string,
  ): Promise<{ user: AuthenticatedProfile; tokens: SessionTokens }> {
    try {
      await this.otpService.verifyLogin(phone, code);
    } catch (error) {
      if (
        error instanceof ApiError &&
        ["OTP_INVALID", "OTP_EXPIRED", "OTP_ATTEMPTS_EXCEEDED"].includes(
          error.code,
        )
      ) {
        throw this.authenticationFailed();
      }
      throw error;
    }

    const account = await this.repository.findByPhone(phone);
    if (!this.isEligibleForPhoneLogin(account)) {
      throw this.authenticationFailed();
    }

    const accessToken = this.jwtService.createAccessToken({
      id: account.id,
      role: account.role,
    });
    const refreshToken = await this.refreshTokens.issue(account.id);
    return this.createSession(account, accessToken, refreshToken);
  }

  async refreshSession(
    token: string,
  ): Promise<{ user: AuthenticatedProfile; tokens: SessionTokens }> {
    const userId = await this.refreshTokens.getUserId(token);
    const account = await this.repository.findById(userId);
    if (!this.isEligibleForSession(account)) {
      await this.refreshTokens.revoke(token);
      throw this.authenticationFailed();
    }

    const accessToken = this.jwtService.createAccessToken({
      id: account.id,
      role: account.role,
    });
    const refreshToken = await this.refreshTokens.rotate(token, account.id);
    return {
      user: this.toProfile(account),
      tokens: {
        accessToken,
        refreshToken,
        tokenType: "Bearer",
        expiresIn: this.jwtService.accessExpiresInSeconds,
        refreshExpiresIn: this.refreshTokens.expiresInSeconds,
      },
    };
  }

  private createSession(
    account: AuthAccount,
    accessToken: string,
    refreshToken: string,
  ): { user: AuthenticatedProfile; tokens: SessionTokens } {
    return {
      user: this.toProfile(account),
      tokens: {
        accessToken,
        refreshToken,
        tokenType: "Bearer",
        expiresIn: this.jwtService.accessExpiresInSeconds,
        refreshExpiresIn: this.refreshTokens.expiresInSeconds,
      },
    };
  }

  private toProfile(account: AuthAccount): AuthenticatedProfile {
    return {
      id: account.id,
      fullName: account.fullName,
      phone: account.phone,
      email: account.email,
      language: account.language,
      role: account.role,
    };
  }

  private isEligibleForPhoneLogin(
    account: AuthAccount | undefined,
  ): account is AuthAccount {
    return Boolean(
      account &&
        (account.role === "passenger" || account.role === "driver") &&
        account.status === "active" &&
        (account.role !== "driver" ||
          account.driverVerificationStatus === "approved"),
    );
  }

  private isEligibleForSession(
    account: AuthAccount | undefined,
  ): account is AuthAccount {
    return Boolean(
      account &&
        isApplicationRole(account.role) &&
        account.status === "active" &&
        (account.role !== "driver" ||
          account.driverVerificationStatus === "approved"),
    );
  }

  private authenticationFailed(): ApiError {
    return new ApiError(
      401,
      "AUTHENTICATION_FAILED",
      "Unable to authenticate with the provided credentials",
    );
  }
}
