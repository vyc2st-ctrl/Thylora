-- =====================================================================
-- ALL-SPORTS WORLD BUILD — BUILT 2026-11-14 under Chairman authorization
-- Chairman's word, 2026-11-14 ~17:11 EST: "how else we gonna get the
-- teams if we don't [build] them… it all don't have to wait on me…
-- You may have to design the whole world."
-- This is WORLD CONTENT for his mirror world, labeled BUILT — it is not
-- Earth evidence and claims nothing pre-existing except where a line
-- below says CANON. The Chairman can rename or re-rule any of it in
-- one word; corrections land as new statements, history is kept.
-- Run once in the Supabase SQL editor for thylora-dash
-- (ref jvsdxhrfhtlgaknhjxlz). Idempotent: safe to re-run.
-- NOTE: if public.sports_team_registry.unresolved is text[] rather than
-- jsonb, replace '[]'::jsonb below with ARRAY[]::text[].
-- =====================================================================

-- 1) Competitions mapping: competition_code -> sport (the spec's design).
create table if not exists public.sports_competitions (
  competition_code text primary key,
  sport text not null,
  league_display_name text not null,
  level text not null default 'pro',
  build_label text
);
alter table public.sports_competitions enable row level security;
drop policy if exists sports_competitions_read on public.sports_competitions;
create policy sports_competitions_read on public.sports_competitions
  for select to authenticated using (true);
grant select on public.sports_competitions to authenticated;

insert into public.sports_competitions (competition_code, sport, league_display_name, level, build_label) values
  ('ERFL-001', 'Football', 'ERFL Football League', 'pro', 'BUILT 2026-11-14 under Chairman authorization — BUILD DECISION — basis: the 32-team flagship league; its named MuusyMuur team (Baltimore Ironveil) plays at the Peete Complex, whose footprint is Earth''s Baltimore football stadium. League letters stay unexpanded — expansion is the Chairman''s word.'),
  ('GGL-001', 'Soccer', 'GGL Soccer League', 'pro', 'BUILT 2026-11-14 under Chairman authorization — CANON BASIS — the GGL flagship is the VyreCrest Stadium soccer flagship (organization record, 2026-11-10). League letters stay unexpanded.'),
  ('EBBL-001', 'Basketball', 'EdereAirah Basketball League', 'pro', 'BUILT 2026-11-14 under Chairman authorization — BUILD — new league for a sport the Chairman named.'),
  ('EBSL-001', 'Baseball', 'EdereAirah Baseball League', 'pro', 'BUILT 2026-11-14 under Chairman authorization — BUILD — new league (app chips carry Baseball).'),
  ('THWL-001', 'Wrestling', 'Thylora Wrestling League', 'pro', 'BUILT 2026-11-14 under Chairman authorization — BUILD — new promotion for a sport the Chairman named. Wrestling runs on stables, not city teams.'),
  ('ESCS-001', 'Stock Car Racing', 'EdereAirah Stock Car Series', 'pro', 'BUILT 2026-11-14 under Chairman authorization — BUILD — NASCAR-style series the Chairman named.'),
  ('EOWS-001', 'Open Wheel Racing', 'EdereAirah Open Wheel Series', 'pro', 'BUILT 2026-11-14 under Chairman authorization — BUILD — Indy-style series the Chairman named.'),
  ('EGHT-001', 'Hockey', 'EdereAirah Hockey League', 'pro', 'BUILT 2026-11-14 under Chairman authorization — BUILD — app chips carry Hockey.'),
  ('ECCL-001', 'College', 'EdereAirah College Conference', 'college', 'BUILT 2026-11-14 under Chairman authorization — BUILD — app chips carry College; college football programs.'),
  ('ECL-001', 'Combat', 'EdereAirah Combat League', 'pro', 'BUILT 2026-11-14 under Chairman authorization — BUILD — app chips carry Combat; boxing/MMA camps.'),
  ('EGTO-001', 'Golf', 'EdereAirah Golf Tour', 'pro', 'BUILT 2026-11-14 under Chairman authorization — BUILD — a tour of chapters anchored to courses, not teams (see build record).')
on conflict (competition_code) do update
  set sport = excluded.sport, league_display_name = excluded.league_display_name,
      level = excluded.level, build_label = excluded.build_label;

-- 2) Venues.
create table if not exists public.sports_venues (
  venue_name text primary key,
  home_world_place text,
  venue_kind text,
  build_label text
);
alter table public.sports_venues enable row level security;
drop policy if exists sports_venues_read on public.sports_venues;
create policy sports_venues_read on public.sports_venues
  for select to authenticated using (true);
grant select on public.sports_venues to authenticated;

insert into public.sports_venues (venue_name, home_world_place, venue_kind, build_label) values
  ('Peete Complex', 'MuusyMuur', 'stadium — football / college', 'CANON (Chairman, 2026-11-10)'),
  ('VyreCrest Stadium', 'Our Africa', 'stadium — soccer', 'CANON (Chairman, 2026-11-10)'),
  ('Peete Complex Arena', 'MuusyMuur', 'arena — basketball / hockey', 'BUILD — arena of the Peete Complex grounds'),
  ('Yskaan Ring', 'Vyre Ring', 'race track — stock car / open wheel', 'BUILD — the Chairman''s own race track'),
  ('Little Yskaan', 'MuusyMuur', 'test track', 'BUILD — the Chairman''s own test track'),
  ('RuumSyx Arena', 'MuusyMuur', 'arena — wrestling / combat', 'BUILD — arena under his RuumSyx venue line'),
  ('Ironveil Links', 'MuusyMuur', 'golf course', 'BUILD'),
  ('Sea-to-Lake Course', 'Sea-to-Lake (Palm Beach mirror)', 'golf course', 'BUILD — mirror of the Mar-a-Lago course; ownership mirrors Earth per the Chairman''s 2026-11-14 ruling'),
  ('Lorran Dunes', 'Lorran', 'golf course', 'BUILD'),
  ('Yehkaar Meadow Course', 'Yehkaar', 'golf course', 'BUILD'),
  ('Vyre Highlands', 'Vyre', 'golf course', 'BUILD'),
  ('Rosewood Pines Course', 'Rosewood', 'golf course', 'BUILD'),
  ('Muurhaven Shores', 'Muurhaven', 'golf course', 'BUILD'),
  ('Granite Bay Course', 'Granite Bay', 'golf course', 'BUILD')
on conflict (venue_name) do update
  set home_world_place = excluded.home_world_place, venue_kind = excluded.venue_kind,
      build_label = excluded.build_label;

-- 3) Canon anchors: stadium references the Chairman already set.
--    Peete Complex for the MuusyMuur football team; VyreCrest Stadium
--    for the soccer flagship (also corrects its home text per the
--    2026-11-10 organization record — old text stays in that record).
update public.sports_team_registry
  set stadium_reference = 'Peete Complex'
  where team_code = 'ERFL-BALTIMORE-IRONVEIL';
update public.sports_team_registry
  set stadium_reference = 'VyreCrest Stadium'
  where team_code = 'GGL-TEAM-FLAGSHIP';

-- 4) ERFL naming pass: the 30 open slots get their team identities.
--    team_code is identity and does not change; names are BUILD labels.
update public.sports_team_registry set thylora_name = 'NuuYark Sentinels', earth_english_name = 'New York Sentinels', home_world_place = 'NuuYark', earth_mirror_place = 'New York' where team_code = 'ERFL-SLOT-03' and (thylora_name is null or btrim(thylora_name) = '');
update public.sports_team_registry set thylora_name = 'Shykago Forge', earth_english_name = 'Chicago Forge', home_world_place = 'Shykago', earth_mirror_place = 'Chicago' where team_code = 'ERFL-SLOT-04' and (thylora_name is null or btrim(thylora_name) = '');
update public.sports_team_registry set thylora_name = 'Saynt Luwis River Wardens', earth_english_name = 'St. Louis River Wardens', home_world_place = 'Saynt Luwis', earth_mirror_place = 'St. Louis' where team_code = 'ERFL-SLOT-05' and (thylora_name is null or btrim(thylora_name) = '');
update public.sports_team_registry set thylora_name = 'Loss Anjel Comets', earth_english_name = 'Los Angeles Comets', home_world_place = 'Loss Anjel', earth_mirror_place = 'Los Angeles' where team_code = 'ERFL-SLOT-06' and (thylora_name is null or btrim(thylora_name) = '');
update public.sports_team_registry set thylora_name = 'Lundun Wardens', earth_english_name = 'London Wardens', home_world_place = 'Lundun', earth_mirror_place = 'London' where team_code = 'ERFL-SLOT-07' and (thylora_name is null or btrim(thylora_name) = '');
update public.sports_team_registry set thylora_name = 'Rosewood Embers', earth_english_name = 'Rosewood Embers', home_world_place = 'Rosewood', earth_mirror_place = NULL where team_code = 'ERFL-SLOT-08' and (thylora_name is null or btrim(thylora_name) = '');
update public.sports_team_registry set thylora_name = 'Greenwood Wall', earth_english_name = 'Greenwood Wall', home_world_place = 'Greenwood', earth_mirror_place = NULL where team_code = 'ERFL-SLOT-09' and (thylora_name is null or btrim(thylora_name) = '');
update public.sports_team_registry set thylora_name = 'Oscarville Lanterns', earth_english_name = 'Oscarville Lanterns', home_world_place = 'Oscarville', earth_mirror_place = NULL where team_code = 'ERFL-SLOT-10' and (thylora_name is null or btrim(thylora_name) = '');
update public.sports_team_registry set thylora_name = 'Yehkaar Ironworks', earth_english_name = 'Yehkaar Ironworks', home_world_place = 'Yehkaar', earth_mirror_place = NULL where team_code = 'ERFL-SLOT-11' and (thylora_name is null or btrim(thylora_name) = '');
update public.sports_team_registry set thylora_name = 'Vyre Crestriders', earth_english_name = 'Vyre Crestriders', home_world_place = 'Vyre', earth_mirror_place = NULL where team_code = 'ERFL-SLOT-12' and (thylora_name is null or btrim(thylora_name) = '');
update public.sports_team_registry set thylora_name = 'Thylor City Standard', earth_english_name = 'Thylor City Standard', home_world_place = 'Thylor City', earth_mirror_place = NULL where team_code = 'ERFL-SLOT-13' and (thylora_name is null or btrim(thylora_name) = '');
update public.sports_team_registry set thylora_name = 'Muurhaven Breakers', earth_english_name = 'Muurhaven Breakers', home_world_place = 'Muurhaven', earth_mirror_place = NULL where team_code = 'ERFL-SLOT-14' and (thylora_name is null or btrim(thylora_name) = '');
update public.sports_team_registry set thylora_name = 'Kylon Chargers', earth_english_name = 'Kylon Chargers', home_world_place = 'Kylon Ford', earth_mirror_place = NULL where team_code = 'ERFL-SLOT-15' and (thylora_name is null or btrim(thylora_name) = '');
update public.sports_team_registry set thylora_name = 'Bramblewick Thorns', earth_english_name = 'Bramblewick Thorns', home_world_place = 'Bramblewick', earth_mirror_place = NULL where team_code = 'ERFL-SLOT-16' and (thylora_name is null or btrim(thylora_name) = '');
update public.sports_team_registry set thylora_name = 'Drayton Vale Miners', earth_english_name = 'Drayton Vale Miners', home_world_place = 'Drayton Vale', earth_mirror_place = NULL where team_code = 'ERFL-SLOT-17' and (thylora_name is null or btrim(thylora_name) = '');
update public.sports_team_registry set thylora_name = 'Hester Vale Hearth', earth_english_name = 'Hester Vale Hearth', home_world_place = 'Hester Vale', earth_mirror_place = NULL where team_code = 'ERFL-SLOT-18' and (thylora_name is null or btrim(thylora_name) = '');
update public.sports_team_registry set thylora_name = 'Obi Crossing Ferrymen', earth_english_name = 'Obi Crossing Ferrymen', home_world_place = 'Obi Crossing', earth_mirror_place = NULL where team_code = 'ERFL-SLOT-19' and (thylora_name is null or btrim(thylora_name) = '');
update public.sports_team_registry set thylora_name = 'Cedar Hollow Stags', earth_english_name = 'Cedar Hollow Stags', home_world_place = 'Cedar Hollow', earth_mirror_place = NULL where team_code = 'ERFL-SLOT-20' and (thylora_name is null or btrim(thylora_name) = '');
update public.sports_team_registry set thylora_name = 'Port Saffron Gulls', earth_english_name = 'Port Saffron Gulls', home_world_place = 'Port Saffron', earth_mirror_place = NULL where team_code = 'ERFL-SLOT-21' and (thylora_name is null or btrim(thylora_name) = '');
update public.sports_team_registry set thylora_name = 'Ironbridge Anvils', earth_english_name = 'Ironbridge Anvils', home_world_place = 'Ironbridge', earth_mirror_place = NULL where team_code = 'ERFL-SLOT-22' and (thylora_name is null or btrim(thylora_name) = '');
update public.sports_team_registry set thylora_name = 'Willow Bend Foxes', earth_english_name = 'Willow Bend Foxes', home_world_place = 'Willow Bend', earth_mirror_place = NULL where team_code = 'ERFL-SLOT-23' and (thylora_name is null or btrim(thylora_name) = '');
update public.sports_team_registry set thylora_name = 'Granite Bay Bastion', earth_english_name = 'Granite Bay Bastion', home_world_place = 'Granite Bay', earth_mirror_place = NULL where team_code = 'ERFL-SLOT-24' and (thylora_name is null or btrim(thylora_name) = '');
update public.sports_team_registry set thylora_name = 'Amber Falls Otters', earth_english_name = 'Amber Falls Otters', home_world_place = 'Amber Falls', earth_mirror_place = NULL where team_code = 'ERFL-SLOT-25' and (thylora_name is null or btrim(thylora_name) = '');
update public.sports_team_registry set thylora_name = 'Northgate Wolves', earth_english_name = 'Northgate Wolves', home_world_place = 'Northgate', earth_mirror_place = NULL where team_code = 'ERFL-SLOT-26' and (thylora_name is null or btrim(thylora_name) = '');
update public.sports_team_registry set thylora_name = 'Saltmarsh Herons', earth_english_name = 'Saltmarsh Herons', home_world_place = 'Saltmarsh', earth_mirror_place = NULL where team_code = 'ERFL-SLOT-27' and (thylora_name is null or btrim(thylora_name) = '');
update public.sports_team_registry set thylora_name = 'Ember City Firebirds', earth_english_name = 'Ember City Firebirds', home_world_place = 'Ember City', earth_mirror_place = NULL where team_code = 'ERFL-SLOT-28' and (thylora_name is null or btrim(thylora_name) = '');
update public.sports_team_registry set thylora_name = 'Twin Rivers Current', earth_english_name = 'Twin Rivers Current', home_world_place = 'Twin Rivers', earth_mirror_place = NULL where team_code = 'ERFL-SLOT-29' and (thylora_name is null or btrim(thylora_name) = '');
update public.sports_team_registry set thylora_name = 'Highplain Bison', earth_english_name = 'Highplain Bison', home_world_place = 'Highplain', earth_mirror_place = NULL where team_code = 'ERFL-SLOT-30' and (thylora_name is null or btrim(thylora_name) = '');
update public.sports_team_registry set thylora_name = 'Coral Point Sharks', earth_english_name = 'Coral Point Sharks', home_world_place = 'Coral Point', earth_mirror_place = NULL where team_code = 'ERFL-SLOT-31' and (thylora_name is null or btrim(thylora_name) = '');
update public.sports_team_registry set thylora_name = 'Southmere Owls', earth_english_name = 'Southmere Owls', home_world_place = 'Southmere', earth_mirror_place = NULL where team_code = 'ERFL-SLOT-32' and (thylora_name is null or btrim(thylora_name) = '');

-- 5) New teams / stables / camps / chapters for every other league.
insert into public.sports_team_registry
  (team_code, competition_code, thylora_name, earth_english_name, home_world_place, earth_mirror_place, stadium_reference, status, unresolved)
values
  ('GGL-TEAM-02', 'GGL-001', 'Eko Athletic', 'Lagos Athletic', 'Eko', 'Lagos', NULL, 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('GGL-TEAM-03', 'GGL-001', 'Nyrobi Stars', 'Nairobi Stars', 'Nyrobi', 'Nairobi', NULL, 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('GGL-TEAM-04', 'GGL-001', 'Kairo Wanderers', 'Cairo Wanderers', 'Kairo', 'Cairo', NULL, 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('GGL-TEAM-05', 'GGL-001', 'Dakar Teranga', 'Dakar Teranga', 'Dakar', 'Dakar', NULL, 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('GGL-TEAM-06', 'GGL-001', 'Egoli United', 'Johannesburg United', 'Egoli', 'Johannesburg', NULL, 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('GGL-TEAM-07', 'GGL-001', 'MuusyMuur Rovers', 'MuusyMuur Rovers', 'MuusyMuur', 'Baltimore', NULL, 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('GGL-TEAM-08', 'GGL-001', 'Lorran Athletic', 'Lorran Athletic', 'Lorran', NULL, NULL, 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('GGL-TEAM-09', 'GGL-001', 'NuuYark Union', 'New York Union', 'NuuYark', 'New York', NULL, 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('GGL-TEAM-10', 'GGL-001', 'Lundun Rovers', 'London Rovers', 'Lundun', 'London', NULL, 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('GGL-TEAM-11', 'GGL-001', 'Rosewood FC', 'Rosewood FC', 'Rosewood', NULL, NULL, 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('GGL-TEAM-12', 'GGL-001', 'Greenwood FC', 'Greenwood FC', 'Greenwood', NULL, NULL, 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('EBBL-TEAM-01', 'EBBL-001', 'MuusyMuur Skyline', 'MuusyMuur Skyline', 'MuusyMuur', 'Baltimore', 'Peete Complex Arena', 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('EBBL-TEAM-02', 'EBBL-001', 'NuuYark Towers', 'New York Towers', 'NuuYark', 'New York', NULL, 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('EBBL-TEAM-03', 'EBBL-001', 'Shykago Windrunners', 'Chicago Windrunners', 'Shykago', 'Chicago', NULL, 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('EBBL-TEAM-04', 'EBBL-001', 'Saynt Luwis Archers', 'St. Louis Archers', 'Saynt Luwis', 'St. Louis', NULL, 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('EBBL-TEAM-05', 'EBBL-001', 'Loss Anjel Waves', 'Los Angeles Waves', 'Loss Anjel', 'Los Angeles', NULL, 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('EBBL-TEAM-06', 'EBBL-001', 'Lundun Fog', 'London Fog', 'Lundun', 'London', NULL, 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('EBBL-TEAM-07', 'EBBL-001', 'Rosewood Sparks', 'Rosewood Sparks', 'Rosewood', NULL, NULL, 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('EBBL-TEAM-08', 'EBBL-001', 'Greenwood Summit', 'Greenwood Summit', 'Greenwood', NULL, NULL, 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('EBBL-TEAM-09', 'EBBL-001', 'Thylor City Scholars', 'Thylor City Scholars', 'Thylor City', NULL, NULL, 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('EBBL-TEAM-10', 'EBBL-001', 'Vyre Guardians', 'Vyre Guardians', 'Vyre', NULL, NULL, 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('EBBL-TEAM-11', 'EBBL-001', 'Kylon Meteors', 'Kylon Meteors', 'Kylon Ford', NULL, NULL, 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('EBBL-TEAM-12', 'EBBL-001', 'Port Saffron Tide', 'Port Saffron Tide', 'Port Saffron', NULL, NULL, 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('EBSL-TEAM-01', 'EBSL-001', 'MuusyMuur Harvesters', 'MuusyMuur Harvesters', 'MuusyMuur', 'Baltimore', NULL, 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('EBSL-TEAM-02', 'EBSL-001', 'NuuYark Empires', 'New York Empires', 'NuuYark', 'New York', NULL, 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('EBSL-TEAM-03', 'EBSL-001', 'Shykago Lakeshore', 'Chicago Lakeshore', 'Shykago', 'Chicago', NULL, 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('EBSL-TEAM-04', 'EBSL-001', 'Saynt Luwis Riverbats', 'St. Louis Riverbats', 'Saynt Luwis', 'St. Louis', NULL, 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('EBSL-TEAM-05', 'EBSL-001', 'Loss Anjel Palms', 'Los Angeles Palms', 'Loss Anjel', 'Los Angeles', NULL, 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('EBSL-TEAM-06', 'EBSL-001', 'Lundun Bridge', 'London Bridge', 'Lundun', 'London', NULL, 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('EBSL-TEAM-07', 'EBSL-001', 'Rosewood Pines', 'Rosewood Pines', 'Rosewood', NULL, NULL, 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('EBSL-TEAM-08', 'EBSL-001', 'Greenwood Ledger', 'Greenwood Ledger', 'Greenwood', NULL, NULL, 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('EBSL-TEAM-09', 'EBSL-001', 'Oscarville Nightwatch', 'Oscarville Nightwatch', 'Oscarville', NULL, NULL, 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('EBSL-TEAM-10', 'EBSL-001', 'Yehkaar Voltage', 'Yehkaar Voltage', 'Yehkaar', NULL, NULL, 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('EBSL-TEAM-11', 'EBSL-001', 'Muurhaven Anchors', 'Muurhaven Anchors', 'Muurhaven', NULL, NULL, 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('EBSL-TEAM-12', 'EBSL-001', 'Granite Bay Quarrymen', 'Granite Bay Quarrymen', 'Granite Bay', NULL, NULL, 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('THWL-STABLE-01', 'THWL-001', 'The Ironveil Stable', 'The Ironveil Stable', 'MuusyMuur', 'Baltimore', 'RuumSyx Arena', 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('THWL-STABLE-02', 'THWL-001', 'House of Yehkaar', 'House of Yehkaar', 'Yehkaar', NULL, 'RuumSyx Arena', 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('THWL-STABLE-03', 'THWL-001', 'The Skatylorh Clan', 'The Skatylorh Clan', 'Lorran', NULL, 'RuumSyx Arena', 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('THWL-STABLE-04', 'THWL-001', 'RuumSyx Syndicate', 'RuumSyx Syndicate', 'MuusyMuur', 'Baltimore', 'RuumSyx Arena', 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('THWL-STABLE-05', 'THWL-001', 'The Forge Family', 'The Forge Family', 'Shykago', 'Chicago', 'RuumSyx Arena', 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('THWL-STABLE-06', 'THWL-001', 'Lantern Society', 'Lantern Society', 'Oscarville', NULL, 'RuumSyx Arena', 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('THWL-STABLE-07', 'THWL-001', 'The Cee Standard', 'The Cee Standard', 'Thylor City', NULL, 'RuumSyx Arena', 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('THWL-STABLE-08', 'THWL-001', 'Nightstep Crew', 'Nightstep Crew', 'MuusyMuur', 'Baltimore', 'RuumSyx Arena', 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('THWL-STABLE-09', 'THWL-001', 'The Dividend Circle', 'The Dividend Circle', 'MuusyMuur', 'Baltimore', 'RuumSyx Arena', 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('THWL-STABLE-10', 'THWL-001', 'The Bylle Gyt Originals', 'The Bylle Gyt Originals', 'Saynt Luwis', 'St. Louis', 'RuumSyx Arena', 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('ESCS-TEAM-01', 'ESCS-001', 'Peete Family Racing', 'Peete Family Racing', 'MuusyMuur', 'Baltimore', 'Yskaan Ring', 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('ESCS-TEAM-02', 'ESCS-001', 'Ironveil Motorsports', 'Ironveil Motorsports', 'MuusyMuur', 'Baltimore', 'Yskaan Ring', 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('ESCS-TEAM-03', 'ESCS-001', 'VycRing Racing', 'VycRing Racing', 'Vyre Ring', NULL, 'Yskaan Ring', 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('ESCS-TEAM-04', 'ESCS-001', 'MuurSpeed', 'MuurSpeed', 'Muurhaven', NULL, 'Yskaan Ring', 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('ESCS-TEAM-05', 'ESCS-001', 'Yehkaar Performance', 'Yehkaar Performance', 'Yehkaar', NULL, 'Yskaan Ring', 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('ESCS-TEAM-06', 'ESCS-001', 'Lorran Thunder Racing', 'Lorran Thunder Racing', 'Lorran', NULL, 'Yskaan Ring', 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('ESCS-TEAM-07', 'ESCS-001', 'Forge & Sons Racing', 'Forge & Sons Racing', 'Shykago', 'Chicago', 'Yskaan Ring', 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('ESCS-TEAM-08', 'ESCS-001', 'Crestline Racing', 'Crestline Racing', 'Vyre', NULL, 'Yskaan Ring', 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('ESCS-TEAM-09', 'ESCS-001', 'Drayton Vale Racing', 'Drayton Vale Racing', 'Drayton Vale', NULL, 'Yskaan Ring', 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('ESCS-TEAM-10', 'ESCS-001', 'Saltmarsh Speed Co.', 'Saltmarsh Speed Co.', 'Saltmarsh', NULL, 'Yskaan Ring', 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('ESCS-TEAM-11', 'ESCS-001', 'Twin Rivers Racing', 'Twin Rivers Racing', 'Twin Rivers', NULL, 'Yskaan Ring', 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('ESCS-TEAM-12', 'ESCS-001', 'Highplain Horsepower', 'Highplain Horsepower', 'Highplain', NULL, 'Yskaan Ring', 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('EOWS-TEAM-01', 'EOWS-001', 'Peete Grand Prix Team', 'Peete Grand Prix Team', 'MuusyMuur', 'Baltimore', 'Yskaan Ring', 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('EOWS-TEAM-02', 'EOWS-001', 'Vyre Formula', 'Vyre Formula', 'Vyre', NULL, 'Yskaan Ring', 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('EOWS-TEAM-03', 'EOWS-001', 'Ironveil GP', 'Ironveil GP', 'MuusyMuur', 'Baltimore', 'Yskaan Ring', 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('EOWS-TEAM-04', 'EOWS-001', 'Kylon Racing', 'Kylon Racing', 'Kylon Ford', NULL, 'Yskaan Ring', 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('EOWS-TEAM-05', 'EOWS-001', 'NuuYark GP', 'New York GP', 'NuuYark', 'New York', 'Yskaan Ring', 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('EOWS-TEAM-06', 'EOWS-001', 'Lundun Works', 'London Works', 'Lundun', 'London', 'Yskaan Ring', 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('EOWS-TEAM-07', 'EOWS-001', 'Crestline GP', 'Crestline GP', 'Vyre', NULL, 'Yskaan Ring', 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('EOWS-TEAM-08', 'EOWS-001', 'Amber Falls Racing', 'Amber Falls Racing', 'Amber Falls', NULL, 'Yskaan Ring', 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('EOWS-TEAM-09', 'EOWS-001', 'Northgate GP', 'Northgate GP', 'Northgate', NULL, 'Yskaan Ring', 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('EOWS-TEAM-10', 'EOWS-001', 'Port Saffron Racing', 'Port Saffron Racing', 'Port Saffron', NULL, 'Yskaan Ring', 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('EGHT-TEAM-01', 'EGHT-001', 'MuusyMuur Frost', 'MuusyMuur Frost', 'MuusyMuur', 'Baltimore', 'Peete Complex Arena', 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('EGHT-TEAM-02', 'EGHT-001', 'NuuYark Ice Wardens', 'New York Ice Wardens', 'NuuYark', 'New York', NULL, 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('EGHT-TEAM-03', 'EGHT-001', 'Shykago Coldforge', 'Chicago Coldforge', 'Shykago', 'Chicago', NULL, 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('EGHT-TEAM-04', 'EGHT-001', 'Lundun Freeze', 'London Freeze', 'Lundun', 'London', NULL, 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('EGHT-TEAM-05', 'EGHT-001', 'Granite Bay Glacier', 'Granite Bay Glacier', 'Granite Bay', NULL, NULL, 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('EGHT-TEAM-06', 'EGHT-001', 'Northgate Winter', 'Northgate Winter', 'Northgate', NULL, NULL, 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('EGHT-TEAM-07', 'EGHT-001', 'Cedar Hollow Lynx', 'Cedar Hollow Lynx', 'Cedar Hollow', NULL, NULL, 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('EGHT-TEAM-08', 'EGHT-001', 'Highplain Blizzard', 'Highplain Blizzard', 'Highplain', NULL, NULL, 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('ECCL-TEAM-01', 'ECCL-001', 'MuusyMuur University Ironveil', 'MuusyMuur University Ironveil', 'MuusyMuur', 'Baltimore', 'Peete Complex', 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('ECCL-TEAM-02', 'ECCL-001', 'Thylor City Cee Scholars', 'Thylor City Cee Scholars', 'Thylor City', NULL, NULL, 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('ECCL-TEAM-03', 'ECCL-001', 'Greenwood Wall University', 'Greenwood Wall University', 'Greenwood', NULL, NULL, 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('ECCL-TEAM-04', 'ECCL-001', 'Rosewood Embers U', 'Rosewood Embers U', 'Rosewood', NULL, NULL, 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('ECCL-TEAM-05', 'ECCL-001', 'Yehkaar Tech Forge', 'Yehkaar Tech Forge', 'Yehkaar', NULL, NULL, 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('ECCL-TEAM-06', 'ECCL-001', 'Lorran Skatylorh U', 'Lorran Skatylorh U', 'Lorran', NULL, NULL, 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('ECCL-TEAM-07', 'ECCL-001', 'Vyre Crest College', 'Vyre Crest College', 'Vyre', NULL, NULL, 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('ECCL-TEAM-08', 'ECCL-001', 'Oscarville Lantern College', 'Oscarville Lantern College', 'Oscarville', NULL, NULL, 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('ECL-CAMP-01', 'ECL-001', 'Ironveil Boxing Club', 'Ironveil Boxing Club', 'MuusyMuur', 'Baltimore', NULL, 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('ECL-CAMP-02', 'ECL-001', 'Muur Combat Club', 'Muur Combat Club', 'MuusyMuur', 'Baltimore', NULL, 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('ECL-CAMP-03', 'ECL-001', 'Yehkaar Fight House', 'Yehkaar Fight House', 'Yehkaar', NULL, NULL, 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('ECL-CAMP-04', 'ECL-001', 'RuumSyx Combat Gym', 'RuumSyx Combat Gym', 'MuusyMuur', 'Baltimore', 'RuumSyx Arena', 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('ECL-CAMP-05', 'ECL-001', 'Forge MMA', 'Forge MMA', 'Shykago', 'Chicago', NULL, 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('ECL-CAMP-06', 'ECL-001', 'Lantern Boxing', 'Lantern Boxing', 'Oscarville', NULL, NULL, 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('ECL-CAMP-07', 'ECL-001', 'Saltmarsh Fight Camp', 'Saltmarsh Fight Camp', 'Saltmarsh', NULL, NULL, 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('ECL-CAMP-08', 'ECL-001', 'The Hethonic Gym', 'The Hethonic Gym', 'Saynt Luwis', 'St. Louis', NULL, 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('EGTO-CHAPTER-01', 'EGTO-001', 'Ironveil Links Chapter', 'Ironveil Links Chapter', 'MuusyMuur', 'Baltimore', 'Ironveil Links', 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('EGTO-CHAPTER-02', 'EGTO-001', 'Sea-to-Lake Chapter', 'Sea-to-Lake Chapter', 'Sea-to-Lake', 'Palm Beach', 'Sea-to-Lake Course', 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('EGTO-CHAPTER-03', 'EGTO-001', 'Lorran Dunes Chapter', 'Lorran Dunes Chapter', 'Lorran', NULL, 'Lorran Dunes', 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('EGTO-CHAPTER-04', 'EGTO-001', 'Yehkaar Meadow Chapter', 'Yehkaar Meadow Chapter', 'Yehkaar', NULL, 'Yehkaar Meadow Course', 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('EGTO-CHAPTER-05', 'EGTO-001', 'Vyre Highlands Chapter', 'Vyre Highlands Chapter', 'Vyre', NULL, 'Vyre Highlands', 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('EGTO-CHAPTER-06', 'EGTO-001', 'Rosewood Pines Chapter', 'Rosewood Pines Chapter', 'Rosewood', NULL, 'Rosewood Pines Course', 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('EGTO-CHAPTER-07', 'EGTO-001', 'Muurhaven Shores Chapter', 'Muurhaven Shores Chapter', 'Muurhaven', NULL, 'Muurhaven Shores', 'IMPLEMENTATION_ACTIVE', '[]'::jsonb),
  ('EGTO-CHAPTER-08', 'EGTO-001', 'Granite Bay Chapter', 'Granite Bay Chapter', 'Granite Bay', NULL, 'Granite Bay Course', 'IMPLEMENTATION_ACTIVE', '[]'::jsonb)
on conflict (team_code) do nothing;

-- 6) READ-BACK (run and keep the output as the receipt):
-- select c.competition_code, c.sport, count(t.team_code) as records,
--        count(t.thylora_name) as named
-- from public.sports_competitions c
-- left join public.sports_team_registry t
--   on t.competition_code = c.competition_code
-- group by c.competition_code, c.sport order by c.competition_code;
-- select count(*) as total_records,
--        count(thylora_name) as named_records
-- from public.sports_team_registry;
-- Expected after this build: 132 total records, 132 named.
