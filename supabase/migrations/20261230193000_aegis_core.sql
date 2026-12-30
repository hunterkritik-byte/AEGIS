-- AEGIS persistent core. User access is owner-scoped; backend uses a private service connection.
create schema if not exists aegis;
create table if not exists aegis.memberships (user_id uuid primary key references auth.users(id) on delete cascade, role text not null default 'viewer' check(role in ('viewer','analyst','operator','admin')), created_at timestamptz not null default now());
create table if not exists aegis.inspections (id uuid primary key default gen_random_uuid(), owner_id uuid not null references auth.users(id) on delete cascade, target_label text not null check(length(target_label) between 1 and 200), status text not null default 'queued' check(status in ('queued','running','completed','failed','cancelled')), authorization_confirmed boolean not null default false check(authorization_confirmed), created_at timestamptz not null default now(), completed_at timestamptz);
create table if not exists aegis.findings (id uuid primary key default gen_random_uuid(), inspection_id uuid not null references aegis.inspections(id) on delete cascade, owner_id uuid not null references auth.users(id) on delete cascade, severity text not null check(severity in ('info','low','medium','high','critical')), title text not null, evidence jsonb not null default '{}'::jsonb, rule_id text, sha256 text check(sha256 is null or sha256 ~ '^[0-9a-f]{64}$'), created_at timestamptz not null default now());
create table if not exists aegis.audit_events (id bigint generated always as identity primary key, actor_id uuid references auth.users(id) on delete set null, action text not null, resource_type text not null, resource_id text, details jsonb not null default '{}'::jsonb, created_at timestamptz not null default now());
create index if not exists inspections_owner_created_idx on aegis.inspections(owner_id,created_at desc);
create index if not exists findings_owner_created_idx on aegis.findings(owner_id,created_at desc);
create index if not exists audit_actor_created_idx on aegis.audit_events(actor_id,created_at desc);
alter table aegis.memberships enable row level security;alter table aegis.inspections enable row level security;alter table aegis.findings enable row level security;alter table aegis.audit_events enable row level security;
revoke all on schema aegis from anon,authenticated;grant usage on schema aegis to authenticated;grant select on aegis.memberships,aegis.inspections,aegis.findings to authenticated;
drop policy if exists membership_self_read on aegis.memberships;create policy membership_self_read on aegis.memberships for select to authenticated using(user_id=(select auth.uid()));
drop policy if exists inspections_owner_read on aegis.inspections;create policy inspections_owner_read on aegis.inspections for select to authenticated using(owner_id=(select auth.uid()));
drop policy if exists findings_owner_read on aegis.findings;create policy findings_owner_read on aegis.findings for select to authenticated using(owner_id=(select auth.uid()));

drop policy if exists audit_admin_read on aegis.audit_events;
create policy audit_admin_read on aegis.audit_events for select to authenticated using (exists (select 1 from aegis.memberships m where m.user_id=(select auth.uid()) and m.role='admin'));
