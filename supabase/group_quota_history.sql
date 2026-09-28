-- Exact weekly quota history from this migration forward.
-- Run once in the Supabase SQL editor.

create table if not exists public.group_weekly_quotas (
  group_id uuid not null references public.groups(id) on delete cascade,
  week_start date not null,
  quota smallint not null check (quota between 1 and 14),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  primary key (group_id, week_start)
);

create index if not exists group_weekly_quotas_week_idx
  on public.group_weekly_quotas(group_id, week_start desc);

alter table public.group_weekly_quotas enable row level security;

drop policy if exists "members read group quota history" on public.group_weekly_quotas;
create policy "members read group quota history" on public.group_weekly_quotas
  for select to authenticated
  using (public.is_group_member(group_id, auth.uid()));

create or replace function public.current_eastern_week_start()
returns date
language sql
stable
set search_path = public
as $$
  select date_trunc('week', now() at time zone 'America/New_York')::date;
$$;

create or replace function public.capture_group_weekly_quota()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.group_weekly_quotas(group_id, week_start, quota, updated_at)
  values(new.id, public.current_eastern_week_start(), new.weekly_quota, now())
  on conflict (group_id, week_start)
  do update set quota = excluded.quota, updated_at = now();
  return new;
end;
$$;

drop trigger if exists capture_group_weekly_quota_on_change on public.groups;
create trigger capture_group_weekly_quota_on_change
after insert or update of weekly_quota on public.groups
for each row execute procedure public.capture_group_weekly_quota();

-- Establish the first accurate snapshot for every existing group.
insert into public.group_weekly_quotas(group_id, week_start, quota)
select id, public.current_eastern_week_start(), weekly_quota
from public.groups
on conflict (group_id, week_start)
do update set quota = excluded.quota, updated_at = now();
