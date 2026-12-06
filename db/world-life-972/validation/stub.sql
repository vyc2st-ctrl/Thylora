create schema if not exists thylora_internal;
create table public.thylora_autonomy_runtime(singleton bool primary key default true, enabled bool default true, kill_switch bool default false);
insert into public.thylora_autonomy_runtime default values;
create table public.thylora_resident_execution_registry(resident_key text primary key);
create table public.worker_employment(id uuid primary key, employment_state text, schedule jsonb, ree_pay_rate numeric);
