import { ApiError } from "../../utils/api-error";
import type { OtpRequestInput, OtpVerificationInput } from "./auth.schemas";
import { OtpService } from "./otp.service";
import {
  RegistrationRepository,
  type RegisteredUser,
} from "./registration.repository";

export class RegistrationService {
  constructor(
    private readonly repository = new RegistrationRepository(),
    private readonly otpService = new OtpService(),
  ) {}

  async requestOtp(input: OtpRequestInput) {
    if (await this.repository.phoneExists(input.phone)) {
      throw new ApiError(
        409,
        "PHONE_ALREADY_REGISTERED",
        "An account with this phone number already exists",
      );
    }

    return this.otpService.issue(input.phone, input);
  }

  async verifyOtp(input: OtpVerificationInput): Promise<RegisteredUser> {
    const registration = await this.otpService.verify(input.phone, input.code);

    return this.repository.createUser({
      ...registration,
      phone: input.phone,
    });
  }
}
