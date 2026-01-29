-- CTF: Postgres Application User Can Create Functions
-- Init: Create database and application user (intentionally over-privileged)

-- Database used by the "application" (matches leaked pod log context)
CREATE DATABASE aap_test;

-- Connect to aap_test for next steps (run 02-* in context of aap_test)
-- This file is run as postgres superuser; 02-grants.sql runs against aap_test.
