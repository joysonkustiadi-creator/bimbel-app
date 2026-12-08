-- M0 migration 1: core tables (centres, people, subjects, classes)
-- Every main table has centre_id so Row Level Security (M1) can keep centres apart.

create type user_role as enum ('owner', 'admin', 'tutor');
create type student_status as enum ('active', 'inactive');
create type class_type as enum ('private', 'group');

-- A bimbel using the app
create table centres (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  city text,
  whatsapp_number text,
  created_at timestamptz not null default now()
);

-- Staff accounts. id is the same id Supabase Auth gives the user.
create table profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  centre_id uuid not null references centres(id),
  full_name text not null,
  role user_role not null,
  phone text,
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

create table subjects (
  id uuid primary key default gen_random_uuid(),
  centre_id uuid not null references centres(id),
  name text not null,
  unique (centre_id, name)
);

create table students (
  id uuid primary key default gen_random_uuid(),
  centre_id uuid not null references centres(id),
  full_name text not null,
  nickname text,
  grade_level text,
  school text,
  status student_status not null default 'active',
  joined_on date not null default current_date,
  created_at timestamptz not null default now()
);

-- Parents / guardians. Reports go only to guardians who gave consent.
create table guardians (
  id uuid primary key default gen_random_uuid(),
  centre_id uuid not null references centres(id),
  student_id uuid not null references students(id) on delete cascade,
  name text not null,
  whatsapp text not null,
  relationship text,
  report_consent boolean not null default false,
  consent_at timestamptz,
  check (report_consent = false or consent_at is not null)
);

create table classes (
  id uuid primary key default gen_random_uuid(),
  centre_id uuid not null references centres(id),
  subject_id uuid not null references subjects(id),
  tutor_id uuid not null references profiles(id),
  name text not null,
  type class_type not null default 'group',
  default_minutes int not null default 90 check (default_minutes > 0),
  created_at timestamptz not null default now()
);

-- Which students are in which class (two-column key: no duplicates)
create table class_enrollments (
  class_id uuid not null references classes(id) on delete cascade,
  student_id uuid not null references students(id),
  start_date date not null default current_date,
  end_date date,
  primary key (class_id, student_id),
  check (end_date is null or end_date >= start_date)
);

-- Indexes for the lookups the app does most
create index on profiles (centre_id);
create index on students (centre_id);
create index on guardians (student_id);
create index on classes (centre_id);
create index on classes (tutor_id);
create index on class_enrollments (student_id);
