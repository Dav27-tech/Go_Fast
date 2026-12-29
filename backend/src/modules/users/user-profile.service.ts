import { ApiError } from "../../utils/api-error";
import type { UpdateUserProfileInput } from "./user.schemas";
import {
  UserProfileRepository,
  type UserProfile,
} from "./user-profile.repository";

export class UserProfileService {
  constructor(private readonly repository = new UserProfileRepository()) {}

  async getProfile(userId: string): Promise<UserProfile> {
    const profile = await this.repository.findById(userId);
    if (!profile) {
      throw this.userNotFound();
    }
    return profile;
  }

  async updateProfile(
    userId: string,
    input: UpdateUserProfileInput,
  ): Promise<UserProfile> {
    const profile = await this.repository.updateById(userId, input);
    if (!profile) {
      throw this.userNotFound();
    }
    return profile;
  }

  private userNotFound(): ApiError {
    return new ApiError(404, "USER_NOT_FOUND", "User profile was not found");
  }
}
