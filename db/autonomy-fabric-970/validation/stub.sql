create schema thylora_internal;
create table thylora_execution_work_registry (work_code text primary key, product_code text, phase text not null, work_item text not null,
 owner_role text, who text, where_system text, why text, dependency text, acceptance_test text, state text, evidence jsonb,
 created_at timestamptz default now(), updated_at timestamptz default now());
insert into thylora_execution_work_registry(work_code,phase,work_item,state) values ('LEGACY-1','X','legacy','IMPLEMENTATION_ACTIVE');
create table thylora_autonomy_runtime (singleton boolean primary key default true, enabled boolean, kill_switch boolean, last_success_at timestamptz, updated_at timestamptz);
insert into thylora_autonomy_runtime values (true,true,false,'2026-11-10',now());
create table thylora_autonomy_tasks (id int, state text); insert into thylora_autonomy_tasks values (1,'HELD'),(2,'WAITING_EXTERNAL');
create table thylora_change_impact_queue (impact_id int, status text); insert into thylora_change_impact_queue values (1,'DONE');
create table thylora_internal.worker_dispatch_receipts_v1 (receipt_id uuid default gen_random_uuid(), worker_code text, trigger_source text, started_at timestamptz, finished_at timestamptz, status text, result jsonb);
