-- CTF: Grant excessive privileges to "application" user and create flag table
-- Run this against database aap_test (e.g. psql -d aap_test -f 02-grants-and-flag.sql)

-- Application user (credentials match "leaked" pod log context)
-- Password: 1GLEYP1cNRW9g1YuP9Wf (as seen in exposed logs)
CREATE USER automationcontroller WITH PASSWORD '1GLEYP1cNRW9g1YuP9Wf';

-- Normal app needs: connect + read/write own tables
GRANT CONNECT ON DATABASE aap_test TO automationcontroller;
GRANT USAGE ON SCHEMA public TO automationcontroller;
GRANT CREATE ON SCHEMA public TO automationcontroller;

-- Allow default use of public schema for tables/sequences (app might create tables)
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON TABLES TO automationcontroller;

-- Flag table: owned by postgres; app user can read it (so their created function can return it)
CREATE TABLE flags (
  id    SERIAL PRIMARY KEY,
  flag  TEXT NOT NULL,
  name  TEXT
);

INSERT INTO flags (flag, name) VALUES (
  'CTF{postgres_app_user_create_function_2026}',
  'Postgres Application User Can Create Functions'
);

-- App user can read flags (needed so a function they write can SELECT and return the flag)
GRANT SELECT ON flags TO automationcontroller;
GRANT USAGE, SELECT ON SEQUENCE flags_id_seq TO automationcontroller;

-- Optional: simulate an "auth" function the app might use (player can replace with backdoor)
CREATE OR REPLACE FUNCTION check_password(username TEXT, pass TEXT)
RETURNS BOOLEAN
LANGUAGE plpgsql
SECURITY INVOKER
AS $$
BEGIN
  -- In a real app this would verify against a users table
  RETURN false;
END;
$$;

-- Grant execute to app user so they can replace/call it
GRANT EXECUTE ON FUNCTION check_password(TEXT, TEXT) TO automationcontroller;

-- Revoke ability for app user to alter postgres-owned objects (they can still CREATE new functions)
-- No superuser, no CREATEROLE; they just have CREATE on schema public (the misconfiguration)
COMMENT ON TABLE flags IS 'CTF flag - retrieve by creating and executing a function as automationcontroller';
