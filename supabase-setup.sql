-- Somiti Khata (সমিতি খাতা) Supabase setup
-- Supabase Dashboard > SQL Editor এ এই স্ক্রিপ্টটি রান করুন।

create table if not exists public.somiti_data (
  user_id uuid primary key references auth.users(id) on delete cascade,
  data jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);

alter table public.somiti_data enable row level security;

-- নিজের ডেটা নিজে পড়তে পারবে
drop policy if exists "somiti_select_own" on public.somiti_data;
create policy "somiti_select_own"
on public.somiti_data
for select
using (auth.uid() = user_id);

-- নিজের ডেটা নিজে তৈরি করতে পারবে
drop policy if exists "somiti_insert_own" on public.somiti_data;
create policy "somiti_insert_own"
on public.somiti_data
for insert
with check (auth.uid() = user_id);

-- নিজের ডেটা নিজে আপডেট করতে পারবে
drop policy if exists "somiti_update_own" on public.somiti_data;
create policy "somiti_update_own"
on public.somiti_data
for update
using (auth.uid() = user_id)
with check (auth.uid() = user_id);

-- নিজের ডেটা নিজে মুছতে পারবে (ঐচ্ছিক)
drop policy if exists "somiti_delete_own" on public.somiti_data;
create policy "somiti_delete_own"
on public.somiti_data
for delete
using (auth.uid() = user_id);

-- updated_at অটো আপডেট (ঐচ্ছিক)
create or replace function public.set_updated_at()
returns trigger as $$
begin
  new.updated_at = now();
  return new;
end;
$$ language plpgsql;

drop trigger if exists set_somiti_data_updated_at on public.somiti_data;
create trigger set_somiti_data_updated_at
before update on public.somiti_data
for each row execute function public.set_updated_at();
