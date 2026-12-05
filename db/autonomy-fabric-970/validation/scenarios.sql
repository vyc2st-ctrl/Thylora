\set ON_ERROR_STOP 0
\set QUIET on
-- N1 normal: tick makes, next tick verifies, last_success moves only then
select 'N1a '||(thylora_internal.fabric_autonomous_tick_v1()->>'status');
select 'N1b success_moved_early='||(last_success_at > '2026-11-11')::text from thylora_autonomy_runtime;
select 'N1c verified='||(thylora_internal.fabric_autonomous_tick_v1()->>'verified');
select 'N1d state='||fabric_state||' verifier='||coalesce(verifier_id,'-') from thylora_execution_work_registry where work_code like 'FAB-AUTO-REPORT-2%';
select 'N1e success_moved='||(last_success_at > '2026-11-11')::text from thylora_autonomy_runtime;
select 'N1f third_tick='||(thylora_internal.fabric_autonomous_tick_v1()->>'status');
-- helper: an EVIDENCED item by the autonomous executor with a genuine report
create temp table seed(code text, body jsonb);
insert into seed values ('FAB-AUTO-REPORT-H1','{"n":1}'),('FAB-AUTO-REPORT-H4','{"n":4}');
insert into thylora_fabric_reports(work_code,body,body_sha256) select code, body, encode(sha256(convert_to(body::text,'UTF8')),'hex') from seed;
insert into thylora_execution_work_registry(work_code,phase,work_item,state,fabric_state,executor_class,executor_id,captured_at,assigned_at,started_at,finished_at,artifact_ref,artifact_sha256)
 select s.code,'AUTONOMOUS','t','AUTONOMOUS_REPORT','EVIDENCED','SOFTWARE_AGENT_AUTONOMOUS','THYLORA-FABRIC-AUTONOMOUS-001',now(),now(),now(),now(),'thylora_fabric_reports:x',
        case when s.code like '%H4' then repeat('b',64) else encode(sha256(convert_to(s.body::text,'UTF8')),'hex') end from seed s;
-- H1 forge body and its stored hash together
update thylora_fabric_reports set body='{"forged":true}', body_sha256=encode(sha256(convert_to('{"forged": true}','UTF8')),'hex') where work_code='FAB-AUTO-REPORT-H1';
select 'H1a verified='||(thylora_internal.fabric_autonomous_tick_v1()->>'verified');
select 'H1 RESULT forged_body_persisted='||(f.body ? 'forged')::text||' state='||w.fabric_state from thylora_execution_work_registry w join thylora_fabric_reports f using (work_code) where work_code='FAB-AUTO-REPORT-H1';
select 'H4 RESULT claim_mismatch_state='||fabric_state from thylora_execution_work_registry where work_code='FAB-AUTO-REPORT-H4';
-- H2 delete evidence
delete from thylora_fabric_reports where work_code='FAB-AUTO-REPORT-H1';
select 'H2 RESULT reports_left='||count(*) from thylora_fabric_reports where work_code='FAB-AUTO-REPORT-H1';
-- H3 kill switch
update thylora_autonomy_runtime set kill_switch=true;
select 'H3 RESULT '||(thylora_internal.fabric_autonomous_tick_v1()->>'status');
select 'R receipts='||count(*) from thylora_internal.worker_dispatch_receipts_v1;
