-- M0 migration 3: switch on Row Level Security for every table NOW.
--
-- Why now: Supabase exposes tables in the public schema through its API.
-- With RLS off, anyone holding your app's public key could read them.
-- With RLS on and no policies yet, the app can read nothing, which is safe.
-- The SQL editor and the dashboard still see everything (they bypass RLS).
-- The access policies themselves are written in M1.

alter table centres           enable row level security;
alter table profiles          enable row level security;
alter table subjects          enable row level security;
alter table students          enable row level security;
alter table guardians         enable row level security;
alter table classes           enable row level security;
alter table class_enrollments enable row level security;
alter table sessions          enable row level security;
alter table attendance        enable row level security;
alter table session_notes     enable row level security;
alter table reports           enable row level security;
