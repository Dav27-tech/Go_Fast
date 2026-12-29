import type { Pool } from "pg";
import { database } from "../../config/database";
import { ApiError } from "../../utils/api-error";
import type { OtpRequestInput } from "./auth.schemas";

type NewRegisteredUser = Pick<
  OtpRequestInput,
  "fullName" | "language" | "accountType"
> & { phone: string };

export interface RegisteredUser {
  id: string;
  fullName: string;
  phone: string;
  language: "fr" | "en";
  accountType: "passenger" | "driver";
  status: string;
  driverVerificationStatus: "pending" | null;
}

export class RegistrationRepository {
  constructor(private readonly pool: Pool = database) {}

  async phoneExists(phone: string): Promise<boolean> {
    const result = await this.pool.query<{ exists: boolean }>(
      "SELECT EXISTS (SELECT 1 FROM users WHERE phone = $1) AS exists",
      [phone],
    );
    return result.rows[0].exists;
  }

  async createUser(
    input: NewRegisteredUser,
  ): Promise<RegisteredUser> {
    const client = await this.pool.connect();

    try {
      await client.query("BEGIN");

      const role = await client.query<{ id: string }>(
        "SELECT id FROM roles WHERE name = $1",
        [input.accountType],
      );
      if (!role.rows[0]) {
        throw new ApiError(
          500,
          "ROLE_NOT_CONFIGURED",
          "The requested account type is not configured",
        );
      }

      const user = await client.query<{
        id: string;
        fullName: string;
        phone: string;
        language: "fr" | "en";
        status: string;
      }>(
        `INSERT INTO users (role_id, full_name, phone, language, status)
         VALUES ($1, $2, $3, $4, 'active')
         RETURNING
           id,
           full_name AS "fullName",
           phone,
           language,
           status`,
        [role.rows[0].id, input.fullName, input.phone, input.language],
      );

      if (input.accountType === "driver") {
        await client.query(
          `INSERT INTO driver_profiles (user_id, verification_status)
           VALUES ($1, 'pending')`,
          [user.rows[0].id],
        );
      }

      await client.query("COMMIT");

      return {
        ...user.rows[0],
        accountType: input.accountType,
        driverVerificationStatus:
          input.accountType === "driver" ? "pending" : null,
      };
    } catch (error) {
      try {
        await client.query("ROLLBACK");
      } catch (rollbackError) {
        throw new Error("Failed to roll back account registration", {
          cause: rollbackError,
        });
      }

      if (
        typeof error === "object" &&
        error !== null &&
        "code" in error &&
        error.code === "23505"
      ) {
        throw new ApiError(
          409,
          "PHONE_ALREADY_REGISTERED",
          "An account with this phone number already exists",
        );
      }

      throw error;
    } finally {
      client.release();
    }
  }
}
