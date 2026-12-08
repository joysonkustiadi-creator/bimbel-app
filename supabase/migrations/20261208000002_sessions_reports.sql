-- M0 migration 2: sessions, attendance, notes, reports

create type session_status as enum ('scheduled', 'done', 'cancelled');
create type attendance_status as enum ('present', 'absent', 'excused');
create type report_status as enum ('draft', 'approved', 'sent');

create table sessions (
  id uuid primary key default gen_random_uuid(),
  centre_id uuid not null references centres(id),
  class_id uuid not null references classes(id),
  tutor_id uuid not null references profiles(id),
  starts_at timestamptz not null,
  ends_at timestamptz not null,
  room text,
  status session_status not null default 'scheduled',
  created_at timestamptz not null default now(),
  check (ends_at > starts_at)
);

-- One row per student per session (two-column key: no double marking)
create table attendance (
  session_id uuid not null references sessions(id) on delete cascade,
  student_id uuid not null references students(id),
  status attendance_status not null,
  marked_by uuid not null references profiles(id),
  marked_at timestamptz not null default now(),
  primary key (session_id, student_id)
);

-- The tutor's short note about one student in one session
create table session_notes (
  id uuid primary key default gen_random_uuid(),
  centre_id uuid not null references centres(id),
  session_id uuid not null references sessions(id) on delete cascade,
  student_id uuid not null references students(id),
  tutor_id uuid not null references profiles(id),
  topics text,
  note_text text,
  tags text[] not null default '{}',
  created_at timestamptz not null default now(),
  unique (session_id, student_id)
);

-- Weekly parent report: AI draft -> tutor approves -> admin sends
create table reports (
  id uuid primary key default gen_random_uuid(),
  centre_id uuid not null references centres(id),
  student_id uuid not null references students(id),
  period_start date not null,
  period_end date not null,
  draft_text text,
  final_text text,
  status report_status not null default 'draft',
  model text,
  approved_by uuid references profiles(id),
  approved_at timestamptz,
  sent_at timestamptz,
  created_at timestamptz not null default now(),
  check (period_end >= period_start)
);

create index on sessions (tutor_id, starts_at);
create index on sessions (centre_id, starts_at);
create index on attendance (student_id);
create index on session_notes (student_id, created_at);
create index on reports (centre_id, status);
