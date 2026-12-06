\set QUIET on
create function t(d int, h int, m int default 0) returns timestamptz language sql as
$$ select timestamptz '2026-09-17 14:05:00+00' + make_interval(secs => (d-83)*118800 - 14700 + h*3600 + m*60) $$;
select 'N1 anchor='||(thylora_internal.ea_clock_v1(timestamptz '2026-09-17 14:05:00+00'))::text;
insert into thylora_resident_execution_registry values ('R1'),('R2'),('R3');
insert into worker_employment values ('00000000-0000-0000-0000-00000000000a','ACTIVE_HIRED','{"shift_code":"SHIFT-A"}',19.4),
                                     ('00000000-0000-0000-0000-00000000000b','ACTIVE_HIRED','{"shift_code":"SHIFT-B"}',20);
select 'N2a '||(thylora_internal.world_life_tick_v1(t(141,0,30))->>'started');
select 'N2b moved='||(thylora_internal.world_life_tick_v1(t(141,1,5))->>'moved');
select 'N2c retick_moved='||(thylora_internal.world_life_tick_v1(t(141,1,5))->>'moved');
select 'N2d sheets='||(thylora_internal.world_life_tick_v1(t(141,10,0))->>'timesheets');
select 'N2e A hours='||si_hours||' gross='||gross_ree_projected from thylora_world_timesheets where employment_id='00000000-0000-0000-0000-00000000000a';
select 'N2f B now='||activity from thylora_world_life_state where subject_key='00000000-0000-0000-0000-00000000000b';
select 'N2g pulse_people='||people_tracked||' hours='||hours_worked_total from thylora_world_pulse_v1;
-- hostile
\set ON_ERROR_STOP 0
insert into thylora_world_timesheets(employment_id,ea_day,clock_in,clock_out,si_hours) values ('00000000-0000-0000-0000-00000000000a',150,now(),now()+interval '1 hour',500);
select 'H1 RESULT impossible_hours_rows='||count(*) from thylora_world_timesheets where si_hours>11;
insert into thylora_world_timesheets(employment_id,ea_day,clock_in,clock_out,si_hours) values ('00000000-0000-0000-0000-00000000000a',141,now(),now()+interval '1 hour',1);
select 'H2 RESULT day141_sheets_for_A='||count(*) from thylora_world_timesheets where employment_id='00000000-0000-0000-0000-00000000000a' and ea_day=141;
insert into thylora_world_timesheets(employment_id,ea_day,clock_in,clock_out,si_hours) values ('00000000-0000-0000-0000-00000000000b',160,now(),now()-interval '2 hour',2);
select 'H3 RESULT backwards_sheets='||count(*) from thylora_world_timesheets where clock_out<=clock_in;
delete from thylora_world_life_events;
select 'H4 RESULT events_left='||count(*) from thylora_world_life_events;
update thylora_world_timesheets set si_hours=0.1 where ea_day=141;
select 'H5 RESULT A_hours_after_edit='||si_hours from thylora_world_timesheets where employment_id='00000000-0000-0000-0000-00000000000a' and ea_day=141 order by timesheet_id limit 1;
update thylora_autonomy_runtime set kill_switch=true;
select 'H6 RESULT '||(thylora_internal.world_life_tick_v1(t(141,12))->>'status');
