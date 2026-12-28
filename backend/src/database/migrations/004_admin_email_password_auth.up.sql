ALTER TABLE users
  ALTER COLUMN phone DROP NOT NULL,
  ADD COLUMN email VARCHAR(254),
  ADD COLUMN password_hash TEXT,
  ADD CONSTRAINT users_email_lowercase CHECK (email IS NULL OR email = lower(email)),
  ADD CONSTRAINT users_email_password_pair CHECK (
    (email IS NULL AND password_hash IS NULL)
    OR (email IS NOT NULL AND password_hash IS NOT NULL AND phone IS NULL)
  ),
  ADD CONSTRAINT users_auth_identifier_required CHECK (
    phone IS NOT NULL OR email IS NOT NULL
  );

CREATE UNIQUE INDEX users_email_unique ON users (email) WHERE email IS NOT NULL;
