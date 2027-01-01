-- Run this SQL in Supabase Dashboard > SQL Editor.
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null default '',
  phone text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.profiles enable row level security;

drop policy if exists "Members can read own profile" on public.profiles;
create policy "Members can read own profile"
on public.profiles for select to authenticated
using (auth.uid() = id);

drop policy if exists "Members can insert own profile" on public.profiles;
create policy "Members can insert own profile"
on public.profiles for insert to authenticated
with check (auth.uid() = id);

drop policy if exists "Members can update own profile" on public.profiles;
create policy "Members can update own profile"
on public.profiles for update to authenticated
using (auth.uid() = id)
with check (auth.uid() = id);

-- Create a profile automatically when a user signs up.
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (id, full_name)
  values (new.id, coalesce(new.raw_user_meta_data ->> 'full_name', ''));
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
after insert on auth.users
for each row execute procedure public.handle_new_user();

-- WebCraft CMS schema upgrade
-- Run in Supabase SQL Editor. Safe to re-run.
create extension if not exists pgcrypto;

alter table public.profiles add column if not exists role text not null default 'member';
alter table public.profiles drop constraint if exists profiles_role_check;
alter table public.profiles add constraint profiles_role_check check (role in ('member','admin'));

create table if not exists public.cms_site_settings (
  user_id uuid primary key references auth.users(id) on delete cascade,
  site_name text not null default 'เว็บไซต์ของฉัน',
  logo_url text,
  primary_color text not null default '#635bff',
  description text not null default '',
  custom_domain text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.cms_pages (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  title text not null default 'หน้าใหม่',
  slug text not null,
  template_key text not null default 'studio',
  status text not null default 'draft' check (status in ('draft','published')),
  content jsonb not null default '{"blocks":[]}'::jsonb,
  seo_title text,
  seo_description text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique(user_id, slug)
);
create index if not exists cms_pages_user_updated_idx on public.cms_pages(user_id, updated_at desc);
create index if not exists cms_pages_published_slug_idx on public.cms_pages(slug) where status = 'published';

create table if not exists public.cms_media (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  file_name text not null,
  mime_type text,
  file_size bigint,
  drive_file_id text,
  public_url text not null,
  created_at timestamptz not null default now()
);
create index if not exists cms_media_user_created_idx on public.cms_media(user_id, created_at desc);

create table if not exists public.cms_templates (
  id text primary key,
  name text not null,
  category text not null,
  description text not null default '',
  preview_image text,
  schema jsonb not null default '{}'::jsonb,
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

alter table public.cms_site_settings enable row level security;
alter table public.cms_pages enable row level security;
alter table public.cms_media enable row level security;
alter table public.cms_templates enable row level security;

drop policy if exists "CMS settings owner all" on public.cms_site_settings;
create policy "CMS settings owner all" on public.cms_site_settings for all to authenticated
using (auth.uid() = user_id) with check (auth.uid() = user_id);

drop policy if exists "CMS pages owner all" on public.cms_pages;
create policy "CMS pages owner all" on public.cms_pages for all to authenticated
using (auth.uid() = user_id) with check (auth.uid() = user_id);

drop policy if exists "CMS media owner all" on public.cms_media;
create policy "CMS media owner all" on public.cms_media for all to authenticated
using (auth.uid() = user_id) with check (auth.uid() = user_id);

drop policy if exists "CMS templates read active" on public.cms_templates;
create policy "CMS templates read active" on public.cms_templates for select to anon, authenticated
using (is_active = true);

insert into public.cms_templates(id,name,category,description,schema) values
('studio','Creative Studio','Portfolio','เว็บเอเจนซีและครีเอทีฟ','{"hero":"สร้างสรรค์สิ่งที่แตกต่าง"}'),
('business','Business Pro','ธุรกิจ','เว็บไซต์บริษัทและบริการ','{"hero":"เติบโตไปด้วยกัน"}'),
('shop','Minimal Shop','ร้านค้า','หน้าร้านสินค้าออนไลน์','{"hero":"สิ่งดี ๆ ที่คัดสรรเพื่อคุณ"}'),
('blog','Editorial Blog','บล็อก','บทความและนิตยสาร','{"hero":"เรื่องราวที่อยากแบ่งปัน"}'),
('landing','Launch Page','Landing Page','หน้าโปรโมตสินค้า','{"hero":"เริ่มต้นสิ่งใหม่วันนี้"}'),
('restaurant','Taste Restaurant','ร้านอาหาร','เว็บไซต์ร้านอาหารและคาเฟ่','{"hero":"รสชาติที่ทำให้ทุกวันพิเศษ"}')
on conflict(id) do update set name=excluded.name,category=excluded.category,description=excluded.description,schema=excluded.schema;

-- Promote your own account to administrator after signing up:
-- update public.profiles set role='admin' where id=(select id from auth.users where email='YOUR_EMAIL');
