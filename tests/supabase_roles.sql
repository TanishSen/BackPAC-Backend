-- The migrations take access away from Supabase's two public roles.
-- A plain Postgres has neither, so create them before `alembic upgrade head`.
CREATE ROLE anon NOLOGIN;
CREATE ROLE authenticated NOLOGIN;
