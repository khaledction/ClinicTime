-- =====================================================================
-- مخطط قاعدة بيانات Supabase — تطبيق عيادتي لحجز مواعيد الأطباء
-- ---------------------------------------------------------------------
-- طريقة الاستخدام:
--   1) أنشئ مشروعاً جديداً في https://supabase.com
--   2) افتح SQL Editor والصق هذا الملف كاملاً ثم Run
--   3) انسخ Project URL و anon key إلى ملف .env في المشروع
-- =====================================================================

-- ---------------- الجداول ----------------

create table if not exists public.speciality (
  id         bigint generated always as identity primary key,
  name       text not null,
  icon       text,
  is_active  boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists public.doctor (
  id                bigint generated always as identity primary key,
  full_name         text not null,
  image             text,
  description       text,
  gender            text,
  spec              bigint references public.speciality(id) on delete set null,
  speciality        text,
  price             numeric not null default 0,
  experience_number integer not null default 0,
  rating_number     integer not null default 0,
  patient_number    integer not null default 0,
  availability      text,
  status            text not null default 'active',
  created_at        timestamptz not null default now()
);

create table if not exists public.patient (
  id           bigint generated always as identity primary key,
  full_name    text not null,
  email        text,
  phone_number bigint,
  gender       text,
  age          integer,
  detail       text,
  created_at   timestamptz not null default now()
);

create table if not exists public.appointment (
  id                 bigint generated always as identity primary key,
  date               text,
  time               text,
  patient_id         bigint references public.patient(id) on delete set null,
  doctor_id          bigint references public.doctor(id) on delete set null,
  user_id            uuid,  -- يربط بحساب Supabase Auth للمريض
  consultation_type  text,
  consultation_fee   text,
  status             text not null default 'scheduled',
  created_at         timestamptz not null default now()
);

create index if not exists idx_appointment_doctor_date
  on public.appointment (doctor_id, date);

-- ---------------- Row Level Security ----------------
-- ⚠️ سياسات متساهلة لأغراض التجربة فقط.
-- للإنتاج: قيّد القراءة/الكتابة حسب دور المستخدم (مريض/طبيب/إدارة).

alter table public.speciality  enable row level security;
alter table public.doctor       enable row level security;
alter table public.patient      enable row level security;
alter table public.appointment  enable row level security;

do $$
declare t text;
begin
  foreach t in array array['speciality','doctor','patient','appointment']
  loop
    execute format('drop policy if exists "demo_all" on public.%I', t);
    execute format(
      'create policy "demo_all" on public.%I
         for all to anon, authenticated
         using (true) with check (true)', t);
  end loop;
end $$;

-- ---------------- بيانات تجريبية ----------------

insert into public.speciality (name, icon) values
  ('طب الأسنان',        'https://cdn.jsdelivr.net/npm/@tabler/icons/icons/dental.svg'),
  ('الجلدية والتجميل',  'https://cdn.jsdelivr.net/npm/@tabler/icons/icons/sparkles.svg'),
  ('الباطنية',           'https://cdn.jsdelivr.net/npm/@tabler/icons/icons/heartbeat.svg'),
  ('طب الأطفال',         'https://cdn.jsdelivr.net/npm/@tabler/icons/icons/baby-carriage.svg'),
  ('العيون',             'https://cdn.jsdelivr.net/npm/@tabler/icons/icons/eye.svg'),
  ('العظام والمفاصل',    'https://cdn.jsdelivr.net/npm/@tabler/icons/icons/bone.svg');

insert into public.doctor
  (full_name, image, description, gender, spec, speciality, price,
   experience_number, rating_number, patient_number, availability, status)
values
  ('د. أحمد الشريف', 'https://randomuser.me/api/portraits/men/32.jpg',
   'أخصائي طب وتجميل الأسنان بخبرة واسعة في زراعة وتقويم الأسنان.', 'male',
   1, 'طب الأسنان', 150, 12, 320, 4500, 'متاح', 'active'),
  ('د. سارة خليل', 'https://randomuser.me/api/portraits/women/44.jpg',
   'أخصائية الجلدية والتجميل والليزر، خبرة في علاج مشاكل البشرة والشعر.', 'female',
   2, 'الجلدية والتجميل', 200, 9, 215, 3100, 'متاح', 'active'),
  ('د. محمد العتيبي', 'https://randomuser.me/api/portraits/men/45.jpg',
   'استشاري الباطنية، متخصص في أمراض القلب والضغط والسكري.', 'male',
   3, 'الباطنية', 120, 15, 189, 5200, 'متاح', 'active'),
  ('د. ليلى حسن', 'https://randomuser.me/api/portraits/women/68.jpg',
   'أخصائية طب الأطفال وحديثي الولادة، متابعة نمو وتغذية الأطفال.', 'female',
   4, 'طب الأطفال', 100, 11, 402, 6100, 'متاح', 'active'),
  ('د. عمر فاروق', 'https://randomuser.me/api/portraits/men/22.jpg',
   'أخصائي العيون وجراحات المياه البيضاء وتصحيح النظر بالليزك.', 'male',
   5, 'العيون', 180, 13, 156, 2800, 'متاح', 'active'),
  ('د. هدى منصور', 'https://randomuser.me/api/portraits/women/12.jpg',
   'أخصائية العظام والمفاصل، علاج آلام الظهر والركب وإصابات الملاعب.', 'female',
   6, 'العظام والمفاصل', 170, 10, 278, 3900, 'متاح', 'active');
