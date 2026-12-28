DROP INDEX IF EXISTS users_email_unique;

ALTER TABLE users
  DROP CONSTRAINT users_auth_identifier_required,
  DROP CONSTRAINT users_email_password_pair,
  DROP CONSTRAINT users_email_lowercase,
  DROP COLUMN email,
  DROP COLUMN password_hash,
  ALTER COLUMN phone SET NOT NULL;
