begin;
create table public.eg_provisional_workers (
 id uuid primary key default gen_random_uuid(),
 company_id uuid not null references public.eg_companies(id) on delete cascade,
 nickname text not null check (char_length(btrim(nickname)) between 1 and 80),
 active boolean not null default true,
 created_at timestamptz not null default now(),
 unique(company_id,id)
);
create unique index eg_provisional_workers_nick_idx on public.eg_provisional_workers(company_id, lower(btrim(nickname)));
create table public.eg_provisional_hours (
 id uuid primary key default gen_random_uuid(),
 company_id uuid not null references public.eg_companies(id) on delete cascade,
 worker_id uuid not null,
 site_id uuid,
 started_at timestamptz not null,
 ended_at timestamptz not null,
 break_seconds integer not null default 0,
 created_at timestamptz not null default now(),
 foreign key(company_id,worker_id) references public.eg_provisional_workers(company_id,id),
 foreign key(company_id,site_id) references public.eg_sites(company_id,id) on delete set null (site_id),
 check(ended_at > started_at and ended_at-started_at <= interval '24 hours'),
 check(break_seconds >= 0 and break_seconds < extract(epoch from ended_at-started_at))
);
create index eg_provisional_hours_company_date_idx on public.eg_provisional_hours(company_id,started_at);
create index eg_provisional_hours_worker_idx on public.eg_provisional_hours(company_id,worker_id);
create index eg_provisional_hours_site_idx on public.eg_provisional_hours(company_id,site_id);
alter table public.eg_provisional_workers enable row level security;
alter table public.eg_provisional_hours enable row level security;
revoke all on public.eg_provisional_workers, public.eg_provisional_hours from public, anon, authenticated;
grant select,insert on public.eg_provisional_workers to authenticated;
grant update(nickname,active) on public.eg_provisional_workers to authenticated;
grant select,insert,delete on public.eg_provisional_hours to authenticated;
grant update(worker_id,site_id,started_at,ended_at,break_seconds) on public.eg_provisional_hours to authenticated;
create policy eg_provisional_workers_manage on public.eg_provisional_workers for all to authenticated
 using (private.eg_is_owner(company_id)) with check (private.eg_is_owner(company_id));
create policy eg_provisional_hours_manage on public.eg_provisional_hours for all to authenticated
 using (private.eg_is_owner(company_id)) with check (private.eg_is_owner(company_id));
commit;
