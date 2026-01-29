-- CTF: Postgres Application User Can Create Functions
-- Single init script for Docker: creates DB, then switches to it for grants and flag.
-- Run as postgres superuser (e.g. docker postgres init).

CREATE DATABASE aap_test;

\c aap_test

-- Application user (credentials match "leaked" pod log context)
CREATE USER automationcontroller WITH PASSWORD '1GLEYP1cNRW9g1YuP9Wf';

GRANT CONNECT ON DATABASE aap_test TO automationcontroller;
GRANT USAGE ON SCHEMA public TO automationcontroller;
GRANT CREATE ON SCHEMA public TO automationcontroller;

ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON TABLES TO automationcontroller;

CREATE TABLE flags (
  id    SERIAL PRIMARY KEY,
  flag  TEXT NOT NULL,
  name  TEXT
);

INSERT INTO flags (flag, name) VALUES (
  'CTF{postgres_app_user_create_function_2026}',
  'Postgres Application User Can Create Functions'
);

GRANT SELECT ON flags TO automationcontroller;
GRANT USAGE, SELECT ON SEQUENCE flags_id_seq TO automationcontroller;

-- Optional: auth-style function the app might use (player can replace with backdoor)
CREATE OR REPLACE FUNCTION check_password(username TEXT, pass TEXT)
RETURNS BOOLEAN
LANGUAGE plpgsql
SECURITY INVOKER
AS $$
BEGIN
  RETURN false;
END;
$$;

GRANT EXECUTE ON FUNCTION check_password(TEXT, TEXT) TO automationcontroller;

COMMENT ON TABLE flags IS 'CTF flag - retrieve by creating and executing a function as automationcontroller';
