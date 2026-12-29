import type { Pool } from "pg";
import { database } from "../../config/database";

export interface AuthAccount {
  id: string;
  fullName: string;
  phone: string | null;
  email: string | null;
  passwordHash: string | null;
  language: string;
  role: string;
  status: string;
  driverVerificationStatus: string | null;
}

const accountSelect = `
  SELECT users.id,
         users.full_name AS "fullName",
         users.phone,
  users.email,
  users.password_hash AS "passwordHash",
         users.language,
         roles.name AS role,
         users.status,
         driver_profiles.verification_status AS "driverVerificationStatus"
  FROM users
  JOIN roles ON roles.id = users.role_id
  LEFT JOIN driver_profiles ON driver_profiles.user_id = users.id
`;

export class AuthenticationRepository {
  constructor(private readonly pool: Pool = database) {}

  async findByPhone(phone: string): Promise<AuthAccount | undefined> {
    const result = await this.pool.query<AuthAccount>(
      `${accountSelect} WHERE users.phone = $1`,
      [phone],
    );
    return result.rows[0];
  }

  async findByEmail(email: string): Promise<AuthAccount | undefined> {
    const result = await this.pool.query<AuthAccount>(
      `${accountSelect} WHERE users.email = $1`,
      [email],
    );
    return result.rows[0];
  }

  async findById(id: string): Promise<AuthAccount | undefined> {
    const result = await this.pool.query<AuthAccount>(
      `${accountSelect} WHERE users.id = $1`,
      [id],
    );
    return result.rows[0];
  }
}
