import type { Pool } from "pg";
import { database } from "../../config/database";
import type { UpdateUserProfileInput } from "./user.schemas";

export interface UserProfile {
  id: string;
  fullName: string;
  phone: string | null;
  email: string | null;
  language: string;
  role: string;
  status: string;
  createdAt: Date;
  updatedAt: Date;
}

const profileSelect = `
  SELECT users.id,
         users.full_name AS "fullName",
         users.phone,
         users.email,
         users.language,
         roles.name AS role,
         users.status,
         users.created_at AS "createdAt",
         users.updated_at AS "updatedAt"
  FROM users
  JOIN roles ON roles.id = users.role_id
`;

export class UserProfileRepository {
  constructor(private readonly pool: Pool = database) {}

  async findById(userId: string): Promise<UserProfile | undefined> {
    const result = await this.pool.query<UserProfile>(
      `${profileSelect} WHERE users.id = $1`,
      [userId],
    );
    return result.rows[0];
  }

  async updateById(
    userId: string,
    input: UpdateUserProfileInput,
  ): Promise<UserProfile | undefined> {
    const result = await this.pool.query<UserProfile>(
      `WITH updated AS (
         UPDATE users
         SET full_name = COALESCE($2, full_name),
             language = COALESCE($3, language),
             updated_at = now()
         WHERE id = $1
         RETURNING
           id,
           role_id,
           full_name,
           phone,
           email,
           language,
           status,
           created_at,
           updated_at
       )
       SELECT updated.id,
              updated.full_name AS "fullName",
              updated.phone,
              updated.email,
              updated.language,
              roles.name AS role,
              updated.status,
              updated.created_at AS "createdAt",
              updated.updated_at AS "updatedAt"
       FROM updated
       JOIN roles ON roles.id = updated.role_id`,
      [userId, input.fullName ?? null, input.language ?? null],
    );
    return result.rows[0];
  }
}
