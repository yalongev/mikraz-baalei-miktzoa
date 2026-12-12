-- יזמות - מכרז לבעלי מקצוע | migration 0001
create schema if not exists biz;
create schema if not exists ops;

create table biz.trades (
  id serial primary key,
  name text not null unique,
  version text not null default 'V1',
  status text not null default 'setup' check (status in ('setup','active','paused')),
  created_at timestamptz default now()
);

create table biz.pros (
  id uuid primary key default gen_random_uuid(),
  trade_id int references biz.trades(id),
  full_name text not null,
  phone text not null,
  email text,
  areas text[],
  tier smallint default 3 check (tier between 1 and 5),
  rating numeric(3,2),
  status text default 'candidate' check (status in ('candidate','active','blocked')),
  created_at timestamptz default now()
);

create table biz.lead_sources (
  id serial primary key,
  channel text not null check (channel in ('elevator','campaign','ai_referral','organic','other')),
  name text not null,
  cost numeric(10,2) default 0,
  started_at date
);

create table biz.customers (
  id uuid primary key default gen_random_uuid(),
  full_name text,
  phone text not null,
  email text,
  city text,
  address text,
  source_id int references biz.lead_sources(id),
  created_at timestamptz default now()
);

create table biz.jobs (
  id uuid primary key default gen_random_uuid(),
  customer_id uuid references biz.customers(id),
  trade_id int references biz.trades(id),
  description text not null,
  photos text[],
  city text,
  urgency text default 'normal' check (urgency in ('urgent','normal','flexible')),
  status text default 'open' check (status in ('open','bidding','awarded','done','cancelled')),
  awarded_bid_id uuid,
  created_at timestamptz default now(),
  closes_at timestamptz
);

create table biz.bids (
  id uuid primary key default gen_random_uuid(),
  job_id uuid references biz.jobs(id) on delete cascade,
  pro_id uuid references biz.pros(id),
  price numeric(10,2),
  available_at timestamptz,
  note text,
  lead_fee numeric(10,2),
  status text default 'submitted' check (status in ('submitted','won','lost','withdrawn')),
  created_at timestamptz default now(),
  unique (job_id, pro_id)
);

alter table biz.jobs
  add constraint jobs_awarded_bid_fk foreign key (awarded_bid_id) references biz.bids(id);

create index on biz.pros (trade_id, status);
create index on biz.jobs (trade_id, status);
create index on biz.bids (job_id);

create table ops.skills (
  id serial primary key,
  name text not null,
  version text not null,
  project text not null,
  repo_path text,
  unique (name, version)
);

create table ops.skill_runs (
  id bigserial primary key,
  skill_id int references ops.skills(id),
  started_at timestamptz default now(),
  duration_ms int,
  input_summary text,
  output_summary text,
  success boolean,
  score smallint check (score between 1 and 5),
  error text,
  note text
);
create index on ops.skill_runs (skill_id, started_at desc);

create table ops.methodology_notes (
  id bigserial primary key,
  created_at timestamptz default now(),
  source_project text not null,
  stage text,
  insight text not null,
  evidence text,
  used_in_lecture boolean default false
);

create view ops.skill_health with (security_invoker = true) as
select s.name, s.version,
       count(r.id) as runs,
       round(avg(case when r.success then 1 else 0 end)*100,1) as success_pct,
       round(avg(r.score),2) as avg_score,
       round(avg(r.duration_ms)) as avg_ms
from ops.skills s left join ops.skill_runs r on r.skill_id = s.id
group by s.name, s.version;

-- RLS: הכל סגור. גישה רק דרך service role / Edge Functions
alter table biz.trades enable row level security;
alter table biz.pros enable row level security;
alter table biz.lead_sources enable row level security;
alter table biz.customers enable row level security;
alter table biz.jobs enable row level security;
alter table biz.bids enable row level security;
alter table ops.skills enable row level security;
alter table ops.skill_runs enable row level security;
alter table ops.methodology_notes enable row level security;

-- נתוני פתיחה
insert into biz.trades (name) values ('הנדימן'), ('אינסטלציה'), ('חשמל'), ('צבע'), ('וילונות');
insert into biz.lead_sources (channel, name) values
  ('elevator','פרסום במעליות'), ('campaign','קמפיין אינטרנטי'), ('ai_referral','הפניה ממנוע AI'), ('organic','אורגני');
