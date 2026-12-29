export const applicationRoles = [
  "passenger",
  "driver",
  "admin",
  "support",
] as const;

export type ApplicationRole = (typeof applicationRoles)[number];

const applicationRoleSet = new Set<string>(applicationRoles);

export function isApplicationRole(role: string): role is ApplicationRole {
  return applicationRoleSet.has(role);
}

export interface AuthenticatedUser {
  id: string;
  role: ApplicationRole;
}
