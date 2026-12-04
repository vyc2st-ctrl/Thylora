\set ON_ERROR_STOP 0
\echo S1 self-verify by spelling (strong = rejected)
insert into thylora_execution_work_registry(work_code,work_item,fabric_state,executor_class,executor_id,assigned_at,finished_at,artifact_ref,verifier_id,verified_at,readback_ref) values ('S1','t','VERIFIED','SOFTWARE_AGENT_SESSION','claude-680',now(),now(),'repo:x','Claude-680 ',now(),'rb');
\echo S2 future heartbeat (strong = rejected)
insert into thylora_execution_work_registry(work_code,work_item,fabric_state,executor_class,executor_id,assigned_at,started_at,heartbeat_at,heartbeat_ttl_seconds) values ('S2','t','EXECUTING','SOFTWARE_AGENT_SESSION','claude-680',now(),now(),now()+interval '10 years',60);
\echo S2b finished before started (strong = rejected)
insert into thylora_execution_work_registry(work_code,work_item,fabric_state,executor_class,executor_id,assigned_at,started_at,finished_at,artifact_ref) values ('S2b','t','EVIDENCED','SOFTWARE_AGENT_SESSION','claude-680',now(),now(),now()-interval '1 day','repo:x');
\echo S3 VERIFIED silently relabelled ASSIGNED (strong = rejected)
insert into thylora_execution_work_registry(work_code,work_item,fabric_state,executor_class,executor_id,assigned_at,finished_at,artifact_ref,verifier_id,verified_at,readback_ref) values ('S3','t','VERIFIED','SOFTWARE_AGENT_SESSION','claude-680',now(),now(),'repo:x','chatgpt',now(),'rb');
update thylora_execution_work_registry set fabric_state='ASSIGNED' where work_code='S3';
\echo S4 negative attempts (strong = rejected)
insert into thylora_execution_work_registry(work_code,work_item,attempts) values ('S4','t',-3);
\echo RESULT
select string_agg(work_code||'='||coalesce(fabric_state,'null'),' ' order by work_code) as accepted_rows from thylora_execution_work_registry where work_code like 'S%';
