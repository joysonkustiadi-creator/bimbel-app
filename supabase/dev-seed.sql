-- Fake data for development. All names and numbers are invented.
--
-- BEFORE running this: in the Supabase dashboard go to
-- Authentication > Users > Add user, and create two users:
--   admin@contoh.test   (any password)
--   tutor@contoh.test   (any password)
-- This file looks them up by email, so you never copy ids by hand.
-- Run it in the SQL editor. It is safe to run only once on an empty database.

-- Centre
insert into centres (id, name, city, whatsapp_number) values
  ('00000000-0000-0000-0000-000000000001', 'Bimbel Contoh', 'Semarang', '6280000000000');

-- Staff (linked to the two Auth users)
insert into profiles (id, centre_id, full_name, role)
select id, '00000000-0000-0000-0000-000000000001', 'Admin Contoh', 'admin'
from auth.users where email = 'admin@contoh.test';

insert into profiles (id, centre_id, full_name, role)
select id, '00000000-0000-0000-0000-000000000001', 'Tutor Contoh', 'tutor'
from auth.users where email = 'tutor@contoh.test';

-- Subjects
insert into subjects (id, centre_id, name) values
  ('00000000-0000-0000-0000-0000000000a1', '00000000-0000-0000-0000-000000000001', 'Matematika'),
  ('00000000-0000-0000-0000-0000000000a2', '00000000-0000-0000-0000-000000000001', 'Fisika');

-- Students
insert into students (id, centre_id, full_name, nickname, grade_level, school) values
  ('00000000-0000-0000-0000-0000000000b1', '00000000-0000-0000-0000-000000000001', 'Andi Pratama',    'Andi',  'XI', 'SMA Contoh 1'),
  ('00000000-0000-0000-0000-0000000000b2', '00000000-0000-0000-0000-000000000001', 'Bella Sari',      'Bella', 'XI', 'SMA Contoh 2'),
  ('00000000-0000-0000-0000-0000000000b3', '00000000-0000-0000-0000-000000000001', 'Citra Wulandari', 'Citra', 'XI', 'SMA Contoh 1'),
  ('00000000-0000-0000-0000-0000000000b4', '00000000-0000-0000-0000-000000000001', 'Dimas Saputra',   'Dimas', 'XII', 'SMA Contoh 3');

-- Guardians (Dimas's parent has not given consent yet, to test that rule later)
insert into guardians (centre_id, student_id, name, whatsapp, relationship, report_consent, consent_at) values
  ('00000000-0000-0000-0000-000000000001', '00000000-0000-0000-0000-0000000000b1', 'Ibu Pratama',    '6280000000001', 'Ibu',  true,  now()),
  ('00000000-0000-0000-0000-000000000001', '00000000-0000-0000-0000-0000000000b2', 'Bapak Sari',     '6280000000002', 'Ayah', true,  now()),
  ('00000000-0000-0000-0000-000000000001', '00000000-0000-0000-0000-0000000000b3', 'Ibu Wulandari',  '6280000000003', 'Ibu',  true,  now()),
  ('00000000-0000-0000-0000-000000000001', '00000000-0000-0000-0000-0000000000b4', 'Bapak Saputra',  '6280000000004', 'Ayah', false, null);

-- Classes, both taught by the tutor
insert into classes (id, centre_id, subject_id, tutor_id, name, type, default_minutes)
select '00000000-0000-0000-0000-0000000000c1', '00000000-0000-0000-0000-000000000001',
       '00000000-0000-0000-0000-0000000000a1', id, 'Matematika XI - Kelompok A', 'group', 90
from auth.users where email = 'tutor@contoh.test';

insert into classes (id, centre_id, subject_id, tutor_id, name, type, default_minutes)
select '00000000-0000-0000-0000-0000000000c2', '00000000-0000-0000-0000-000000000001',
       '00000000-0000-0000-0000-0000000000a2', id, 'Fisika XII - Privat Dimas', 'private', 60
from auth.users where email = 'tutor@contoh.test';

insert into class_enrollments (class_id, student_id) values
  ('00000000-0000-0000-0000-0000000000c1', '00000000-0000-0000-0000-0000000000b1'),
  ('00000000-0000-0000-0000-0000000000c1', '00000000-0000-0000-0000-0000000000b2'),
  ('00000000-0000-0000-0000-0000000000c1', '00000000-0000-0000-0000-0000000000b3'),
  ('00000000-0000-0000-0000-0000000000c2', '00000000-0000-0000-0000-0000000000b4');

-- Sessions: one finished yesterday, two scheduled today (times in WIB)
insert into sessions (id, centre_id, class_id, tutor_id, starts_at, ends_at, room, status)
select s.id::uuid, '00000000-0000-0000-0000-000000000001', s.class_id::uuid, u.id,
       (s.day + s.start_time) at time zone 'Asia/Jakarta',
       (s.day + s.end_time)   at time zone 'Asia/Jakarta',
       s.room, s.status::session_status
from auth.users u,
     (values
       ('00000000-0000-0000-0000-0000000000d1', '00000000-0000-0000-0000-0000000000c1', (now() at time zone 'Asia/Jakarta')::date - 1, time '15:00', time '16:30', 'Ruang 1', 'done'),
       ('00000000-0000-0000-0000-0000000000d2', '00000000-0000-0000-0000-0000000000c1', (now() at time zone 'Asia/Jakarta')::date,     time '15:00', time '16:30', 'Ruang 1', 'scheduled'),
       ('00000000-0000-0000-0000-0000000000d3', '00000000-0000-0000-0000-0000000000c2', (now() at time zone 'Asia/Jakarta')::date,     time '17:00', time '18:00', 'Ruang 2', 'scheduled')
     ) as s(id, class_id, day, start_time, end_time, room, status)
where u.email = 'tutor@contoh.test';

-- Attendance and notes for yesterday's session
insert into attendance (session_id, student_id, status, marked_by)
select '00000000-0000-0000-0000-0000000000d1', a.student_id::uuid, a.status::attendance_status, u.id
from auth.users u,
     (values
       ('00000000-0000-0000-0000-0000000000b1', 'present'),
       ('00000000-0000-0000-0000-0000000000b2', 'present'),
       ('00000000-0000-0000-0000-0000000000b3', 'absent')
     ) as a(student_id, status)
where u.email = 'tutor@contoh.test';

insert into session_notes (centre_id, session_id, student_id, tutor_id, topics, note_text, tags)
select '00000000-0000-0000-0000-000000000001', '00000000-0000-0000-0000-0000000000d1',
       n.student_id::uuid, u.id, n.topics, n.note_text, n.tags
from auth.users u,
     (values
       ('00000000-0000-0000-0000-0000000000b1', 'Turunan fungsi aljabar',
        'Sudah paham aturan rantai, masih sering salah tanda saat soal cerita.',
        array['understood', 'needs practice']),
       ('00000000-0000-0000-0000-0000000000b2', 'Turunan fungsi aljabar',
        'Aktif bertanya. PR minggu lalu belum dikerjakan.',
        array['homework missing'])
     ) as n(student_id, topics, note_text, tags)
where u.email = 'tutor@contoh.test';
