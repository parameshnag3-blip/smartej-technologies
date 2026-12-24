-- Disposable PostgREST exposure fixture. Synthetic data only.
-- Run only in the CI PostgreSQL service database.
\set ON_ERROR_STOP on
CREATE ROLE anon NOLOGIN;
CREATE ROLE authenticated NOLOGIN;
CREATE SCHEMA private;
CREATE TABLE public.public_probe (id integer PRIMARY KEY, label text NOT NULL);
INSERT INTO public.public_probe VALUES (1, 'public endpoint available');
CREATE FUNCTION private.private_probe()
RETURNS json
LANGUAGE sql
STABLE
AS $$ SELECT json_build_object('secret', 'must never be exposed') $$;
REVOKE ALL ON SCHEMA private FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION private.private_probe() FROM PUBLIC, anon, authenticated;
GRANT USAGE ON SCHEMA public TO anon;
GRANT SELECT ON public.public_probe TO anon;
NOTIFY pgrst, 'reload schema';
