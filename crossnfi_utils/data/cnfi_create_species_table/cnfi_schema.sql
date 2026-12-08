-- create a schema in potsgres to load non-nfi-specific-data, like species lists. 
-- psql -X --set ON_ERROR_STOP=on --single-transaction dbname < path_to_file

DROP SCHEMA IF EXISTS cnfi CASCADE;
CREATE SCHEMA cnfi; 
GRANT USAGE, CREATE 
    ON SCHEMA cnfi 
    TO ddl_admin;

GRANT USAGE ON SCHEMA cnfi TO  users;
ALTER SCHEMA cnfi OWNER TO ddl_admin;

ALTER DEFAULT PRIVILEGES IN SCHEMA cnfi
  GRANT SELECT ON TABLES TO users;
ALTER DEFAULT PRIVILEGES IN SCHEMA cnfi
  GRANT INSERT,UPDATE,DELETE ON TABLES TO devs;
