-- THYLORA · RAE LINK · COMPLETE DATABASE SETUP · ONE FILE
-- Paste this whole thing into the Supabase SQL Editor and press Run.
-- Additive only: every statement creates NEW rael_ objects.
-- Nothing you already have is dropped, renamed or rewritten.
-- Safe to run twice.

-- ========================================================
-- 0001_identity_channels.sql
-- ========================================================
-- RAE LINK · 0001 · Identity, profiles and channel classes
-- Workroom: WR-RAELINK-001
-- Backend: thylora-dash (jvsdxhrfhtlgaknhjxlz)
--
-- AUTHORITY NOTE
-- This file is a reviewable migration. It is NOT applied by this repository.
-- Applying DDL to the live backend is a production mutation and is held for
-- Chairman execution. Every statement is written to be idempotent and additive:
-- it creates new rael_* objects and never drops, renames or rewrites an existing
-- THYLORA table. Soft references (text codes / uuid columns without hard foreign
-- keys) are used wherever a target table could not be verified from this session.

begin;

create extension if not exists "pgcrypto";

-- Channel classes keep Earth people and EdereAriah world inhabitants separable
-- at the data layer. A world channel can never be presented as an Earth person.
do $$ begin
  create type rael_channel_class as enum (
    'EARTH_PERSON',
    'EARTH_BUSINESS',
    'EARTH_ORGANIZATION',
    'EDEREARIAH_INHABITANT',
    'WORLD_CHANNEL',
    'FAMILY_STORY',
    'THYLORA_HOUSE'
  );
exception when duplicate_object then null; end $$;

do $$ begin
  create type rael_world_status as enum ('EARTH_REAL','WORLD_SIMULATED');
exception when duplicate_object then null; end $$;

do $$ begin
  create type rael_record_state as enum ('DRAFT','ACTIVE','SUSPENDED','ARCHIVED');
exception when duplicate_object then null; end $$;

create table if not exists rael_profiles (
  user_id            uuid primary key references auth.users(id) on delete cascade,
  handle             text not null unique
                     check (handle ~ '^[a-z0-9](?:[a-z0-9_.-]{1,28}[a-z0-9])$'),
  display_name       text not null,
  bio                text,
  avatar_asset_id    uuid,
  country_code       text check (country_code is null or country_code ~ '^[A-Z]{2}$'),
  locale             text default 'en',
  is_minor           boolean not null default false,
  guardian_user_id   uuid references auth.users(id),
  profile_state      rael_record_state not null default 'ACTIVE',
  created_at         timestamptz not null default now(),
  updated_at         timestamptz not null default now(),
  -- A minor profile is never active without a recorded guardian.
  constraint rael_profiles_guardian_required
    check (is_minor = false or guardian_user_id is not null)
);

create table if not exists rael_channels (
  id                     uuid primary key default gen_random_uuid(),
  channel_code           text not null unique,
  slug                   text not null unique
                         check (slug ~ '^[a-z0-9](?:[a-z0-9-]{1,38}[a-z0-9])$'),
  owner_user_id          uuid not null references auth.users(id) on delete restrict,
  name                   text not null,
  channel_class          rael_channel_class not null,
  world_status           rael_world_status not null,
  simulated_disclosure   text,
  description            text,
  avatar_asset_id        uuid,
  banner_asset_id        uuid,
  -- Soft links. The target registries live in the existing THYLORA backend and
  -- could not be verified from the build session, so no hard FK is declared.
  business_ref           text,
  family_archive_ref     text,
  world_place_ref        text,
  channel_state          rael_record_state not null default 'DRAFT',
  created_at             timestamptz not null default now(),
  updated_at             timestamptz not null default now(),
  -- World/simulated channels must carry a visible disclosure and must never be
  -- marked EARTH_REAL. Earth channels must never carry a simulated disclosure.
  constraint rael_channels_world_truth check (
    (channel_class in ('EDEREARIAH_INHABITANT','WORLD_CHANNEL')
       and world_status = 'WORLD_SIMULATED'
       and simulated_disclosure is not null
       and length(btrim(simulated_disclosure)) >= 12)
    or
    (channel_class in ('EARTH_PERSON','EARTH_BUSINESS','EARTH_ORGANIZATION','FAMILY_STORY','THYLORA_HOUSE')
       and world_status = 'EARTH_REAL')
  )
);

create index if not exists rael_channels_owner_idx on rael_channels(owner_user_id);
create index if not exists rael_channels_class_idx on rael_channels(channel_class, channel_state);

-- Channel staff. Access is not authority: a role grants the named capability
-- only, and ownership transfer is a separate logged action.
do $$ begin
  create type rael_channel_role as enum ('OWNER','MANAGER','EDITOR','UPLOADER','ANALYST','VIEWER');
exception when duplicate_object then null; end $$;

create table if not exists rael_channel_members (
  channel_id   uuid not null references rael_channels(id) on delete cascade,
  user_id      uuid not null references auth.users(id) on delete cascade,
  member_role  rael_channel_role not null default 'VIEWER',
  member_state rael_record_state not null default 'ACTIVE',
  granted_by   uuid references auth.users(id),
  granted_at   timestamptz not null default now(),
  primary key (channel_id, user_id)
);

create table if not exists rael_follows (
  follower_user_id uuid not null references auth.users(id) on delete cascade,
  channel_id       uuid not null references rael_channels(id) on delete cascade,
  created_at       timestamptz not null default now(),
  follow_state     rael_record_state not null default 'ACTIVE',
  primary key (follower_user_id, channel_id)
);

create index if not exists rael_follows_channel_idx on rael_follows(channel_id) where follow_state = 'ACTIVE';

create or replace function rael_touch_updated_at() returns trigger
language plpgsql as $$
begin
  new.updated_at = now();
  return new;
end $$;

drop trigger if exists rael_profiles_touch on rael_profiles;
create trigger rael_profiles_touch before update on rael_profiles
  for each row execute function rael_touch_updated_at();

drop trigger if exists rael_channels_touch on rael_channels;
create trigger rael_channels_touch before update on rael_channels
  for each row execute function rael_touch_updated_at();

commit;

-- ========================================================
-- 0002_media_pipeline.sql
-- ========================================================
-- RAE LINK · 0002 · Media assets, resumable upload, pipeline custody
-- Workroom: WR-RAELINK-001
-- Pipeline order (directive):
--   Creator/Input -> Rights/Authority Gate -> Upload -> Virus/File Validation ->
--   Transcode/Encode -> Metadata -> Thumbnail/Poster -> Moderation ->
--   Publication -> Feed/Search -> Playback -> Analytics -> Monetization Ledger ->
--   Creator Share -> Payout Evidence -> Archive/Versioning

begin;

do $$ begin
  create type rael_media_kind as enum ('VIDEO','AUDIO','IMAGE','EDF','DOCUMENT','LIVE');
exception when duplicate_object then null; end $$;

do $$ begin
  create type rael_pipeline_state as enum (
    'INPUT',
    'RIGHTS_GATE',
    'UPLOAD',
    'VALIDATION',
    'TRANSCODE',
    'METADATA',
    'POSTER',
    'MODERATION',
    'PUBLISHED',
    'ARCHIVED',
    'BLOCKED',
    'WITHDRAWN'
  );
exception when duplicate_object then null; end $$;

do $$ begin
  create type rael_visibility as enum ('PRIVATE','UNLISTED','FOLLOWERS','SUBSCRIBERS','PAID','PUBLIC');
exception when duplicate_object then null; end $$;

create table if not exists rael_media_assets (
  id                   uuid primary key default gen_random_uuid(),
  asset_code           text not null unique,
  channel_id           uuid not null references rael_channels(id) on delete restrict,
  owner_user_id        uuid not null references auth.users(id) on delete restrict,
  media_kind           rael_media_kind not null,
  title                text not null,
  description          text,
  language             text default 'en',
  duration_seconds     integer check (duration_seconds is null or duration_seconds >= 0),
  byte_size            bigint check (byte_size is null or byte_size >= 0),
  checksum_sha256      text check (checksum_sha256 is null or checksum_sha256 ~ '^[a-f0-9]{64}$'),
  storage_provider     text,
  storage_key          text,
  pipeline_state       rael_pipeline_state not null default 'INPUT',
  visibility_state     rael_visibility not null default 'PRIVATE',
  -- Version chain. A new version never overwrites the published record it replaces.
  version_no           integer not null default 1 check (version_no >= 1),
  replaces_asset_id    uuid references rael_media_assets(id),
  -- Soft links into existing THYLORA registries (product, passport, order surfaces).
  product_ref          text,
  passport_ref         text,
  edf_ref              text,
  publish_at           timestamptz,
  published_at         timestamptz,
  archived_at          timestamptz,
  created_at           timestamptz not null default now(),
  updated_at           timestamptz not null default now(),
  search_document      tsvector generated always as (
    setweight(to_tsvector('simple', coalesce(title,'')), 'A') ||
    setweight(to_tsvector('simple', coalesce(description,'')), 'B')
  ) stored,
  constraint rael_assets_published_needs_time
    check (pipeline_state <> 'PUBLISHED' or published_at is not null)
);

create index if not exists rael_assets_channel_idx on rael_media_assets(channel_id, pipeline_state);
create index if not exists rael_assets_feed_idx on rael_media_assets(published_at desc)
  where pipeline_state = 'PUBLISHED';
create index if not exists rael_assets_search_idx on rael_media_assets using gin(search_document);

-- Resumable upload custody. A dropped connection must not cost the creator the
-- upload: received chunks are recorded so the client resumes at the gap.
create table if not exists rael_upload_sessions (
  id                uuid primary key default gen_random_uuid(),
  asset_id          uuid not null references rael_media_assets(id) on delete cascade,
  provider          text not null,
  upload_ref        text,
  total_bytes       bigint not null check (total_bytes > 0),
  chunk_size_bytes  integer not null default 8388608 check (chunk_size_bytes > 0),
  received_bytes    bigint not null default 0 check (received_bytes >= 0),
  received_chunks   integer[] not null default '{}',
  session_state     text not null default 'OPEN'
                    check (session_state in ('OPEN','PAUSED','COMPLETE','EXPIRED','FAILED')),
  last_heartbeat_at timestamptz not null default now(),
  expires_at        timestamptz not null default now() + interval '7 days',
  created_at        timestamptz not null default now()
);

create index if not exists rael_upload_sessions_asset_idx on rael_upload_sessions(asset_id);

-- Append-only custody trail. Every pipeline movement carries actor and evidence.
create table if not exists rael_pipeline_events (
  id           bigserial primary key,
  asset_id     uuid not null references rael_media_assets(id) on delete cascade,
  from_state   rael_pipeline_state,
  to_state     rael_pipeline_state not null,
  actor_kind   text not null default 'SYSTEM'
               check (actor_kind in ('CREATOR','STAFF','SYSTEM','MODERATOR','CHAIRMAN')),
  actor_user_id uuid references auth.users(id),
  provider     text,
  evidence     jsonb not null default '{}'::jsonb,
  note         text,
  created_at   timestamptz not null default now()
);

create index if not exists rael_pipeline_events_asset_idx on rael_pipeline_events(asset_id, id desc);

create table if not exists rael_media_renditions (
  id             uuid primary key default gen_random_uuid(),
  asset_id       uuid not null references rael_media_assets(id) on delete cascade,
  rendition_kind text not null,
  container      text,
  codec          text,
  width          integer,
  height         integer,
  bitrate_kbps   integer,
  provider       text,
  storage_key    text,
  playback_url   text,
  rendition_state text not null default 'PENDING'
                 check (rendition_state in ('PENDING','RUNNING','READY','FAILED')),
  created_at     timestamptz not null default now(),
  unique (asset_id, rendition_kind)
);

-- Accessibility is a pipeline requirement, not an afterthought. Publication is
-- blocked for timed media unless a caption track exists or a waiver is recorded
-- with a reason (see rael_publish_gate in 0008).
create table if not exists rael_media_captions (
  id            uuid primary key default gen_random_uuid(),
  asset_id      uuid not null references rael_media_assets(id) on delete cascade,
  language      text not null default 'en',
  caption_kind  text not null default 'CAPTION'
                check (caption_kind in ('CAPTION','SUBTITLE','TRANSCRIPT','DESCRIPTION')),
  caption_source text not null default 'MACHINE'
                check (caption_source in ('HUMAN','MACHINE','IMPORTED')),
  provider      text,
  storage_key   text,
  is_default    boolean not null default false,
  caption_state text not null default 'DRAFT'
                check (caption_state in ('DRAFT','READY','REJECTED')),
  created_at    timestamptz not null default now(),
  unique (asset_id, language, caption_kind)
);

create table if not exists rael_accessibility_waivers (
  asset_id     uuid primary key references rael_media_assets(id) on delete cascade,
  reason       text not null check (length(btrim(reason)) >= 8),
  approved_by  uuid not null references auth.users(id),
  approved_at  timestamptz not null default now(),
  review_due   date
);

create table if not exists rael_scan_results (
  id          uuid primary key default gen_random_uuid(),
  asset_id    uuid not null references rael_media_assets(id) on delete cascade,
  scanner     text not null,
  verdict     text not null check (verdict in ('CLEAN','INFECTED','UNSUPPORTED','ERROR')),
  declared_mime text,
  detected_mime text,
  details     jsonb not null default '{}'::jsonb,
  scanned_at  timestamptz not null default now()
);

create index if not exists rael_scan_results_asset_idx on rael_scan_results(asset_id, scanned_at desc);

create table if not exists rael_moderation_reviews (
  id             uuid primary key default gen_random_uuid(),
  asset_id       uuid not null references rael_media_assets(id) on delete cascade,
  review_stage   text not null default 'PRE_PUBLICATION'
                 check (review_stage in ('PRE_PUBLICATION','POST_PUBLICATION','APPEAL','RIGHTS_TAKEDOWN')),
  verdict        text not null check (verdict in ('PENDING','PASSED','PASSED_WITH_LIMITS','BLOCKED')),
  policy_version text,
  reasons        text[] not null default '{}',
  reviewer_kind  text not null default 'AUTOMATED'
                 check (reviewer_kind in ('AUTOMATED','HUMAN','CHAIRMAN')),
  reviewer_user_id uuid references auth.users(id),
  created_at     timestamptz not null default now()
);

create index if not exists rael_moderation_asset_idx on rael_moderation_reviews(asset_id, created_at desc);

drop trigger if exists rael_assets_touch on rael_media_assets;
create trigger rael_assets_touch before update on rael_media_assets
  for each row execute function rael_touch_updated_at();

-- Pipeline movements are recorded automatically so no transition can happen
-- without a trail, even if an operator writes the column directly.
create or replace function rael_log_pipeline_move() returns trigger
language plpgsql as $$
begin
  if tg_op = 'UPDATE' and new.pipeline_state is distinct from old.pipeline_state then
    insert into rael_pipeline_events(asset_id, from_state, to_state, actor_kind, note)
    values (new.id, old.pipeline_state, new.pipeline_state, 'SYSTEM', 'state column change');
  elsif tg_op = 'INSERT' then
    insert into rael_pipeline_events(asset_id, from_state, to_state, actor_kind, note)
    values (new.id, null, new.pipeline_state, 'CREATOR', 'asset created');
  end if;
  return new;
end $$;

drop trigger if exists rael_assets_pipeline_log on rael_media_assets;
create trigger rael_assets_pipeline_log after insert or update on rael_media_assets
  for each row execute function rael_log_pipeline_move();

commit;

-- ========================================================
-- 0003_rights_provenance_consent.sql
-- ========================================================
-- RAE LINK · 0003 · Rights, provenance, consent, takedown and appeal
-- Workroom: WR-RAELINK-001
--
-- SAFEGUARD: this schema deliberately contains no field for a medical diagnosis,
-- condition, prognosis, treatment or medical record. Minimum necessary
-- information only. rael_consents.medical_details_collected is constrained to
-- false so a future migration cannot quietly start collecting it without an
-- explicit, reviewable constraint change.

begin;

do $$ begin
  create type rael_ownership_basis as enum (
    'OWNED_ORIGINAL',
    'AUTHORIZED_BY_RIGHTS_HOLDER',
    'LICENSED',
    'PUBLIC_DOMAIN',
    'FAMILY_CONSENT',
    'WORLD_PRODUCTION',
    'UNRESOLVED'
  );
exception when duplicate_object then null; end $$;

do $$ begin
  create type rael_storytelling_mode as enum ('PRIVATE','PSEUDONYMOUS','LIMITED','PUBLIC');
exception when duplicate_object then null; end $$;

create table if not exists rael_rights_records (
  id                  uuid primary key default gen_random_uuid(),
  asset_id            uuid not null references rael_media_assets(id) on delete cascade,
  ownership_basis     rael_ownership_basis not null default 'UNRESOLVED',
  rights_holder_name  text,
  rights_holder_ref   text,
  license_ref         text,
  territory           text not null default 'WORLDWIDE',
  term_start          date,
  term_end            date,
  is_exclusive        boolean not null default false,
  authority_evidence  jsonb not null default '{}'::jsonb,
  gate_state          text not null default 'PENDING'
                      check (gate_state in ('PENDING','PASSED','FAILED','EXPIRED','REVOKED')),
  verified_by         uuid references auth.users(id),
  verified_at         timestamptz,
  created_at          timestamptz not null default now(),
  updated_at          timestamptz not null default now(),
  constraint rael_rights_term_order check (term_end is null or term_start is null or term_end >= term_start),
  -- A rights gate cannot pass while the basis is unresolved, and anything other
  -- than an owned original must name who authorized it.
  constraint rael_rights_pass_requires_basis check (
    gate_state <> 'PASSED' or (
      ownership_basis <> 'UNRESOLVED'
      and (ownership_basis in ('OWNED_ORIGINAL','PUBLIC_DOMAIN','WORLD_PRODUCTION')
           or rights_holder_name is not null)
    )
  )
);

create unique index if not exists rael_rights_one_active_per_asset
  on rael_rights_records(asset_id) where gate_state in ('PENDING','PASSED');

create table if not exists rael_provenance_events (
  id                 bigserial primary key,
  asset_id           uuid not null references rael_media_assets(id) on delete cascade,
  event_type         text not null check (event_type in
                       ('CAPTURED','CREATED','DERIVED','AI_ASSISTED','RESTORED','IMPORTED','TRANSFERRED')),
  source_description text not null,
  occurred_at        timestamptz,
  place_ref          text,
  derived_from_ref   text,
  tool_disclosure    text,
  recorded_by        uuid references auth.users(id),
  evidence           jsonb not null default '{}'::jsonb,
  created_at         timestamptz not null default now()
);

create index if not exists rael_provenance_asset_idx on rael_provenance_events(asset_id, id);

-- Consent is recorded per subject, not per upload, so a family can change how
-- their story is told without the platform losing the original record.
create table if not exists rael_consents (
  id                        uuid primary key default gen_random_uuid(),
  consent_code              text not null unique,
  subject_kind              text not null check (subject_kind in ('ADULT','MINOR','FAMILY','ESTATE','WORLD_CHARACTER')),
  subject_ref               text not null,
  subject_user_id           uuid references auth.users(id),
  guardian_user_id          uuid references auth.users(id),
  guardian_evidence         jsonb not null default '{}'::jsonb,
  storytelling_mode         rael_storytelling_mode not null default 'PRIVATE',
  scope                     text[] not null default '{}',
  medical_details_collected boolean not null default false,
  granted_at                timestamptz not null default now(),
  expires_at                timestamptz,
  revoked_at                timestamptz,
  revocation_reason         text,
  evidence                  jsonb not null default '{}'::jsonb,
  -- Children require guardian authority. No exception path is provided here.
  constraint rael_consent_minor_guardian
    check (subject_kind <> 'MINOR' or guardian_user_id is not null),
  -- Minimum necessary information. Medical detail is never a stored consent field.
  constraint rael_consent_no_medical_detail
    check (medical_details_collected = false)
);

create table if not exists rael_asset_consents (
  asset_id   uuid not null references rael_media_assets(id) on delete cascade,
  consent_id uuid not null references rael_consents(id) on delete restrict,
  attached_at timestamptz not null default now(),
  primary key (asset_id, consent_id)
);

create table if not exists rael_takedown_requests (
  id             uuid primary key default gen_random_uuid(),
  request_code   text not null unique,
  asset_id       uuid references rael_media_assets(id) on delete set null,
  channel_id     uuid references rael_channels(id) on delete set null,
  claim_kind     text not null check (claim_kind in
                   ('COPYRIGHT','TRADEMARK','PRIVACY','IMPERSONATION','CONSENT_WITHDRAWN','SAFETY','OTHER')),
  claimant_name  text not null,
  claimant_contact text not null,
  claim_statement text not null,
  evidence       jsonb not null default '{}'::jsonb,
  request_state  text not null default 'RECEIVED'
                 check (request_state in ('RECEIVED','UNDER_REVIEW','ACTIONED','REJECTED','WITHDRAWN')),
  actioned_at    timestamptz,
  created_at     timestamptz not null default now()
);

create table if not exists rael_appeals (
  id             uuid primary key default gen_random_uuid(),
  appeal_code    text not null unique,
  subject_kind   text not null check (subject_kind in ('MODERATION','TAKEDOWN','PAYOUT','ACCOUNT')),
  subject_ref    text not null,
  filed_by       uuid references auth.users(id),
  statement      text not null,
  evidence       jsonb not null default '{}'::jsonb,
  appeal_state   text not null default 'FILED'
                 check (appeal_state in ('FILED','UNDER_REVIEW','UPHELD','OVERTURNED','WITHDRAWN')),
  decided_at     timestamptz,
  decision_note  text,
  created_at     timestamptz not null default now()
);

drop trigger if exists rael_rights_touch on rael_rights_records;
create trigger rael_rights_touch before update on rael_rights_records
  for each row execute function rael_touch_updated_at();

commit;

-- ========================================================
-- 0004_audience_interaction.sql
-- ========================================================
-- RAE LINK · 0004 · Views, reactions, comments, reports, notifications
-- Workroom: WR-RAELINK-001
--
-- PRIVACY: view events store coarse geography (country) and a rotating session
-- key only. No IP address, no precise location, no cross-site identifier.

begin;

create table if not exists rael_view_events (
  id               bigserial primary key,
  asset_id         uuid not null references rael_media_assets(id) on delete cascade,
  channel_id       uuid not null references rael_channels(id) on delete cascade,
  viewer_user_id   uuid references auth.users(id) on delete set null,
  session_key      text not null,
  watched_seconds  integer not null default 0 check (watched_seconds >= 0),
  completion_bp    integer not null default 0 check (completion_bp between 0 and 10000),
  device_class     text check (device_class in ('mobile','tablet','desktop','tv','unknown')),
  country_code     text check (country_code is null or country_code ~ '^[A-Z]{2}$'),
  is_monetizable   boolean not null default true,
  occurred_at      timestamptz not null default now()
);

create index if not exists rael_view_events_asset_idx on rael_view_events(asset_id, occurred_at desc);
create index if not exists rael_view_events_channel_idx on rael_view_events(channel_id, occurred_at desc);

-- Aggregate rollup so analytics never needs to read raw viewer rows.
create table if not exists rael_view_rollup_daily (
  asset_id        uuid not null references rael_media_assets(id) on delete cascade,
  day             date not null,
  country_code    text not null default 'ZZ',
  views           bigint not null default 0,
  watched_seconds bigint not null default 0,
  unique_sessions bigint not null default 0,
  primary key (asset_id, day, country_code)
);

create table if not exists rael_reactions (
  asset_id      uuid not null references rael_media_assets(id) on delete cascade,
  user_id       uuid not null references auth.users(id) on delete cascade,
  reaction_kind text not null default 'LIKE'
                check (reaction_kind in ('LIKE','APPRECIATE','LEARNED','MOVED','QUESTION')),
  created_at    timestamptz not null default now(),
  primary key (asset_id, user_id, reaction_kind)
);

create table if not exists rael_comments (
  id               uuid primary key default gen_random_uuid(),
  asset_id         uuid not null references rael_media_assets(id) on delete cascade,
  author_user_id   uuid not null references auth.users(id) on delete cascade,
  parent_id        uuid references rael_comments(id) on delete cascade,
  body             text not null check (length(btrim(body)) between 1 and 4000),
  moderation_state text not null default 'VISIBLE'
                   check (moderation_state in ('VISIBLE','HELD','HIDDEN','REMOVED')),
  edited_at        timestamptz,
  created_at       timestamptz not null default now()
);

create index if not exists rael_comments_asset_idx on rael_comments(asset_id, created_at desc)
  where moderation_state = 'VISIBLE';

create table if not exists rael_reports (
  id             uuid primary key default gen_random_uuid(),
  report_code    text not null unique,
  target_kind    text not null check (target_kind in ('ASSET','COMMENT','CHANNEL','PROFILE')),
  target_ref     uuid not null,
  reporter_user_id uuid references auth.users(id) on delete set null,
  reason_code    text not null,
  statement      text,
  report_state   text not null default 'RECEIVED'
                 check (report_state in ('RECEIVED','UNDER_REVIEW','ACTIONED','REJECTED')),
  created_at     timestamptz not null default now()
);

create table if not exists rael_notifications (
  id            uuid primary key default gen_random_uuid(),
  user_id       uuid not null references auth.users(id) on delete cascade,
  topic         text not null,
  title         text not null,
  body          text,
  link_ref      text,
  read_at       timestamptz,
  created_at    timestamptz not null default now()
);

create index if not exists rael_notifications_user_idx on rael_notifications(user_id, created_at desc)
  where read_at is null;

-- Abuse and rate limiting. Counters are per actor and per action window.
create table if not exists rael_rate_counters (
  actor_key   text not null,
  action_key  text not null,
  window_start timestamptz not null,
  hits        integer not null default 0,
  primary key (actor_key, action_key, window_start)
);

commit;

-- ========================================================
-- 0005_monetization_ledger.sql
-- ========================================================
-- RAE LINK · 0005 · Revenue lanes, split policy, ledger, payouts
-- Workroom: WR-RAELINK-001
--
-- RULE: no opaque "net proceeds". Every revenue event carries, and every
-- statement exposes: gross revenue, processor fees, refunds, chargebacks, tax
-- state, platform share, creator/beneficiary share, net payable, payment date
-- and payment evidence. Money is stored as integer minor units (cents) with an
-- explicit currency. No floating point money anywhere in this schema.

begin;

do $$ begin
  create type rael_tax_state as enum (
    'NOT_APPLICABLE',
    'PLATFORM_REMITTED',
    'CREATOR_RESPONSIBLE',
    'UNRESOLVED'
  );
exception when duplicate_object then null; end $$;

do $$ begin
  create type rael_party_kind as enum ('PLATFORM','CREATOR','BENEFICIARY','PARTNER','REFERRER');
exception when duplicate_object then null; end $$;

-- Lane catalogue. Adding a lane is data, not a schema change.
create table if not exists rael_revenue_lanes (
  lane_code                text primary key,
  display_name             text not null,
  description              text,
  default_platform_share_bp integer not null check (default_platform_share_bp between 0 and 10000),
  is_pooled                boolean not null default false,
  requires_beneficiary     boolean not null default false,
  requires_disclosure      boolean not null default false,
  lane_state               text not null default 'ACTIVE'
                           check (lane_state in ('DRAFT','ACTIVE','SUSPENDED','RETIRED'))
);

insert into rael_revenue_lanes
  (lane_code, display_name, default_platform_share_bp, is_pooled, requires_beneficiary, requires_disclosure, description)
values
  ('ADVERTISING',          'Advertising and sponsorship', 4500, true,  false, true,
   'Pooled advertising and sponsorship revenue allocated by eligible watch time.'),
  ('PLATFORM_SUBSCRIPTION','RAE Link subscription',       4500, true,  false, false,
   'Pooled subscription revenue allocated by eligible watch time across subscribed viewers.'),
  ('CREATOR_SUBSCRIPTION', 'Creator subscription',        1500, false, false, false,
   'Direct viewer subscription to one channel.'),
  ('TIP',                  'Tips and support',            1000, false, false, false,
   'One-time viewer support with no promised deliverable.'),
  ('ONE_TIME_MEDIA',       'Paid media purchase',         2000, false, false, false,
   'Single purchase of one media item with continuing re-access.'),
  ('EDF_PRODUCT',          'EDF and product sale',        2000, false, false, false,
   'Sale of an EDF or linked store product with a digital product passport.'),
  ('LICENSING',            'Licensing',                   2500, false, false, true,
   'Third-party licensed use of creator media under recorded terms.'),
  ('COMMISSION',           'Commissioned production',     3000, false, false, true,
   'Commissioned work produced for a named client.'),
  ('AFFILIATE',            'Affiliate and referral',      5000, false, false, true,
   'Referral revenue. Disclosure to the viewer is mandatory before the link is shown.'),
  ('FAMILY_PARTNERSHIP',   'Family Story Partnership',    1000, false, true,  true,
   'GiveForward Studio lane. Beneficiary share is explicit and declared before publication.')
on conflict (lane_code) do nothing;

-- A split policy must total exactly 100%. It is versioned by effective window so
-- a historical payout can always be re-derived from the policy that applied then.
create table if not exists rael_split_policies (
  id                        uuid primary key default gen_random_uuid(),
  policy_code               text not null unique,
  scope_kind                text not null check (scope_kind in ('LANE','CHANNEL','ASSET','PARTNERSHIP')),
  scope_ref                 text not null,
  lane_code                 text references rael_revenue_lanes(lane_code),
  platform_share_bp         integer not null check (platform_share_bp between 0 and 10000),
  creator_share_bp          integer not null check (creator_share_bp between 0 and 10000),
  beneficiary_share_bp      integer not null default 0 check (beneficiary_share_bp between 0 and 10000),
  partner_share_bp          integer not null default 0 check (partner_share_bp between 0 and 10000),
  beneficiary_ref           text,
  declared_at               timestamptz not null default now(),
  declared_before_publication boolean not null default false,
  effective_from            timestamptz not null default now(),
  effective_to              timestamptz,
  evidence                  jsonb not null default '{}'::jsonb,
  policy_state              text not null default 'ACTIVE'
                            check (policy_state in ('DRAFT','ACTIVE','SUPERSEDED','VOID')),
  constraint rael_split_totals_100
    check (platform_share_bp + creator_share_bp + beneficiary_share_bp + partner_share_bp = 10000),
  constraint rael_split_beneficiary_named
    check (beneficiary_share_bp = 0 or beneficiary_ref is not null)
);

create index if not exists rael_split_scope_idx on rael_split_policies(scope_kind, scope_ref, effective_from desc);

create table if not exists rael_revenue_events (
  id                   uuid primary key default gen_random_uuid(),
  event_code           text not null unique,
  lane_code            text not null references rael_revenue_lanes(lane_code),
  channel_id           uuid references rael_channels(id) on delete set null,
  asset_id             uuid references rael_media_assets(id) on delete set null,
  currency             text not null default 'USD' check (currency ~ '^[A-Z]{3}$'),
  gross_minor          bigint not null check (gross_minor >= 0),
  processor_fee_minor  bigint not null default 0 check (processor_fee_minor >= 0),
  refund_minor         bigint not null default 0 check (refund_minor >= 0),
  chargeback_minor     bigint not null default 0 check (chargeback_minor >= 0),
  tax_state            rael_tax_state not null default 'UNRESOLVED',
  tax_minor            bigint not null default 0 check (tax_minor >= 0),
  tax_remitted_by      text check (tax_remitted_by in ('PLATFORM','CREATOR','PROCESSOR','NONE')),
  processor            text,
  processor_reference  text,
  external_order_ref   text,
  occurred_at          timestamptz not null default now(),
  settled_at           timestamptz,
  event_state          text not null default 'RECORDED'
                       check (event_state in ('RECORDED','SETTLED','REVERSED','HELD','VOID')),
  source_evidence      jsonb not null default '{}'::jsonb,
  created_at           timestamptz not null default now(),
  -- Deductions can never exceed what came in.
  constraint rael_revenue_deductions_bounded
    check (processor_fee_minor + refund_minor + chargeback_minor + tax_minor <= gross_minor)
);

create index if not exists rael_revenue_channel_idx on rael_revenue_events(channel_id, occurred_at desc);
create index if not exists rael_revenue_lane_idx on rael_revenue_events(lane_code, occurred_at desc);

-- One row per party per revenue event. Sum of amount_minor for an event equals
-- the distributable base exactly; rounding remainder is assigned, never dropped.
create table if not exists rael_ledger_entries (
  id                uuid primary key default gen_random_uuid(),
  revenue_event_id  uuid not null references rael_revenue_events(id) on delete cascade,
  split_policy_id   uuid references rael_split_policies(id),
  party_kind        rael_party_kind not null,
  party_ref         text not null,
  currency          text not null default 'USD' check (currency ~ '^[A-Z]{3}$'),
  base_minor        bigint not null check (base_minor >= 0),
  share_bp          integer not null check (share_bp between 0 and 10000),
  amount_minor      bigint not null check (amount_minor >= 0),
  rounding_minor    bigint not null default 0,
  entry_state       text not null default 'PENDING'
                    check (entry_state in ('PENDING','PAYABLE','HELD','PAID','REVERSED')),
  hold_reason       text,
  created_at        timestamptz not null default now(),
  unique (revenue_event_id, party_kind, party_ref)
);

create index if not exists rael_ledger_party_idx on rael_ledger_entries(party_kind, party_ref, entry_state);

create table if not exists rael_payouts (
  id                  uuid primary key default gen_random_uuid(),
  payout_code         text not null unique,
  party_kind          rael_party_kind not null,
  party_ref           text not null,
  currency            text not null default 'USD' check (currency ~ '^[A-Z]{3}$'),
  period_start        date not null,
  period_end          date not null,
  gross_minor         bigint not null default 0,
  processor_fee_minor bigint not null default 0,
  refund_minor        bigint not null default 0,
  chargeback_minor    bigint not null default 0,
  tax_minor           bigint not null default 0,
  platform_share_minor bigint not null default 0,
  party_share_minor   bigint not null default 0,
  adjustment_minor    bigint not null default 0,
  net_payable_minor   bigint not null default 0,
  payout_state        text not null default 'PENDING_EVIDENCE'
                      check (payout_state in
                        ('PENDING_EVIDENCE','HELD_TAX_UNRESOLVED','HELD_IDENTITY','HELD_RIGHTS',
                         'HELD_BELOW_MINIMUM','PAYABLE','SENT','PAID','FAILED','REVERSED')),
  hold_reason         text,
  payment_date        date,
  payment_processor   text,
  payment_reference   text,
  payment_evidence    jsonb not null default '{}'::jsonb,
  created_at          timestamptz not null default now(),
  constraint rael_payout_period_order check (period_end >= period_start),
  -- A payout is never marked PAID without a date, a reference and evidence.
  constraint rael_payout_paid_needs_evidence check (
    payout_state <> 'PAID' or (
      payment_date is not null
      and payment_reference is not null
      and payment_evidence <> '{}'::jsonb
    )
  )
);

create index if not exists rael_payouts_party_idx on rael_payouts(party_kind, party_ref, period_end desc);

create table if not exists rael_payout_lines (
  payout_id       uuid not null references rael_payouts(id) on delete cascade,
  ledger_entry_id uuid not null references rael_ledger_entries(id) on delete restrict,
  amount_minor    bigint not null,
  primary key (payout_id, ledger_entry_id)
);

-- Adjustments are visible, reasoned and attributable. They are never folded
-- silently into a net figure.
create table if not exists rael_adjustments (
  id            uuid primary key default gen_random_uuid(),
  payout_id     uuid references rael_payouts(id) on delete set null,
  party_kind    rael_party_kind not null,
  party_ref     text not null,
  amount_minor  bigint not null,
  reason_code   text not null,
  reason_note   text not null,
  applied_by    uuid references auth.users(id),
  evidence      jsonb not null default '{}'::jsonb,
  created_at    timestamptz not null default now()
);

commit;

-- ========================================================
-- 0006_access_entitlements.sql
-- ========================================================
-- RAE LINK · 0006 · Subscriptions, purchases, entitlements, store linking
-- Workroom: WR-RAELINK-001
--
-- RULE: a viewer keeps re-access to what they paid for, and a creator keeps
-- re-access to their own content and records. Ending a subscription ends future
-- access to subscription-only material; it never deletes a purchased
-- entitlement and never erases a creator's own archive.

begin;

create table if not exists rael_subscription_plans (
  id                 uuid primary key default gen_random_uuid(),
  plan_code          text not null unique,
  plan_kind          text not null check (plan_kind in ('PLATFORM','CHANNEL')),
  channel_id         uuid references rael_channels(id) on delete cascade,
  display_name       text not null,
  price_minor        bigint not null check (price_minor >= 0),
  currency           text not null default 'USD' check (currency ~ '^[A-Z]{3}$'),
  billing_interval   text not null default 'MONTH' check (billing_interval in ('MONTH','YEAR')),
  benefits           text[] not null default '{}',
  processor          text,
  processor_plan_ref text,
  plan_state         text not null default 'DRAFT'
                     check (plan_state in ('DRAFT','ACTIVE','CLOSED')),
  created_at         timestamptz not null default now(),
  constraint rael_plan_channel_scope
    check ((plan_kind = 'CHANNEL' and channel_id is not null)
        or (plan_kind = 'PLATFORM' and channel_id is null))
);

create table if not exists rael_subscriptions (
  id                 uuid primary key default gen_random_uuid(),
  plan_id            uuid not null references rael_subscription_plans(id) on delete restrict,
  subscriber_user_id uuid not null references auth.users(id) on delete cascade,
  started_at         timestamptz not null default now(),
  current_period_end timestamptz,
  cancelled_at       timestamptz,
  ended_at           timestamptz,
  subscription_state text not null default 'ACTIVE'
                     check (subscription_state in ('TRIAL','ACTIVE','PAST_DUE','CANCELLED','ENDED')),
  processor          text,
  processor_reference text,
  created_at         timestamptz not null default now()
);

create index if not exists rael_subscriptions_user_idx
  on rael_subscriptions(subscriber_user_id, subscription_state);

create table if not exists rael_purchases (
  id                 uuid primary key default gen_random_uuid(),
  purchase_code      text not null unique,
  buyer_user_id      uuid not null references auth.users(id) on delete restrict,
  asset_id           uuid references rael_media_assets(id) on delete set null,
  -- Soft links to the existing THYLORA store, EDF and passport registries.
  product_ref        text,
  passport_ref       text,
  external_order_ref text,
  price_minor        bigint not null check (price_minor >= 0),
  currency           text not null default 'USD' check (currency ~ '^[A-Z]{3}$'),
  processor          text,
  processor_reference text,
  revenue_event_id   uuid references rael_revenue_events(id) on delete set null,
  purchase_state     text not null default 'PENDING'
                     check (purchase_state in ('PENDING','CONFIRMED','REFUNDED','CHARGEBACK','VOID')),
  purchased_at       timestamptz not null default now()
);

-- The durable re-access record. Entitlements survive subscription cancellation
-- when their grant basis was a purchase.
create table if not exists rael_entitlements (
  id               uuid primary key default gen_random_uuid(),
  user_id          uuid not null references auth.users(id) on delete cascade,
  asset_id         uuid references rael_media_assets(id) on delete cascade,
  channel_id       uuid references rael_channels(id) on delete cascade,
  product_ref      text,
  grant_basis      text not null check (grant_basis in
                     ('PURCHASE','SUBSCRIPTION','CREATOR_OWNERSHIP','GIFT','PARTNERSHIP','CHAIRMAN_GRANT')),
  purchase_id      uuid references rael_purchases(id) on delete set null,
  subscription_id  uuid references rael_subscriptions(id) on delete set null,
  is_perpetual     boolean not null default false,
  granted_at       timestamptz not null default now(),
  expires_at       timestamptz,
  revoked_at       timestamptz,
  revocation_reason text,
  constraint rael_entitlement_target
    check (asset_id is not null or channel_id is not null or product_ref is not null),
  -- A purchase-based or ownership-based entitlement is perpetual and cannot be
  -- given an expiry at grant time.
  constraint rael_entitlement_purchase_perpetual
    check (grant_basis not in ('PURCHASE','CREATOR_OWNERSHIP') or (is_perpetual = true and expires_at is null))
);

create index if not exists rael_entitlements_user_idx on rael_entitlements(user_id)
  where revoked_at is null;

create table if not exists rael_asset_products (
  asset_id    uuid not null references rael_media_assets(id) on delete cascade,
  product_ref text not null,
  link_kind   text not null default 'LINKED_PRODUCT'
              check (link_kind in ('LINKED_PRODUCT','PAID_UNLOCK','BUNDLE','MERCH','EDF_EDITION')),
  passport_ref text,
  disclosure   text,
  created_at  timestamptz not null default now(),
  primary key (asset_id, product_ref)
);

commit;

-- ========================================================
-- 0007_family_partnership.sql
-- ========================================================
-- RAE LINK · 0007 · Family Story Partnership / GiveForward Studio
-- Workroom: WR-RAELINK-001
--
-- SAFEGUARDS ENFORCED IN SCHEMA:
--   1. Participation is voluntary and the storytelling mode is the family's choice.
--   2. Minimum necessary information. No medical field exists here.
--   3. Children require guardian authority (inherited from rael_consents).
--   4. Beneficiary percentage is explicit and must be declared BEFORE publication.
--   5. No hidden percentage: the declared share is published with the story.

begin;

create table if not exists rael_family_partnerships (
  id                    uuid primary key default gen_random_uuid(),
  partnership_code      text not null unique,
  family_label          text not null,
  -- Soft link to the existing family_story_archives record, if one exists.
  story_archive_ref     text,
  channel_id            uuid references rael_channels(id) on delete set null,
  consent_id            uuid not null references rael_consents(id) on delete restrict,
  storytelling_mode     rael_storytelling_mode not null default 'PRIVATE',
  beneficiary_ref       text not null,
  beneficiary_share_bp  integer not null check (beneficiary_share_bp between 1 and 10000),
  split_policy_id       uuid references rael_split_policies(id),
  purpose_statement     text not null,
  declared_at           timestamptz not null default now(),
  published_at          timestamptz,
  withdrawn_at          timestamptz,
  partnership_state     text not null default 'DECLARED'
                        check (partnership_state in
                          ('DECLARED','ACTIVE','PAUSED','WITHDRAWN','COMPLETED')),
  evidence              jsonb not null default '{}'::jsonb,
  -- The share must exist before anything is published under it.
  constraint rael_partnership_declared_before_publication
    check (published_at is null or declared_at <= published_at)
);

create table if not exists rael_partnership_assets (
  partnership_id uuid not null references rael_family_partnerships(id) on delete cascade,
  asset_id       uuid not null references rael_media_assets(id) on delete cascade,
  attached_at    timestamptz not null default now(),
  primary key (partnership_id, asset_id)
);

-- Explicit, reviewable list of what a partnership may never require. Stored as
-- data so the rule is visible in the product, not only in a document.
create table if not exists rael_partnership_prohibitions (
  code        text primary key,
  statement   text not null
);

insert into rael_partnership_prohibitions (code, statement) values
  ('NO_MEDICAL_DISCLOSURE',   'A family is never required to disclose a diagnosis, condition, prognosis, treatment or medical record to participate.'),
  ('NO_ILLNESS_EXPLOITATION', 'Illness, grief or hardship is never used as a promotional hook, thumbnail device or engagement tactic.'),
  ('NO_SENSATIONALISM',       'Story presentation must not dramatize suffering beyond what the family agreed to tell.'),
  ('NO_FORCED_PUBLICITY',     'A family may participate privately, pseudonymously, in limited form, or publicly, and may change mode going forward.'),
  ('NO_DIAGNOSIS',            'RAE Link does not diagnose, assess, predict or advise on any medical matter.'),
  ('NO_PERSUASION',           'No political, religious or ideological persuasion may be attached as a condition of help.'),
  ('NO_HIDDEN_PERCENTAGE',    'The beneficiary percentage is declared before publication and shown with the story and in every statement.'),
  ('NO_GUARDIAN_BYPASS',      'A child participant requires recorded guardian authority. There is no exception path.')
on conflict (code) do nothing;

-- A partnership cannot be published while its beneficiary share is undeclared or
-- its consent has been revoked.
create or replace function rael_guard_partnership_publication() returns trigger
language plpgsql as $$
declare revoked timestamptz;
begin
  if new.published_at is not null then
    select revoked_at into revoked from rael_consents where id = new.consent_id;
    if revoked is not null then
      raise exception 'RAE LINK: consent % is revoked; partnership cannot be published', new.consent_id;
    end if;
    if new.beneficiary_share_bp is null or new.beneficiary_share_bp < 1 then
      raise exception 'RAE LINK: beneficiary share must be declared before publication';
    end if;
  end if;
  return new;
end $$;

drop trigger if exists rael_partnership_publication_guard on rael_family_partnerships;
create trigger rael_partnership_publication_guard
  before insert or update on rael_family_partnerships
  for each row execute function rael_guard_partnership_publication();

commit;

-- ========================================================
-- 0008_rls_policies.sql
-- ========================================================
-- RAE LINK · 0008 · Row level security
-- Workroom: WR-RAELINK-001
-- ACCESS != AUTHORITY. A signed-in viewer can read published, permitted media
-- and their own records. Creator staff read their own channel. Ledger and payout
-- rows are readable only by the party they belong to. Writes that need custody
-- (views, publication, settlement) go through security-definer functions in 0009
-- rather than direct table grants.

begin;

create or replace function rael_is_channel_member(p_channel_id uuid, p_roles rael_channel_role[])
returns boolean language sql stable security definer set search_path = public as $$
  select exists (
    select 1 from rael_channels c
    where c.id = p_channel_id and c.owner_user_id = auth.uid()
  ) or exists (
    select 1 from rael_channel_members m
    where m.channel_id = p_channel_id
      and m.user_id = auth.uid()
      and m.member_state = 'ACTIVE'
      and m.member_role = any(p_roles)
  );
$$;

create or replace function rael_can_read_asset(p_asset_id uuid)
returns boolean language sql stable security definer set search_path = public as $$
  select exists (
    select 1 from rael_media_assets a
    where a.id = p_asset_id
      and (
        (a.pipeline_state = 'PUBLISHED' and a.visibility_state in ('PUBLIC','UNLISTED'))
        or rael_is_channel_member(a.channel_id, array['OWNER','MANAGER','EDITOR','UPLOADER','ANALYST','VIEWER']::rael_channel_role[])
        or exists (
          select 1 from rael_entitlements e
          where e.user_id = auth.uid()
            and e.revoked_at is null
            and (e.expires_at is null or e.expires_at > now())
            and (e.asset_id = a.id or e.channel_id = a.channel_id)
        )
        or (a.visibility_state = 'FOLLOWERS' and a.pipeline_state = 'PUBLISHED' and exists (
          select 1 from rael_follows f
          where f.channel_id = a.channel_id and f.follower_user_id = auth.uid() and f.follow_state = 'ACTIVE'
        ))
        or (a.visibility_state = 'SUBSCRIBERS' and a.pipeline_state = 'PUBLISHED' and exists (
          select 1 from rael_subscriptions s
          join rael_subscription_plans p on p.id = s.plan_id
          where s.subscriber_user_id = auth.uid()
            and s.subscription_state in ('TRIAL','ACTIVE')
            and (p.plan_kind = 'PLATFORM' or p.channel_id = a.channel_id)
        ))
      )
  );
$$;

do $$
declare t text;
begin
  foreach t in array array[
    'rael_profiles','rael_channels','rael_channel_members','rael_follows',
    'rael_media_assets','rael_upload_sessions','rael_pipeline_events','rael_media_renditions',
    'rael_media_captions','rael_accessibility_waivers','rael_scan_results','rael_moderation_reviews',
    'rael_rights_records','rael_provenance_events','rael_consents','rael_asset_consents',
    'rael_takedown_requests','rael_appeals','rael_view_events','rael_view_rollup_daily',
    'rael_reactions','rael_comments','rael_reports','rael_notifications','rael_rate_counters',
    'rael_revenue_lanes','rael_split_policies','rael_revenue_events','rael_ledger_entries',
    'rael_payouts','rael_payout_lines','rael_adjustments','rael_subscription_plans',
    'rael_subscriptions','rael_purchases','rael_entitlements','rael_asset_products',
    'rael_family_partnerships','rael_partnership_assets','rael_partnership_prohibitions'
  ] loop
    execute format('alter table %I enable row level security', t);
  end loop;
end $$;

-- Public read surfaces --------------------------------------------------------
drop policy if exists rael_profiles_public_read on rael_profiles;
create policy rael_profiles_public_read on rael_profiles
  for select using (profile_state = 'ACTIVE' or user_id = auth.uid());

drop policy if exists rael_profiles_self_write on rael_profiles;
create policy rael_profiles_self_write on rael_profiles
  for all using (user_id = auth.uid()) with check (user_id = auth.uid());

drop policy if exists rael_channels_public_read on rael_channels;
create policy rael_channels_public_read on rael_channels
  for select using (
    channel_state = 'ACTIVE'
    or rael_is_channel_member(id, array['OWNER','MANAGER','EDITOR','UPLOADER','ANALYST','VIEWER']::rael_channel_role[])
  );

drop policy if exists rael_channels_owner_write on rael_channels;
create policy rael_channels_owner_write on rael_channels
  for all using (owner_user_id = auth.uid()) with check (owner_user_id = auth.uid());

drop policy if exists rael_lanes_read on rael_revenue_lanes;
create policy rael_lanes_read on rael_revenue_lanes for select using (true);

drop policy if exists rael_prohibitions_read on rael_partnership_prohibitions;
create policy rael_prohibitions_read on rael_partnership_prohibitions for select using (true);

-- Media -----------------------------------------------------------------------
drop policy if exists rael_assets_read on rael_media_assets;
create policy rael_assets_read on rael_media_assets
  for select using (rael_can_read_asset(id));

drop policy if exists rael_assets_creator_write on rael_media_assets;
create policy rael_assets_creator_write on rael_media_assets
  for all using (
    rael_is_channel_member(channel_id, array['OWNER','MANAGER','EDITOR','UPLOADER']::rael_channel_role[])
  ) with check (
    rael_is_channel_member(channel_id, array['OWNER','MANAGER','EDITOR','UPLOADER']::rael_channel_role[])
  );

do $$
declare t text;
begin
  foreach t in array array[
    'rael_media_renditions','rael_media_captions','rael_pipeline_events',
    'rael_scan_results','rael_moderation_reviews','rael_rights_records',
    'rael_provenance_events','rael_upload_sessions','rael_accessibility_waivers'
  ] loop
    execute format('drop policy if exists %I on %I', t || '_asset_scope', t);
    execute format(
      'create policy %I on %I for select using (rael_can_read_asset(asset_id))',
      t || '_asset_scope', t);
  end loop;
end $$;

drop policy if exists rael_rights_creator_write on rael_rights_records;
create policy rael_rights_creator_write on rael_rights_records
  for all using (exists (
    select 1 from rael_media_assets a where a.id = asset_id
      and rael_is_channel_member(a.channel_id, array['OWNER','MANAGER','EDITOR']::rael_channel_role[])
  )) with check (exists (
    select 1 from rael_media_assets a where a.id = asset_id
      and rael_is_channel_member(a.channel_id, array['OWNER','MANAGER','EDITOR']::rael_channel_role[])
  ));

-- Audience --------------------------------------------------------------------
drop policy if exists rael_follows_self on rael_follows;
create policy rael_follows_self on rael_follows
  for all using (follower_user_id = auth.uid()) with check (follower_user_id = auth.uid());

drop policy if exists rael_comments_read on rael_comments;
create policy rael_comments_read on rael_comments
  for select using (moderation_state = 'VISIBLE' or author_user_id = auth.uid());

drop policy if exists rael_comments_author_write on rael_comments;
create policy rael_comments_author_write on rael_comments
  for insert with check (author_user_id = auth.uid() and rael_can_read_asset(asset_id));

drop policy if exists rael_comments_author_edit on rael_comments;
create policy rael_comments_author_edit on rael_comments
  for update using (author_user_id = auth.uid()) with check (author_user_id = auth.uid());

drop policy if exists rael_reactions_self on rael_reactions;
create policy rael_reactions_self on rael_reactions
  for all using (user_id = auth.uid()) with check (user_id = auth.uid() and rael_can_read_asset(asset_id));

drop policy if exists rael_reports_author on rael_reports;
create policy rael_reports_author on rael_reports
  for insert with check (reporter_user_id = auth.uid());

drop policy if exists rael_reports_read_own on rael_reports;
create policy rael_reports_read_own on rael_reports
  for select using (reporter_user_id = auth.uid());

drop policy if exists rael_notifications_own on rael_notifications;
create policy rael_notifications_own on rael_notifications
  for all using (user_id = auth.uid()) with check (user_id = auth.uid());

-- Money: a party sees its own money and nobody else's -------------------------
drop policy if exists rael_ledger_party_read on rael_ledger_entries;
create policy rael_ledger_party_read on rael_ledger_entries
  for select using (
    (party_kind = 'CREATOR' and exists (
      select 1 from rael_channels c
      where c.id::text = party_ref
        and rael_is_channel_member(c.id, array['OWNER','MANAGER','ANALYST']::rael_channel_role[])
    ))
    or (party_kind = 'BENEFICIARY' and exists (
      select 1 from rael_family_partnerships p
      join rael_consents k on k.id = p.consent_id
      where p.beneficiary_ref = party_ref
        and (k.subject_user_id = auth.uid() or k.guardian_user_id = auth.uid())
    ))
  );

drop policy if exists rael_revenue_events_read on rael_revenue_events;
create policy rael_revenue_events_read on rael_revenue_events
  for select using (
    channel_id is not null and
    rael_is_channel_member(channel_id, array['OWNER','MANAGER','ANALYST']::rael_channel_role[])
  );

drop policy if exists rael_payouts_party_read on rael_payouts;
create policy rael_payouts_party_read on rael_payouts
  for select using (
    (party_kind = 'CREATOR' and exists (
      select 1 from rael_channels c
      where c.id::text = party_ref
        and rael_is_channel_member(c.id, array['OWNER','MANAGER','ANALYST']::rael_channel_role[])
    ))
    or (party_kind = 'BENEFICIARY' and exists (
      select 1 from rael_family_partnerships p
      join rael_consents k on k.id = p.consent_id
      where p.beneficiary_ref = party_ref
        and (k.subject_user_id = auth.uid() or k.guardian_user_id = auth.uid())
    ))
  );

drop policy if exists rael_split_policies_read on rael_split_policies;
create policy rael_split_policies_read on rael_split_policies
  for select using (true);  -- split terms are never hidden from the people they bind

drop policy if exists rael_adjustments_party_read on rael_adjustments;
create policy rael_adjustments_party_read on rael_adjustments
  for select using (
    party_kind = 'CREATOR' and exists (
      select 1 from rael_channels c
      where c.id::text = party_ref
        and rael_is_channel_member(c.id, array['OWNER','MANAGER','ANALYST']::rael_channel_role[])
    )
  );

-- Access records --------------------------------------------------------------
drop policy if exists rael_entitlements_own on rael_entitlements;
create policy rael_entitlements_own on rael_entitlements
  for select using (user_id = auth.uid());

drop policy if exists rael_purchases_own on rael_purchases;
create policy rael_purchases_own on rael_purchases
  for select using (buyer_user_id = auth.uid());

drop policy if exists rael_subscriptions_own on rael_subscriptions;
create policy rael_subscriptions_own on rael_subscriptions
  for select using (subscriber_user_id = auth.uid());

drop policy if exists rael_plans_read on rael_subscription_plans;
create policy rael_plans_read on rael_subscription_plans
  for select using (plan_state = 'ACTIVE' or (channel_id is not null and
    rael_is_channel_member(channel_id, array['OWNER','MANAGER']::rael_channel_role[])));

drop policy if exists rael_asset_products_read on rael_asset_products;
create policy rael_asset_products_read on rael_asset_products
  for select using (rael_can_read_asset(asset_id));

-- Consent and partnership: the family, its guardian and nobody else -----------
drop policy if exists rael_consents_subject_read on rael_consents;
create policy rael_consents_subject_read on rael_consents
  for select using (subject_user_id = auth.uid() or guardian_user_id = auth.uid());

drop policy if exists rael_partnership_read on rael_family_partnerships;
create policy rael_partnership_read on rael_family_partnerships
  for select using (
    partnership_state in ('ACTIVE','COMPLETED') and published_at is not null
    or exists (
      select 1 from rael_consents k where k.id = consent_id
        and (k.subject_user_id = auth.uid() or k.guardian_user_id = auth.uid())
    )
  );


-- Table privileges -----------------------------------------------------------
-- RLS only narrows what a role may already touch. Without an explicit grant the
-- client roles are denied at the table level and every policy above is dead
-- weight. Supabase projects usually carry blanket grants on the public schema,
-- but this migration does not assume that: it states the privileges it needs, so
-- the same schema behaves identically on any Postgres.
--
-- Read is granted broadly and constrained by policy. Write is granted ONLY where
-- a matching policy exists, and never on money, consent or audit tables — those
-- are written by security-definer functions under the service role.

do $$
declare t text;
begin
  -- Public-readable surfaces: anyone, including a signed-out viewer.
  foreach t in array array[
    'rael_profiles','rael_channels','rael_media_assets','rael_media_renditions',
    'rael_media_captions','rael_revenue_lanes','rael_split_policies',
    'rael_partnership_prohibitions','rael_subscription_plans','rael_asset_products',
    'rael_comments','rael_reactions','rael_follows','rael_family_partnerships'
  ] loop
    execute format('grant select on table %I to anon, authenticated', t);
  end loop;

  -- Member-only reads. Every one of these is row-restricted by policy above.
  foreach t in array array[
    'rael_channel_members','rael_upload_sessions','rael_pipeline_events',
    'rael_scan_results','rael_moderation_reviews','rael_rights_records',
    'rael_provenance_events','rael_consents','rael_asset_consents',
    'rael_reports','rael_appeals','rael_takedown_requests','rael_notifications',
    'rael_revenue_events','rael_ledger_entries','rael_payouts','rael_payout_lines',
    'rael_adjustments','rael_entitlements','rael_purchases','rael_subscriptions',
    'rael_partnership_assets','rael_accessibility_waivers','rael_view_rollup_daily'
  ] loop
    execute format('grant select on table %I to authenticated', t);
  end loop;

  -- Writes, only where a policy exists to constrain them.
  execute 'grant insert, update on table rael_profiles to authenticated';
  execute 'grant insert, update on table rael_channels to authenticated';
  execute 'grant insert, update, delete on table rael_follows to authenticated';
  execute 'grant insert, update, delete on table rael_reactions to authenticated';
  execute 'grant insert, update on table rael_comments to authenticated';
  execute 'grant insert on table rael_reports to authenticated';
  execute 'grant insert, update on table rael_media_assets to authenticated';
  execute 'grant insert, update on table rael_rights_records to authenticated';
  execute 'grant insert on table rael_provenance_events to authenticated';
  execute 'grant update on table rael_notifications to authenticated';
end $$;

-- Deliberately NOT granted to any client role: rael_view_events (written only by
-- rael_capture_view), rael_rate_counters (limits a client must not be able to
-- reset), rael_comment_moderation, and every money table's write side.

commit;

-- ========================================================
-- 0009_functions.sql
-- ========================================================
-- RAE LINK · 0009 · Governed functions (publish gate, settlement, statements)
-- Workroom: WR-RAELINK-001
--
-- These are the custody points. Publication, view capture and money settlement
-- happen here so the rule lives with the data instead of in a client that can be
-- replaced. rael_settle_revenue_event is the SQL twin of rae-link/lib/ledger.js;
-- both use the same distributable base and the same remainder rule, so a
-- statement rendered in the app equals the statement stored in the backend.

begin;

-- 1. PUBLISH GATE -------------------------------------------------------------
-- Returns every unmet prerequisite rather than a single pass/fail, so a creator
-- is never told only "not ready".
create or replace function rael_publish_gate(p_asset_id uuid)
returns jsonb language plpgsql stable security definer set search_path = public as $$
declare
  a           rael_media_assets%rowtype;
  blockers    jsonb := '[]'::jsonb;
  rights      rael_rights_records%rowtype;
  scan        rael_scan_results%rowtype;
  review      rael_moderation_reviews%rowtype;
  has_caption boolean;
  has_waiver  boolean;
  has_poster  boolean;
  has_ready_rendition boolean;
  partnership rael_family_partnerships%rowtype;
begin
  select * into a from rael_media_assets where id = p_asset_id;
  if not found then
    return jsonb_build_object('ready', false, 'blockers',
      jsonb_build_array(jsonb_build_object('code','ASSET_NOT_FOUND','detail','No such asset.')));
  end if;

  select * into rights from rael_rights_records
   where asset_id = p_asset_id and gate_state in ('PENDING','PASSED')
   order by created_at desc limit 1;
  if not found then
    blockers := blockers || jsonb_build_object('code','RIGHTS_MISSING',
      'detail','No rights record is attached to this media.','route','rights');
  elsif rights.gate_state <> 'PASSED' then
    blockers := blockers || jsonb_build_object('code','RIGHTS_NOT_PASSED',
      'detail','Rights gate is ' || rights.gate_state || '.','route','rights');
  elsif rights.term_end is not null and rights.term_end < current_date then
    blockers := blockers || jsonb_build_object('code','RIGHTS_EXPIRED',
      'detail','Licence term ended ' || rights.term_end || '.','route','rights');
  end if;

  select * into scan from rael_scan_results
   where asset_id = p_asset_id order by scanned_at desc limit 1;
  if not found then
    blockers := blockers || jsonb_build_object('code','VALIDATION_MISSING',
      'detail','File has not been scanned or validated.','route','validation');
  elsif scan.verdict <> 'CLEAN' then
    blockers := blockers || jsonb_build_object('code','VALIDATION_FAILED',
      'detail','Scanner verdict ' || scan.verdict || '.','route','validation');
  end if;

  if a.media_kind in ('VIDEO','AUDIO','LIVE') then
    select exists(select 1 from rael_media_renditions
      where asset_id = p_asset_id and rendition_state = 'READY') into has_ready_rendition;
    if not has_ready_rendition then
      blockers := blockers || jsonb_build_object('code','RENDITION_MISSING',
        'detail','No playable rendition is ready.','route','transcode');
    end if;

    select exists(select 1 from rael_media_captions
      where asset_id = p_asset_id and caption_state = 'READY') into has_caption;
    select exists(select 1 from rael_accessibility_waivers
      where asset_id = p_asset_id) into has_waiver;
    if not has_caption and not has_waiver then
      blockers := blockers || jsonb_build_object('code','CAPTIONS_MISSING',
        'detail','Timed media needs a ready caption track or a recorded accessibility waiver.',
        'route','accessibility');
    end if;
  end if;

  select exists(select 1 from rael_media_renditions
    where asset_id = p_asset_id and rendition_kind in ('POSTER','THUMBNAIL')
      and rendition_state = 'READY') into has_poster;
  if not has_poster and a.media_kind <> 'DOCUMENT' then
    blockers := blockers || jsonb_build_object('code','POSTER_MISSING',
      'detail','No poster or thumbnail is ready.','route','poster');
  end if;

  if a.title is null or length(btrim(a.title)) < 2 then
    blockers := blockers || jsonb_build_object('code','METADATA_INCOMPLETE',
      'detail','Title is required.','route','metadata');
  end if;

  select * into review from rael_moderation_reviews
   where asset_id = p_asset_id and review_stage = 'PRE_PUBLICATION'
   order by created_at desc limit 1;
  if not found then
    blockers := blockers || jsonb_build_object('code','MODERATION_MISSING',
      'detail','No pre-publication review recorded.','route','moderation');
  elsif review.verdict = 'BLOCKED' then
    blockers := blockers || jsonb_build_object('code','MODERATION_BLOCKED',
      'detail','Blocked: ' || coalesce(array_to_string(review.reasons, '; '),'no reason recorded'),
      'route','moderation');
  elsif review.verdict = 'PENDING' then
    blockers := blockers || jsonb_build_object('code','MODERATION_PENDING',
      'detail','Review has not returned a verdict.','route','moderation');
  end if;

  -- Family partnership: the beneficiary share must exist before publication.
  select p.* into partnership from rael_family_partnerships p
    join rael_partnership_assets pa on pa.partnership_id = p.id
   where pa.asset_id = p_asset_id limit 1;
  if found then
    if partnership.beneficiary_share_bp is null or partnership.beneficiary_share_bp < 1 then
      blockers := blockers || jsonb_build_object('code','BENEFICIARY_SHARE_UNDECLARED',
        'detail','Beneficiary percentage must be declared before publication.','route','partnership');
    end if;
    if exists (select 1 from rael_consents k
                where k.id = partnership.consent_id and k.revoked_at is not null) then
      blockers := blockers || jsonb_build_object('code','CONSENT_REVOKED',
        'detail','Family consent has been withdrawn.','route','partnership');
    end if;
  end if;

  return jsonb_build_object(
    'asset_id', p_asset_id,
    'pipeline_state', a.pipeline_state,
    'ready', jsonb_array_length(blockers) = 0,
    'blockers', blockers,
    'checked_at', now()
  );
end $$;

-- 2. PUBLISH ------------------------------------------------------------------
create or replace function rael_publish_asset(p_asset_id uuid, p_visibility rael_visibility default 'PUBLIC')
returns jsonb language plpgsql security definer set search_path = public as $$
declare gate jsonb; a rael_media_assets%rowtype;
begin
  select * into a from rael_media_assets where id = p_asset_id;
  if not found then raise exception 'RAE LINK: asset not found'; end if;
  if not rael_is_channel_member(a.channel_id, array['OWNER','MANAGER','EDITOR']::rael_channel_role[]) then
    raise exception 'RAE LINK: caller is not authorized to publish on this channel';
  end if;

  gate := rael_publish_gate(p_asset_id);
  if not (gate->>'ready')::boolean then
    return jsonb_build_object('published', false, 'gate', gate);
  end if;

  update rael_media_assets
     set pipeline_state = 'PUBLISHED',
         visibility_state = p_visibility,
         published_at = coalesce(published_at, now())
   where id = p_asset_id;

  insert into rael_pipeline_events(asset_id, from_state, to_state, actor_kind, actor_user_id, evidence, note)
  values (p_asset_id, a.pipeline_state, 'PUBLISHED', 'CREATOR', auth.uid(), gate, 'publish gate passed');

  -- The creator keeps perpetual re-access to their own work.
  insert into rael_entitlements(user_id, asset_id, grant_basis, is_perpetual)
  values (a.owner_user_id, p_asset_id, 'CREATOR_OWNERSHIP', true)
  on conflict do nothing;

  return jsonb_build_object('published', true, 'gate', gate);
end $$;

-- 3. VIEW CAPTURE -------------------------------------------------------------
create or replace function rael_capture_view(p_payload jsonb)
returns jsonb language plpgsql security definer set search_path = public as $$
declare
  v_asset uuid := (p_payload->>'asset_id')::uuid;
  v_channel uuid;
  v_seconds integer := greatest(0, coalesce((p_payload->>'watched_seconds')::integer, 0));
  v_completion integer := least(10000, greatest(0, coalesce((p_payload->>'completion_bp')::integer, 0)));
  v_country text := upper(nullif(p_payload->>'country_code',''));
  v_session text := coalesce(nullif(p_payload->>'session_key',''), 'anonymous');
begin
  select channel_id into v_channel from rael_media_assets
   where id = v_asset and pipeline_state = 'PUBLISHED';
  if v_channel is null then
    return jsonb_build_object('captured', false, 'reason', 'ASSET_NOT_PUBLISHED');
  end if;

  insert into rael_view_events(asset_id, channel_id, viewer_user_id, session_key,
                               watched_seconds, completion_bp, device_class, country_code)
  values (v_asset, v_channel, auth.uid(), left(v_session, 128), v_seconds, v_completion,
          nullif(p_payload->>'device_class',''),
          case when v_country ~ '^[A-Z]{2}$' then v_country else null end);

  insert into rael_view_rollup_daily(asset_id, day, country_code, views, watched_seconds, unique_sessions)
  values (v_asset, current_date, coalesce(nullif(v_country,''),'ZZ'), 1, v_seconds, 1)
  on conflict (asset_id, day, country_code) do update
    set views = rael_view_rollup_daily.views + 1,
        watched_seconds = rael_view_rollup_daily.watched_seconds + excluded.watched_seconds;

  return jsonb_build_object('captured', true);
end $$;

-- 4. SETTLEMENT ---------------------------------------------------------------
-- distributable base = gross - refunds - chargebacks - processor fees
--                      - tax when the platform or processor remits it.
-- Shares are floor(base * bp / 10000); the remainder is handed out one minor
-- unit at a time in beneficiary -> creator -> partner -> referrer -> platform
-- order so rounding never disappears and never favours the platform.
create or replace function rael_settle_revenue_event(p_event_id uuid)
returns jsonb language plpgsql security definer set search_path = public as $$
declare
  ev        rael_revenue_events%rowtype;
  pol       rael_split_policies%rowtype;
  base      bigint;
  tax_out   bigint;
  parties   text[] := array['BENEFICIARY','CREATOR','PARTNER','PLATFORM'];
  party     text;
  bp        integer;
  amt       bigint;
  allocated bigint := 0;
  remainder bigint;
  state     text;
  hold      text;
  result    jsonb := '[]'::jsonb;
  idx       integer;
  ref       text;
begin
  select * into ev from rael_revenue_events where id = p_event_id;
  if not found then raise exception 'RAE LINK: revenue event not found'; end if;

  select * into pol from rael_split_policies
   where policy_state = 'ACTIVE'
     and effective_from <= ev.occurred_at
     and (effective_to is null or effective_to > ev.occurred_at)
     and (
       (scope_kind = 'ASSET'   and scope_ref = ev.asset_id::text)
       or (scope_kind = 'CHANNEL' and scope_ref = ev.channel_id::text)
       or (scope_kind = 'LANE'    and scope_ref = ev.lane_code)
     )
   order by case scope_kind when 'ASSET' then 1 when 'CHANNEL' then 2 else 3 end,
            effective_from desc
   limit 1;

  if not found then
    return jsonb_build_object('settled', false, 'reason', 'NO_ACTIVE_SPLIT_POLICY',
      'detail','Declare a split policy before settling this lane.');
  end if;

  tax_out := case when ev.tax_remitted_by in ('PLATFORM','PROCESSOR') then ev.tax_minor else 0 end;
  base := greatest(0, ev.gross_minor - ev.refund_minor - ev.chargeback_minor
                      - ev.processor_fee_minor - tax_out);

  if ev.tax_state = 'UNRESOLVED' then
    state := 'HELD'; hold := 'TAX_STATE_UNRESOLVED';
  else
    state := 'PAYABLE'; hold := null;
  end if;

  -- Floor pass.
  foreach party in array parties loop
    bp := case party
            when 'BENEFICIARY' then pol.beneficiary_share_bp
            when 'CREATOR'     then pol.creator_share_bp
            when 'PARTNER'     then pol.partner_share_bp
            else pol.platform_share_bp end;
    if bp = 0 then continue; end if;
    amt := (base * bp) / 10000;
    allocated := allocated + amt;
    ref := case party
             when 'BENEFICIARY' then coalesce(pol.beneficiary_ref,'UNNAMED_BENEFICIARY')
             when 'CREATOR'     then coalesce(ev.channel_id::text,'UNASSIGNED_CHANNEL')
             when 'PARTNER'     then coalesce(pol.beneficiary_ref,'PARTNER')
             else 'THYLORA_PLATFORM' end;
    result := result || jsonb_build_object('party_kind', party, 'party_ref', ref,
                                           'share_bp', bp, 'amount_minor', amt);
  end loop;

  -- Remainder pass, in declared priority order.
  remainder := base - allocated;
  idx := 0;
  while remainder > 0 and jsonb_array_length(result) > 0 loop
    result := jsonb_set(result,
      array[idx::text, 'amount_minor'],
      to_jsonb(((result->idx->>'amount_minor')::bigint) + 1));
    result := jsonb_set(result, array[idx::text, 'rounding_minor'],
      to_jsonb(coalesce((result->idx->>'rounding_minor')::bigint, 0) + 1));
    remainder := remainder - 1;
    idx := (idx + 1) % jsonb_array_length(result);
  end loop;

  delete from rael_ledger_entries where revenue_event_id = p_event_id and entry_state <> 'PAID';

  insert into rael_ledger_entries(revenue_event_id, split_policy_id, party_kind, party_ref,
                                  currency, base_minor, share_bp, amount_minor, rounding_minor,
                                  entry_state, hold_reason)
  select p_event_id, pol.id, (e->>'party_kind')::rael_party_kind, e->>'party_ref',
         ev.currency, base, (e->>'share_bp')::integer, (e->>'amount_minor')::bigint,
         coalesce((e->>'rounding_minor')::bigint, 0), state, hold
    from jsonb_array_elements(result) e
  on conflict (revenue_event_id, party_kind, party_ref) do update
    set amount_minor = excluded.amount_minor,
        base_minor = excluded.base_minor,
        share_bp = excluded.share_bp,
        entry_state = excluded.entry_state,
        hold_reason = excluded.hold_reason;

  update rael_revenue_events
     set event_state = 'SETTLED', settled_at = now()
   where id = p_event_id;

  return jsonb_build_object(
    'settled', true,
    'event_code', ev.event_code,
    'currency', ev.currency,
    'gross_minor', ev.gross_minor,
    'processor_fee_minor', ev.processor_fee_minor,
    'refund_minor', ev.refund_minor,
    'chargeback_minor', ev.chargeback_minor,
    'tax_state', ev.tax_state,
    'tax_minor', ev.tax_minor,
    'tax_remitted_by', ev.tax_remitted_by,
    'distributable_base_minor', base,
    'entries', result,
    'entry_state', state,
    'hold_reason', hold,
    'policy_code', pol.policy_code
  );
end $$;

-- 5. CREATOR STATEMENT --------------------------------------------------------
-- Every field the directive requires, for one channel and one period.
create or replace function rael_creator_statement(
  p_channel_id uuid, p_from date, p_to date)
returns jsonb language plpgsql stable security definer set search_path = public as $$
declare out jsonb;
begin
  if not rael_is_channel_member(p_channel_id, array['OWNER','MANAGER','ANALYST']::rael_channel_role[]) then
    raise exception 'RAE LINK: caller is not authorized to read this channel statement';
  end if;

  select jsonb_build_object(
    'channel_id', p_channel_id,
    'period_start', p_from,
    'period_end', p_to,
    'lanes', coalesce(jsonb_agg(lane_row order by lane_row->>'lane_code'), '[]'::jsonb)
  ) into out
  from (
    select jsonb_build_object(
      'lane_code', e.lane_code,
      'currency', e.currency,
      'gross_minor', sum(e.gross_minor),
      'processor_fee_minor', sum(e.processor_fee_minor),
      'refund_minor', sum(e.refund_minor),
      'chargeback_minor', sum(e.chargeback_minor),
      'tax_minor', sum(e.tax_minor),
      'tax_states', jsonb_agg(distinct e.tax_state),
      'platform_share_minor', coalesce(sum(l.amount_minor) filter (where l.party_kind = 'PLATFORM'), 0),
      'creator_share_minor',  coalesce(sum(l.amount_minor) filter (where l.party_kind = 'CREATOR'), 0),
      'beneficiary_share_minor', coalesce(sum(l.amount_minor) filter (where l.party_kind = 'BENEFICIARY'), 0),
      'held_minor', coalesce(sum(l.amount_minor) filter (where l.entry_state = 'HELD'), 0),
      'net_payable_minor', coalesce(sum(l.amount_minor)
        filter (where l.party_kind = 'CREATOR' and l.entry_state in ('PAYABLE','PAID')), 0)
    ) as lane_row
    from rael_revenue_events e
    left join rael_ledger_entries l on l.revenue_event_id = e.id
    where e.channel_id = p_channel_id
      and e.occurred_at >= p_from
      and e.occurred_at < (p_to + 1)
    group by e.lane_code, e.currency
  ) lanes;

  return coalesce(out, jsonb_build_object('channel_id', p_channel_id, 'lanes', '[]'::jsonb));
end $$;

-- 6. PUBLIC FEED AND SEARCH ---------------------------------------------------
create or replace function rael_public_feed(p_limit integer default 24, p_before timestamptz default null)
returns jsonb language sql stable security definer set search_path = public as $$
  select coalesce(jsonb_agg(row), '[]'::jsonb) from (
    select jsonb_build_object(
      'asset_id', a.id,
      'asset_code', a.asset_code,
      'title', a.title,
      'description', left(coalesce(a.description,''), 400),
      'media_kind', a.media_kind,
      'duration_seconds', a.duration_seconds,
      'published_at', a.published_at,
      'channel', jsonb_build_object(
        'id', c.id, 'name', c.name, 'slug', c.slug,
        'channel_class', c.channel_class,
        'world_status', c.world_status,
        'simulated_disclosure', c.simulated_disclosure)
    ) as row
    from rael_media_assets a
    join rael_channels c on c.id = a.channel_id
    where a.pipeline_state = 'PUBLISHED'
      and a.visibility_state = 'PUBLIC'
      and c.channel_state = 'ACTIVE'
      and (p_before is null or a.published_at < p_before)
    order by a.published_at desc
    limit least(greatest(p_limit, 1), 100)
  ) t;
$$;

create or replace function rael_search(p_query text, p_limit integer default 24)
returns jsonb language sql stable security definer set search_path = public as $$
  select coalesce(jsonb_agg(row), '[]'::jsonb) from (
    select jsonb_build_object(
      'asset_id', a.id, 'title', a.title, 'media_kind', a.media_kind,
      'published_at', a.published_at,
      'channel_name', c.name, 'channel_slug', c.slug,
      'world_status', c.world_status,
      'rank', ts_rank(a.search_document, websearch_to_tsquery('simple', p_query))
    ) as row
    from rael_media_assets a
    join rael_channels c on c.id = a.channel_id
    where a.pipeline_state = 'PUBLISHED'
      and a.visibility_state = 'PUBLIC'
      and a.search_document @@ websearch_to_tsquery('simple', p_query)
    order by ts_rank(a.search_document, websearch_to_tsquery('simple', p_query)) desc
    limit least(greatest(p_limit, 1), 100)
  ) t;
$$;

grant execute on function rael_public_feed(integer, timestamptz) to anon, authenticated;
grant execute on function rael_search(text, integer) to anon, authenticated;
grant execute on function rael_capture_view(jsonb) to anon, authenticated;
grant execute on function rael_publish_gate(uuid) to authenticated;
grant execute on function rael_publish_asset(uuid, rael_visibility) to authenticated;
grant execute on function rael_creator_statement(uuid, date, date) to authenticated;
-- Settlement is deliberately NOT granted to authenticated. Money is moved by the
-- service role through a scheduled job, never by a client session.
revoke execute on function rael_settle_revenue_event(uuid) from public, anon, authenticated;

commit;

-- ========================================================
-- 0010_registry_link.sql
-- ========================================================
-- RAE LINK · 0010 · Registry link into the existing THYLORA backend
-- Workroom: WR-RAELINK-001
--
-- EVIDENCE GAP: the build session could not reach jvsdxhrfhtlgaknhjxlz.supabase.co
-- (egress policy denied CONNECT with 403), so the live shape of thylora_departments,
-- products, family_story_archives and the passport registry could NOT be verified.
-- Every statement below is therefore guarded by to_regclass and column checks: if
-- the target table is absent or shaped differently, the statement no-ops instead of
-- failing the migration or inventing a competing table.

begin;

-- 1. Register the workroom in the existing department registry, if it exists.
do $$
begin
  if to_regclass('public.thylora_departments') is not null then
    if exists (
      select 1 from information_schema.columns
      where table_name = 'thylora_departments' and column_name = 'department_code'
    ) then
      execute $q$
        insert into thylora_departments (department_code, name, purpose, status, priority)
        values ('WR-RAELINK-001', 'RAE Link',
                'Owned audience and creator media network: channels, media pipeline, rights, audience interaction, creator earnings and payout evidence.',
                'IMPLEMENTATION_ACTIVE', 'P1')
        on conflict (department_code) do update
          set purpose = excluded.purpose,
              status = excluded.status
      $q$;
      raise notice 'RAE LINK: workroom registered in thylora_departments';
    end if;
  else
    raise notice 'RAE LINK: thylora_departments not present; workroom registration skipped';
  end if;
end $$;

-- 2. Harden soft links where the target table does exist. A soft reference stays
--    a soft reference until the target is verified, so nothing breaks either way.
create or replace function rael_resolve_product_ref(p_ref text)
returns jsonb language plpgsql stable security definer set search_path = public as $$
declare result jsonb := jsonb_build_object('ref', p_ref, 'resolved', false);
begin
  if p_ref is null then return result; end if;
  if to_regclass('public.products') is not null then
    begin
      execute 'select to_jsonb(p) from products p where p.id::text = $1 or p.product_code = $1 limit 1'
        into result using p_ref;
      if result is null then
        return jsonb_build_object('ref', p_ref, 'resolved', false, 'reason','NOT_FOUND');
      end if;
      return jsonb_build_object('ref', p_ref, 'resolved', true, 'product', result);
    exception when others then
      return jsonb_build_object('ref', p_ref, 'resolved', false, 'reason','SHAPE_MISMATCH');
    end;
  end if;
  return jsonb_build_object('ref', p_ref, 'resolved', false, 'reason','REGISTRY_ABSENT');
end $$;

-- 3. Only a RELEASED product may carry an active purchase path. RAE Link asks
--    the existing store registry rather than keeping a second product truth.
create or replace function rael_product_is_purchasable(p_ref text)
returns boolean language plpgsql stable security definer set search_path = public as $$
declare resolved jsonb; state text;
begin
  resolved := rael_resolve_product_ref(p_ref);
  if not (resolved->>'resolved')::boolean then return false; end if;
  state := coalesce(resolved->'product'->>'release_state', resolved->'product'->>'state', '');
  return upper(state) = 'RELEASED';
end $$;

grant execute on function rael_resolve_product_ref(text) to authenticated;
grant execute on function rael_product_is_purchasable(text) to anon, authenticated;

commit;

-- ========================================================
-- 0011_mvp_slice.sql
-- ========================================================
-- RAE LINK · 0011 · MVP slice: channel creation, upload custody, channel page,
--                    watch page, follows, governed comments and reactions
-- Workroom: WR-RAELINK-001
--
-- Additive. Creates no table that 0001–0010 already created; adds three small
-- tables the slice needs and the governed functions the surface calls. As with
-- every file here, this is reviewable and is NOT applied to the live backend.
--
-- The rule is enforced here, not only in the browser: screening, rate limiting
-- and visibility are decided server-side so a different client cannot bypass them.

begin;

-- Comment moderation history. A state change without a reason is not a decision.
create table if not exists rael_comment_moderation (
  id             bigserial primary key,
  comment_id     uuid not null references rael_comments(id) on delete cascade,
  from_state     text,
  to_state       text not null,
  reason_codes   text[] not null default '{}',
  reason_note    text,
  actor_kind     text not null default 'SYSTEM'
                 check (actor_kind in ('SYSTEM','AUTHOR','CHANNEL_STAFF','MODERATOR','CHAIRMAN')),
  actor_user_id  uuid references auth.users(id),
  created_at     timestamptz not null default now()
);

create index if not exists rael_comment_moderation_idx on rael_comment_moderation(comment_id, id desc);

alter table rael_comments add column if not exists screen_reasons text[] not null default '{}';
alter table rael_media_assets add column if not exists poster_data_url text;
alter table rael_media_assets add column if not exists width integer;
alter table rael_media_assets add column if not exists height integer;

alter table rael_comment_moderation enable row level security;

drop policy if exists rael_comment_moderation_read on rael_comment_moderation;
create policy rael_comment_moderation_read on rael_comment_moderation
  for select using (exists (
    select 1 from rael_comments c where c.id = comment_id and c.author_user_id = auth.uid()
  ));

-- 1. CHANNEL CREATION ---------------------------------------------------------
-- Channel truth is checked before insert so the creator gets a sentence, not a
-- raw constraint violation. The constraint still stands behind it.
create or replace function rael_create_channel(p_payload jsonb)
returns jsonb language plpgsql security definer set search_path = public as $$
declare
  v_user uuid := auth.uid();
  v_class rael_channel_class;
  v_world rael_world_status;
  v_slug text := lower(btrim(coalesce(p_payload->>'slug','')));
  v_name text := btrim(coalesce(p_payload->>'name',''));
  v_disclosure text := nullif(btrim(coalesce(p_payload->>'simulated_disclosure','')),'');
  v_code text;
  v_id uuid;
  problems jsonb := '[]'::jsonb;
begin
  if v_user is null then
    return jsonb_build_object('created', false, 'code','NOT_SIGNED_IN',
      'problems', jsonb_build_array(jsonb_build_object('code','NOT_SIGNED_IN',
        'detail','Sign in before creating a channel.')));
  end if;

  begin
    v_class := (p_payload->>'channel_class')::rael_channel_class;
  exception when others then
    problems := problems || jsonb_build_object('code','CLASS_UNKNOWN','detail','Choose a channel class.');
  end;

  if v_name = '' then
    problems := problems || jsonb_build_object('code','NAME_REQUIRED','detail','A channel needs a name.');
  end if;
  if v_slug !~ '^[a-z0-9](?:[a-z0-9-]{1,38}[a-z0-9])$' then
    problems := problems || jsonb_build_object('code','SLUG_INVALID',
      'detail','Use 3–40 characters: lowercase letters, numbers and hyphens.');
  elsif exists (select 1 from rael_channels where slug = v_slug) then
    problems := problems || jsonb_build_object('code','SLUG_TAKEN','detail','That channel address is already used.');
  end if;

  v_world := case
    when v_class in ('EDEREARIAH_INHABITANT','WORLD_CHANNEL') then 'WORLD_SIMULATED'::rael_world_status
    else 'EARTH_REAL'::rael_world_status end;

  if v_world = 'WORLD_SIMULATED' and (v_disclosure is null or length(v_disclosure) < 12) then
    problems := problems || jsonb_build_object('code','DISCLOSURE_MISSING',
      'detail','A world channel needs a visible disclosure that its media is simulated world media.');
  end if;
  if v_world = 'EARTH_REAL' and v_disclosure is not null then
    problems := problems || jsonb_build_object('code','DISCLOSURE_ON_EARTH_CHANNEL',
      'detail','An Earth channel must not carry a simulated-media disclosure.');
  end if;

  if jsonb_array_length(problems) > 0 then
    return jsonb_build_object('created', false, 'problems', problems);
  end if;

  v_code := 'RAEL-CH-' || upper(substr(replace(gen_random_uuid()::text,'-',''),1,8));
  insert into rael_channels(channel_code, slug, owner_user_id, name, channel_class, world_status,
                            simulated_disclosure, description, channel_state)
  values (v_code, v_slug, v_user, v_name, v_class, v_world, v_disclosure,
          nullif(btrim(coalesce(p_payload->>'description','')),''), 'ACTIVE')
  returning id into v_id;

  insert into rael_channel_members(channel_id, user_id, member_role, granted_by)
  values (v_id, v_user, 'OWNER', v_user)
  on conflict do nothing;

  return jsonb_build_object('created', true, 'channel_id', v_id, 'channel_code', v_code,
                            'slug', v_slug, 'world_status', v_world);
end $$;

-- 2. UPLOAD CUSTODY -----------------------------------------------------------
-- Starting an upload twice returns the SAME open session. That is what makes a
-- reload resume instead of restart.
create or replace function rael_start_upload(p_payload jsonb)
returns jsonb language plpgsql security definer set search_path = public as $$
declare
  v_asset uuid := (p_payload->>'asset_id')::uuid;
  v_total bigint := (p_payload->>'total_bytes')::bigint;
  v_chunk integer := coalesce((p_payload->>'chunk_size_bytes')::integer, 8388608);
  v_provider text := coalesce(nullif(p_payload->>'provider',''),'UNCONFIGURED');
  v_channel uuid;
  v_session rael_upload_sessions%rowtype;
begin
  select channel_id into v_channel from rael_media_assets where id = v_asset;
  if v_channel is null then
    return jsonb_build_object('started', false, 'code','ASSET_NOT_FOUND');
  end if;
  if not rael_is_channel_member(v_channel, array['OWNER','MANAGER','EDITOR','UPLOADER']::rael_channel_role[]) then
    return jsonb_build_object('started', false, 'code','NOT_AUTHORIZED');
  end if;
  if v_total is null or v_total <= 0 then
    return jsonb_build_object('started', false, 'code','SIZE_REQUIRED');
  end if;

  select * into v_session from rael_upload_sessions
   where asset_id = v_asset and session_state in ('OPEN','PAUSED')
   order by created_at desc limit 1;

  if found then
    update rael_upload_sessions
       set last_heartbeat_at = now(), session_state = 'OPEN'
     where id = v_session.id
    returning * into v_session;
    return jsonb_build_object('started', true, 'resumed', true,
      'session_id', v_session.id, 'received_chunks', to_jsonb(v_session.received_chunks),
      'received_bytes', v_session.received_bytes, 'chunk_size_bytes', v_session.chunk_size_bytes,
      'total_bytes', v_session.total_bytes, 'provider', v_session.provider);
  end if;

  insert into rael_upload_sessions(asset_id, provider, total_bytes, chunk_size_bytes,
                                   upload_ref, session_state)
  values (v_asset, v_provider, v_total, v_chunk, nullif(p_payload->>'upload_ref',''), 'OPEN')
  returning * into v_session;

  update rael_media_assets set pipeline_state = 'UPLOAD', byte_size = v_total
   where id = v_asset and pipeline_state in ('INPUT','RIGHTS_GATE');

  return jsonb_build_object('started', true, 'resumed', false,
    'session_id', v_session.id, 'received_chunks', '[]'::jsonb, 'received_bytes', 0,
    'chunk_size_bytes', v_session.chunk_size_bytes, 'total_bytes', v_session.total_bytes,
    'provider', v_session.provider);
end $$;

create or replace function rael_record_chunk(p_session_id uuid, p_chunk_index integer)
returns jsonb language plpgsql security definer set search_path = public as $$
declare v_session rael_upload_sessions%rowtype; v_channel uuid; v_size integer; v_count integer;
begin
  select * into v_session from rael_upload_sessions where id = p_session_id;
  if not found then return jsonb_build_object('recorded', false, 'code','SESSION_NOT_FOUND'); end if;
  select channel_id into v_channel from rael_media_assets where id = v_session.asset_id;
  if not rael_is_channel_member(v_channel, array['OWNER','MANAGER','EDITOR','UPLOADER']::rael_channel_role[]) then
    return jsonb_build_object('recorded', false, 'code','NOT_AUTHORIZED');
  end if;

  if p_chunk_index = any(v_session.received_chunks) then
    return jsonb_build_object('recorded', true, 'duplicate', true,
      'received_chunks', to_jsonb(v_session.received_chunks), 'received_bytes', v_session.received_bytes);
  end if;

  v_count := ceil(v_session.total_bytes::numeric / v_session.chunk_size_bytes);
  if p_chunk_index < 0 or p_chunk_index >= v_count then
    return jsonb_build_object('recorded', false, 'code','CHUNK_OUT_OF_RANGE');
  end if;
  v_size := least(v_session.chunk_size_bytes,
                  v_session.total_bytes - (p_chunk_index::bigint * v_session.chunk_size_bytes));

  update rael_upload_sessions
     set received_chunks = array_append(received_chunks, p_chunk_index),
         received_bytes = received_bytes + v_size,
         last_heartbeat_at = now()
   where id = p_session_id
  returning * into v_session;

  return jsonb_build_object('recorded', true, 'duplicate', false,
    'received_chunks', to_jsonb(v_session.received_chunks),
    'received_bytes', v_session.received_bytes,
    'percent', floor((v_session.received_bytes::numeric / v_session.total_bytes) * 100));
end $$;

create or replace function rael_complete_upload(p_payload jsonb)
returns jsonb language plpgsql security definer set search_path = public as $$
declare
  v_session rael_upload_sessions%rowtype; v_channel uuid; v_asset uuid; v_expected integer;
begin
  select * into v_session from rael_upload_sessions where id = (p_payload->>'session_id')::uuid;
  if not found then return jsonb_build_object('completed', false, 'code','SESSION_NOT_FOUND'); end if;
  v_asset := v_session.asset_id;
  select channel_id into v_channel from rael_media_assets where id = v_asset;
  if not rael_is_channel_member(v_channel, array['OWNER','MANAGER','EDITOR','UPLOADER']::rael_channel_role[]) then
    return jsonb_build_object('completed', false, 'code','NOT_AUTHORIZED');
  end if;

  v_expected := ceil(v_session.total_bytes::numeric / v_session.chunk_size_bytes);
  if array_length(v_session.received_chunks, 1) is distinct from v_expected then
    return jsonb_build_object('completed', false, 'code','INCOMPLETE',
      'received', coalesce(array_length(v_session.received_chunks,1),0), 'expected', v_expected,
      'detail','Some chunks are still missing. Resume rather than restart.');
  end if;

  update rael_upload_sessions set session_state = 'COMPLETE' where id = v_session.id;
  update rael_media_assets
     set storage_provider = v_session.provider,
         storage_key = nullif(p_payload->>'storage_key',''),
         checksum_sha256 = nullif(p_payload->>'checksum_sha256',''),
         pipeline_state = 'VALIDATION'
   where id = v_asset;

  return jsonb_build_object('completed', true, 'asset_id', v_asset, 'next_state','VALIDATION');
end $$;

-- Structural validation result. Explicitly NOT a malware verdict: the scanner
-- name is recorded so nobody later reads this as a clean bill of health.
create or replace function rael_record_validation(p_payload jsonb)
returns jsonb language plpgsql security definer set search_path = public as $$
declare v_asset uuid := (p_payload->>'asset_id')::uuid; v_channel uuid; v_verdict text;
begin
  select channel_id into v_channel from rael_media_assets where id = v_asset;
  if v_channel is null then return jsonb_build_object('recorded', false, 'code','ASSET_NOT_FOUND'); end if;
  if not rael_is_channel_member(v_channel, array['OWNER','MANAGER','EDITOR','UPLOADER']::rael_channel_role[]) then
    return jsonb_build_object('recorded', false, 'code','NOT_AUTHORIZED');
  end if;
  v_verdict := coalesce(p_payload->>'verdict','ERROR');

  insert into rael_scan_results(asset_id, scanner, verdict, declared_mime, detected_mime, details)
  values (v_asset, coalesce(p_payload->>'scanner','rae-link-structural-validation'),
          case when v_verdict in ('CLEAN','INFECTED','UNSUPPORTED','ERROR') then v_verdict else 'ERROR' end,
          nullif(p_payload->>'declared_mime',''), nullif(p_payload->>'detected_mime',''),
          coalesce(p_payload->'details','{}'::jsonb) ||
            jsonb_build_object('malware_scanned', false,
                               'note','Structural validation only. Malware scanning is a separate provider stage.'));

  if v_verdict = 'CLEAN' then
    update rael_media_assets set pipeline_state = 'METADATA'
     where id = v_asset and pipeline_state = 'VALIDATION';
  else
    update rael_media_assets set pipeline_state = 'BLOCKED' where id = v_asset;
  end if;

  return jsonb_build_object('recorded', true, 'verdict', v_verdict);
end $$;

-- 3. CHANNEL PAGE -------------------------------------------------------------
create or replace function rael_channel_page(p_slug text)
returns jsonb language plpgsql stable security definer set search_path = public as $$
declare c rael_channels%rowtype; v_user uuid := auth.uid(); v_staff boolean;
begin
  select * into c from rael_channels where slug = lower(btrim(p_slug));
  if not found then return jsonb_build_object('found', false); end if;
  v_staff := rael_is_channel_member(c.id, array['OWNER','MANAGER','EDITOR','UPLOADER','ANALYST','VIEWER']::rael_channel_role[]);
  if c.channel_state <> 'ACTIVE' and not v_staff then
    return jsonb_build_object('found', false);
  end if;

  return jsonb_build_object(
    'found', true,
    'channel', jsonb_build_object(
      'id', c.id, 'slug', c.slug, 'name', c.name, 'description', c.description,
      'channel_class', c.channel_class, 'world_status', c.world_status,
      'simulated_disclosure', c.simulated_disclosure, 'created_at', c.created_at,
      'is_staff', v_staff),
    'followers', (select count(*) from rael_follows f where f.channel_id = c.id and f.follow_state = 'ACTIVE'),
    'is_following', (v_user is not null and exists (
      select 1 from rael_follows f where f.channel_id = c.id and f.follower_user_id = v_user and f.follow_state = 'ACTIVE')),
    'media', coalesce((
      select jsonb_agg(jsonb_build_object(
        'asset_id', a.id, 'title', a.title, 'media_kind', a.media_kind,
        'duration_seconds', a.duration_seconds, 'published_at', a.published_at,
        'visibility_state', a.visibility_state, 'pipeline_state', a.pipeline_state,
        'poster_data_url', a.poster_data_url) order by coalesce(a.published_at, a.created_at) desc)
      from rael_media_assets a
      where a.channel_id = c.id
        and (
          (a.pipeline_state = 'PUBLISHED' and a.visibility_state in ('PUBLIC','UNLISTED'))
          or v_staff
        )), '[]'::jsonb)
  );
end $$;

-- 4. WATCH PAGE ---------------------------------------------------------------
create or replace function rael_watch_page(p_asset_id uuid)
returns jsonb language plpgsql stable security definer set search_path = public as $$
declare a rael_media_assets%rowtype; c rael_channels%rowtype; v_user uuid := auth.uid();
begin
  select * into a from rael_media_assets where id = p_asset_id;
  if not found then return jsonb_build_object('found', false); end if;
  if not rael_can_read_asset(p_asset_id) then
    return jsonb_build_object('found', false, 'code','NOT_AUTHORIZED',
      'detail','This media is not published, or your access does not reach it.');
  end if;
  select * into c from rael_channels where id = a.channel_id;

  return jsonb_build_object(
    'found', true,
    'asset', jsonb_build_object(
      'asset_id', a.id, 'asset_code', a.asset_code, 'title', a.title,
      'description', a.description, 'media_kind', a.media_kind, 'language', a.language,
      'duration_seconds', a.duration_seconds, 'width', a.width, 'height', a.height,
      'published_at', a.published_at, 'visibility_state', a.visibility_state,
      'pipeline_state', a.pipeline_state, 'poster_data_url', a.poster_data_url,
      'version_no', a.version_no),
    'channel', jsonb_build_object(
      'id', c.id, 'slug', c.slug, 'name', c.name,
      'channel_class', c.channel_class, 'world_status', c.world_status,
      'simulated_disclosure', c.simulated_disclosure,
      'is_following', (v_user is not null and exists (
        select 1 from rael_follows f where f.channel_id = c.id
          and f.follower_user_id = v_user and f.follow_state = 'ACTIVE'))),
    'renditions', coalesce((select jsonb_agg(jsonb_build_object(
        'kind', r.rendition_kind, 'state', r.rendition_state, 'playback_url', r.playback_url,
        'width', r.width, 'height', r.height))
      from rael_media_renditions r where r.asset_id = a.id and r.rendition_state = 'READY'), '[]'::jsonb),
    'captions', coalesce((select jsonb_agg(jsonb_build_object(
        'language', k.language, 'kind', k.caption_kind, 'source', k.caption_source,
        'is_default', k.is_default))
      from rael_media_captions k where k.asset_id = a.id and k.caption_state = 'READY'), '[]'::jsonb),
    'reactions', coalesce((select jsonb_object_agg(reaction_kind, n) from (
        select reaction_kind, count(*) as n from rael_reactions
         where asset_id = a.id group by reaction_kind) t), '{}'::jsonb),
    'my_reactions', coalesce((select jsonb_agg(reaction_kind) from rael_reactions
        where asset_id = a.id and user_id = v_user), '[]'::jsonb),
    'rights', (select jsonb_build_object('ownership_basis', r.ownership_basis, 'gate_state', r.gate_state)
        from rael_rights_records r where r.asset_id = a.id
         and r.gate_state in ('PASSED','PENDING') order by r.created_at desc limit 1)
  );
end $$;

-- 5. FOLLOW / REACT -----------------------------------------------------------
create or replace function rael_toggle_follow(p_channel_id uuid)
returns jsonb language plpgsql security definer set search_path = public as $$
declare v_user uuid := auth.uid(); v_state rael_record_state;
begin
  if v_user is null then return jsonb_build_object('ok', false, 'code','NOT_SIGNED_IN'); end if;
  if not exists (select 1 from rael_channels where id = p_channel_id and channel_state = 'ACTIVE') then
    return jsonb_build_object('ok', false, 'code','CHANNEL_NOT_FOUND');
  end if;

  select follow_state into v_state from rael_follows
   where channel_id = p_channel_id and follower_user_id = v_user;

  if not found then
    insert into rael_follows(follower_user_id, channel_id, follow_state)
    values (v_user, p_channel_id, 'ACTIVE');
    v_state := 'ACTIVE';
  else
    v_state := case when v_state = 'ACTIVE' then 'ARCHIVED'::rael_record_state else 'ACTIVE'::rael_record_state end;
    update rael_follows set follow_state = v_state
     where channel_id = p_channel_id and follower_user_id = v_user;
  end if;

  return jsonb_build_object('ok', true, 'following', v_state = 'ACTIVE',
    'followers', (select count(*) from rael_follows where channel_id = p_channel_id and follow_state = 'ACTIVE'));
end $$;

create or replace function rael_set_reaction(p_asset_id uuid, p_kind text, p_on boolean default true)
returns jsonb language plpgsql security definer set search_path = public as $$
declare v_user uuid := auth.uid();
begin
  if v_user is null then return jsonb_build_object('ok', false, 'code','NOT_SIGNED_IN'); end if;
  if p_kind not in ('LIKE','APPRECIATE','LEARNED','MOVED','QUESTION') then
    return jsonb_build_object('ok', false, 'code','UNKNOWN_REACTION');
  end if;
  if not rael_can_read_asset(p_asset_id) then
    return jsonb_build_object('ok', false, 'code','NOT_AUTHORIZED');
  end if;

  if p_on then
    insert into rael_reactions(asset_id, user_id, reaction_kind)
    values (p_asset_id, v_user, p_kind) on conflict do nothing;
  else
    delete from rael_reactions where asset_id = p_asset_id and user_id = v_user and reaction_kind = p_kind;
  end if;

  return jsonb_build_object('ok', true, 'kind', p_kind, 'on', p_on,
    'count', (select count(*) from rael_reactions where asset_id = p_asset_id and reaction_kind = p_kind));
end $$;

-- 6. GOVERNED COMMENTS --------------------------------------------------------
-- Screening mirrors rae-link/lib/moderation.js. Structural signals only.
create or replace function rael_screen_comment(p_body text, p_recent jsonb)
returns jsonb language plpgsql immutable as $$
declare
  v_text text := btrim(coalesce(p_body,''));
  reasons jsonb := '[]'::jsonb;
  v_links integer;
  v_letters integer;
  v_upper integer;
begin
  if length(v_text) = 0 then
    return jsonb_build_object('state','REJECTED','accepted', false,
      'reasons', jsonb_build_array(jsonb_build_object('code','EMPTY','detail','A comment cannot be empty.')));
  end if;
  if length(v_text) > 4000 then
    return jsonb_build_object('state','REJECTED','accepted', false,
      'reasons', jsonb_build_array(jsonb_build_object('code','TOO_LONG','detail','Comments are limited to 4000 characters.')));
  end if;

  select count(*) into v_links from regexp_matches(v_text, 'https?://[^\s]+', 'g');
  if v_links > 2 then
    reasons := reasons || jsonb_build_object('code','LINK_FLOOD','detail','More than two links. Held for review.');
  end if;

  if exists (select 1 from jsonb_array_elements_text(coalesce(p_recent,'[]'::jsonb)) r where btrim(r) = v_text) then
    reasons := reasons || jsonb_build_object('code','DUPLICATE','detail','This repeats a comment you just posted. Held for review.');
  end if;

  v_letters := length(regexp_replace(v_text, '[^a-zA-Z]', '', 'g'));
  v_upper   := length(regexp_replace(v_text, '[^A-Z]', '', 'g'));
  if v_letters >= 20 and (v_upper::numeric / v_letters) > 0.8 then
    reasons := reasons || jsonb_build_object('code','SHOUTING','detail','Almost all capitals. Held for review.');
  end if;

  return jsonb_build_object(
    'state', case when jsonb_array_length(reasons) > 0 then 'HELD' else 'VISIBLE' end,
    'accepted', true, 'reasons', reasons);
end $$;

create or replace function rael_post_comment(p_payload jsonb)
returns jsonb language plpgsql security definer set search_path = public as $$
declare
  v_user uuid := auth.uid();
  v_asset uuid := (p_payload->>'asset_id')::uuid;
  v_body text := coalesce(p_payload->>'body','');
  v_parent uuid := nullif(p_payload->>'parent_id','')::uuid;
  v_recent jsonb;
  v_screen jsonb;
  v_window timestamptz := date_trunc('minute', now());
  v_hits integer;
  v_id uuid;
  v_codes text[];
begin
  if v_user is null then return jsonb_build_object('posted', false, 'code','NOT_SIGNED_IN'); end if;
  if not rael_can_read_asset(v_asset) then
    return jsonb_build_object('posted', false, 'code','NOT_AUTHORIZED');
  end if;

  -- Rate limit before anything is written.
  insert into rael_rate_counters(actor_key, action_key, window_start, hits)
  values (v_user::text, 'comment', v_window, 1)
  on conflict (actor_key, action_key, window_start) do update set hits = rael_rate_counters.hits + 1
  returning hits into v_hits;

  if v_hits > 20 then
    return jsonb_build_object('posted', false, 'code','RATE_LIMITED',
      'detail','Too many comments in one minute. Nothing was lost — try again shortly.');
  end if;

  select coalesce(jsonb_agg(body), '[]'::jsonb) into v_recent from (
    select body from rael_comments
     where author_user_id = v_user and created_at > now() - interval '10 minutes'
     order by created_at desc limit 10) r;

  v_screen := rael_screen_comment(v_body, v_recent);
  if not (v_screen->>'accepted')::boolean then
    return jsonb_build_object('posted', false, 'code','REJECTED', 'reasons', v_screen->'reasons');
  end if;

  if v_hits > 6 then
    v_screen := jsonb_set(v_screen, '{state}', '"HELD"') ;
    v_screen := jsonb_set(v_screen, '{reasons}',
      (v_screen->'reasons') || jsonb_build_object('code','RATE','detail','Many comments in one minute. Held for review.'));
  end if;

  select array_agg(r->>'code') into v_codes from jsonb_array_elements(v_screen->'reasons') r;

  insert into rael_comments(asset_id, author_user_id, parent_id, body, moderation_state, screen_reasons)
  values (v_asset, v_user, v_parent, btrim(v_body), v_screen->>'state', coalesce(v_codes,'{}'))
  returning id into v_id;

  insert into rael_comment_moderation(comment_id, from_state, to_state, reason_codes, actor_kind)
  values (v_id, null, v_screen->>'state', coalesce(v_codes,'{}'), 'SYSTEM');

  return jsonb_build_object('posted', true, 'comment_id', v_id,
    'moderation_state', v_screen->>'state', 'reasons', v_screen->'reasons');
end $$;

-- Visibility decided server-side: an author always sees their own held comment,
-- channel staff see held comments, nobody else does. No silent shadow ban.
create or replace function rael_list_comments(p_asset_id uuid, p_limit integer default 50)
returns jsonb language plpgsql stable security definer set search_path = public as $$
declare v_user uuid := auth.uid(); v_staff boolean; v_channel uuid;
begin
  if not rael_can_read_asset(p_asset_id) then
    return jsonb_build_object('ok', false, 'code','NOT_AUTHORIZED');
  end if;
  select channel_id into v_channel from rael_media_assets where id = p_asset_id;
  v_staff := rael_is_channel_member(v_channel, array['OWNER','MANAGER','EDITOR']::rael_channel_role[]);

  return jsonb_build_object('ok', true, 'is_staff', v_staff, 'comments', coalesce((
    select jsonb_agg(jsonb_build_object(
      'comment_id', c.id, 'body', c.body, 'created_at', c.created_at,
      'parent_id', c.parent_id,
      'author', coalesce(p.display_name, 'Member'),
      'author_handle', p.handle,
      'is_mine', c.author_user_id = v_user,
      'moderation_state', c.moderation_state,
      'notice', case
        when c.moderation_state = 'HELD' and c.author_user_id = v_user
          then 'Only you can see this while it is under review.'
        when c.moderation_state = 'HELD' and v_staff then 'Held for review.'
        else null end
    ) order by c.created_at desc)
    from rael_comments c
    left join rael_profiles p on p.user_id = c.author_user_id
    where c.asset_id = p_asset_id
      and (c.moderation_state = 'VISIBLE'
           or (c.moderation_state = 'HELD' and (c.author_user_id = v_user or v_staff)))
    limit least(greatest(p_limit,1), 200)
  ), '[]'::jsonb));
end $$;

create or replace function rael_moderate_comment(p_comment_id uuid, p_state text, p_note text default null)
returns jsonb language plpgsql security definer set search_path = public as $$
declare c rael_comments%rowtype; v_channel uuid; v_allowed text[];
begin
  select * into c from rael_comments where id = p_comment_id;
  if not found then return jsonb_build_object('ok', false, 'code','COMMENT_NOT_FOUND'); end if;
  select channel_id into v_channel from rael_media_assets where id = c.asset_id;
  if not rael_is_channel_member(v_channel, array['OWNER','MANAGER','EDITOR']::rael_channel_role[]) then
    return jsonb_build_object('ok', false, 'code','NOT_AUTHORIZED');
  end if;

  v_allowed := case c.moderation_state
    when 'VISIBLE' then array['HELD','HIDDEN','REMOVED']
    when 'HELD'    then array['VISIBLE','HIDDEN','REMOVED']
    when 'HIDDEN'  then array['VISIBLE','REMOVED']
    else array[]::text[] end;

  if not (p_state = any(v_allowed)) then
    return jsonb_build_object('ok', false, 'code','TRANSITION_REFUSED',
      'detail', format('%s cannot move to %s.', c.moderation_state, p_state));
  end if;

  update rael_comments set moderation_state = p_state where id = p_comment_id;
  insert into rael_comment_moderation(comment_id, from_state, to_state, reason_note, actor_kind, actor_user_id)
  values (p_comment_id, c.moderation_state, p_state, p_note, 'CHANNEL_STAFF', auth.uid());

  return jsonb_build_object('ok', true, 'from', c.moderation_state, 'to', p_state);
end $$;

create or replace function rael_submit_report(p_payload jsonb)
returns jsonb language plpgsql security definer set search_path = public as $$
declare v_code text; v_reason text := coalesce(p_payload->>'reason_code','OTHER');
begin
  if v_reason not in ('RIGHTS_CLAIM','PRIVACY','IMPERSONATION','HARASSMENT','SAFETY',
                      'MISLEADING_WORLD_CLAIM','SPAM','OTHER') then
    return jsonb_build_object('ok', false, 'code','REASON_INVALID');
  end if;
  if coalesce(p_payload->>'target_kind','') not in ('ASSET','COMMENT','CHANNEL','PROFILE') then
    return jsonb_build_object('ok', false, 'code','TARGET_KIND_INVALID');
  end if;

  v_code := 'RPT-' || to_char(now(),'YYYYMMDD') || '-' || upper(substr(replace(gen_random_uuid()::text,'-',''),1,6));
  insert into rael_reports(report_code, target_kind, target_ref, reporter_user_id, reason_code, statement)
  values (v_code, p_payload->>'target_kind', (p_payload->>'target_ref')::uuid, auth.uid(),
          v_reason, nullif(btrim(coalesce(p_payload->>'statement','')),''));

  return jsonb_build_object('ok', true, 'report_code', v_code,
    'queue', case
      when v_reason = 'RIGHTS_CLAIM' then 'RIGHTS_TAKEDOWN'
      when v_reason in ('SAFETY','HARASSMENT','PRIVACY','IMPERSONATION') then 'SAFETY_REVIEW'
      else 'GENERAL_MODERATION' end);
end $$;

grant execute on function rael_channel_page(text) to anon, authenticated;
grant execute on function rael_watch_page(uuid) to anon, authenticated;
grant execute on function rael_screen_comment(text, jsonb) to anon, authenticated;
grant execute on function rael_create_channel(jsonb) to authenticated;
grant execute on function rael_start_upload(jsonb) to authenticated;
grant execute on function rael_record_chunk(uuid, integer) to authenticated;
grant execute on function rael_complete_upload(jsonb) to authenticated;
grant execute on function rael_record_validation(jsonb) to authenticated;
grant execute on function rael_toggle_follow(uuid) to authenticated;
grant execute on function rael_set_reaction(uuid, text, boolean) to authenticated;
grant execute on function rael_post_comment(jsonb) to authenticated;
grant execute on function rael_list_comments(uuid, integer) to anon, authenticated;
grant execute on function rael_moderate_comment(uuid, text, text) to authenticated;
grant execute on function rael_submit_report(jsonb) to authenticated;

commit;

-- ========================================================
-- 0012_earth_world_posts.sql
-- ========================================================
-- RAE LINK · 0012 · Earth posts, World posts, one feed
-- Workroom: WR-RAELINK-001
--
-- THE CONNECTION, stated plainly:
--   It is ONE feed, not two. Every post carries an ORIGIN — EARTH or WORLD.
--   An Earth person in Kansas and an EdereAriah inhabitant post into the same
--   stream, and every reader can see which is which, always. "Our world watching
--   Earth" is the same feed filtered to origin EARTH. "Earth watching our world"
--   is the same feed filtered to origin WORLD. Nobody needs a second system, and
--   nobody is ever confused about what is a real person and what is world media.
--
--   ORIGIN IS DERIVED, NEVER SELF-DECLARED. A person posting as themselves is
--   EARTH. A post made through a world channel is WORLD. An Earth person cannot
--   mark their own post as world media, and a world channel cannot pass as Earth.

begin;

do $$ begin
  create type rael_post_origin as enum ('EARTH','WORLD');
exception when duplicate_object then null; end $$;

create table if not exists rael_posts (
  id                uuid primary key default gen_random_uuid(),
  author_user_id    uuid not null references auth.users(id) on delete cascade,
  -- Posting through a channel makes it that channel's post. No channel = the
  -- person posting as themselves.
  channel_id        uuid references rael_channels(id) on delete set null,
  origin            rael_post_origin not null,
  body              text not null check (length(btrim(body)) between 1 and 5000),
  image_url         text,
  -- A post may answer another post. One table, one thread.
  reply_to_id       uuid references rael_posts(id) on delete cascade,
  moderation_state  text not null default 'VISIBLE'
                    check (moderation_state in ('VISIBLE','HELD','HIDDEN','REMOVED')),
  screen_reasons    text[] not null default '{}',
  visibility        rael_visibility not null default 'PUBLIC',
  edited_at         timestamptz,
  created_at        timestamptz not null default now()
);

create index if not exists rael_posts_feed_idx on rael_posts(created_at desc)
  where moderation_state = 'VISIBLE' and visibility = 'PUBLIC';
create index if not exists rael_posts_origin_idx on rael_posts(origin, created_at desc);
create index if not exists rael_posts_author_idx on rael_posts(author_user_id, created_at desc);
create index if not exists rael_posts_thread_idx on rael_posts(reply_to_id, created_at);

-- A real person needs to be able to stop another person reaching them, without
-- asking anyone's permission and without waiting for a review.
create table if not exists rael_blocks (
  blocker_user_id uuid not null references auth.users(id) on delete cascade,
  blocked_user_id uuid not null references auth.users(id) on delete cascade,
  created_at      timestamptz not null default now(),
  primary key (blocker_user_id, blocked_user_id),
  constraint rael_block_not_self check (blocker_user_id <> blocked_user_id)
);

create table if not exists rael_mutes (
  muter_user_id uuid not null references auth.users(id) on delete cascade,
  muted_user_id uuid not null references auth.users(id) on delete cascade,
  created_at    timestamptz not null default now(),
  primary key (muter_user_id, muted_user_id),
  constraint rael_mute_not_self check (muter_user_id <> muted_user_id)
);

alter table rael_posts  enable row level security;
alter table rael_blocks enable row level security;
alter table rael_mutes  enable row level security;

drop policy if exists rael_posts_read on rael_posts;
create policy rael_posts_read on rael_posts for select using (
  (moderation_state = 'VISIBLE' and visibility = 'PUBLIC')
  or author_user_id = auth.uid()
);

drop policy if exists rael_blocks_own on rael_blocks;
create policy rael_blocks_own on rael_blocks for all
  using (blocker_user_id = auth.uid()) with check (blocker_user_id = auth.uid());

drop policy if exists rael_mutes_own on rael_mutes;
create policy rael_mutes_own on rael_mutes for all
  using (muter_user_id = auth.uid()) with check (muter_user_id = auth.uid());

grant select on table rael_posts to anon, authenticated;
grant select, insert, delete on table rael_blocks to authenticated;
grant select, insert, delete on table rael_mutes to authenticated;

-- An account with no profile is an invisible person. Signing up now gives you a
-- handle and a name, so you exist the moment you arrive.
create or replace function rael_claim_profile(p_handle text, p_display_name text default null)
returns jsonb language plpgsql security definer set search_path = public as $$
declare v_user uuid := auth.uid(); v_handle text := lower(btrim(coalesce(p_handle,'')));
begin
  if v_user is null then return jsonb_build_object('ok', false, 'code','NOT_SIGNED_IN'); end if;
  if v_handle !~ '^[a-z0-9](?:[a-z0-9_.-]{1,28}[a-z0-9])$' then
    return jsonb_build_object('ok', false, 'code','HANDLE_INVALID',
      'detail','3–30 characters: lowercase letters, numbers, dot, dash or underscore.');
  end if;
  if exists (select 1 from rael_profiles where handle = v_handle and user_id <> v_user) then
    return jsonb_build_object('ok', false, 'code','HANDLE_TAKEN','detail','That handle is already used.');
  end if;

  insert into rael_profiles(user_id, handle, display_name)
  values (v_user, v_handle, coalesce(nullif(btrim(p_display_name),''), v_handle))
  on conflict (user_id) do update
    set handle = excluded.handle, display_name = excluded.display_name;

  return jsonb_build_object('ok', true, 'handle', v_handle);
end $$;

-- Posting. Publishes INSTANTLY. Screened after, not before — this is the lane
-- where a person posts without anyone approving it first.
create or replace function rael_create_post(p_payload jsonb)
returns jsonb language plpgsql security definer set search_path = public as $$
declare
  v_user uuid := auth.uid();
  v_body text := coalesce(p_payload->>'body','');
  v_channel uuid := nullif(p_payload->>'channel_id','')::uuid;
  v_reply uuid := nullif(p_payload->>'reply_to_id','')::uuid;
  v_origin rael_post_origin;
  v_window timestamptz := date_trunc('minute', now());
  v_hits integer;
  v_screen jsonb;
  v_codes text[];
  v_id uuid;
begin
  if v_user is null then return jsonb_build_object('posted', false, 'code','NOT_SIGNED_IN'); end if;
  if not exists (select 1 from rael_profiles where user_id = v_user) then
    return jsonb_build_object('posted', false, 'code','NO_PROFILE',
      'detail','Choose a handle before your first post.');
  end if;

  -- Origin is derived from WHO is posting, never from what the client claims.
  if v_channel is null then
    v_origin := 'EARTH';
  else
    if not rael_is_channel_member(v_channel, array['OWNER','MANAGER','EDITOR','UPLOADER']::rael_channel_role[]) then
      return jsonb_build_object('posted', false, 'code','NOT_AUTHORIZED',
        'detail','You do not post for that channel.');
    end if;
    select case when world_status = 'WORLD_SIMULATED' then 'WORLD' else 'EARTH' end
      into v_origin from rael_channels where id = v_channel;
  end if;

  insert into rael_rate_counters(actor_key, action_key, window_start, hits)
  values (v_user::text, 'post', v_window, 1)
  on conflict (actor_key, action_key, window_start) do update
    set hits = rael_rate_counters.hits + 1
  returning hits into v_hits;
  if v_hits > 15 then
    return jsonb_build_object('posted', false, 'code','RATE_LIMITED',
      'detail','Too many posts in one minute. Nothing was lost — try again shortly.');
  end if;

  v_screen := rael_screen_comment(v_body, '[]'::jsonb);
  if not (v_screen->>'accepted')::boolean then
    return jsonb_build_object('posted', false, 'code','REJECTED', 'reasons', v_screen->'reasons');
  end if;
  select array_agg(r->>'code') into v_codes from jsonb_array_elements(v_screen->'reasons') r;

  insert into rael_posts(author_user_id, channel_id, origin, body, image_url,
                         reply_to_id, moderation_state, screen_reasons)
  values (v_user, v_channel, v_origin, btrim(v_body), nullif(p_payload->>'image_url',''),
          v_reply, v_screen->>'state', coalesce(v_codes,'{}'))
  returning id into v_id;

  return jsonb_build_object('posted', true, 'post_id', v_id, 'origin', v_origin,
    'moderation_state', v_screen->>'state', 'reasons', v_screen->'reasons');
end $$;

-- THE FEED. One stream, labelled by origin.
--   p_origin 'ALL'   → everything, Earth and World together
--   p_origin 'EARTH' → what our world sees of Earth
--   p_origin 'WORLD' → what Earth sees of our world
create or replace function rael_feed(p_origin text default 'ALL', p_limit integer default 50,
                                     p_before timestamptz default null)
returns jsonb language plpgsql stable security definer set search_path = public as $$
declare v_user uuid := auth.uid();
begin
  return coalesce((
    select jsonb_agg(row order by created_at desc) from (
      select p.created_at, jsonb_build_object(
        'post_id', p.id,
        'body', p.body,
        'image_url', p.image_url,
        'origin', p.origin,
        'origin_label', case when p.origin = 'WORLD'
          then 'WORLD MEDIA · SIMULATED' else 'EARTH · REAL PERSON' end,
        'created_at', p.created_at,
        'reply_to_id', p.reply_to_id,
        'reply_count', (select count(*) from rael_posts r
                         where r.reply_to_id = p.id and r.moderation_state = 'VISIBLE'),
        'author', jsonb_build_object(
          'handle', pr.handle, 'display_name', pr.display_name,
          'is_me', p.author_user_id = v_user),
        'channel', case when c.id is null then null else jsonb_build_object(
          'slug', c.slug, 'name', c.name,
          'world_status', c.world_status,
          'simulated_disclosure', c.simulated_disclosure) end,
        'moderation_state', p.moderation_state,
        'notice', case when p.moderation_state = 'HELD' and p.author_user_id = v_user
          then 'Only you can see this while it is under review.' else null end
      ) as row
      from rael_posts p
      left join rael_profiles pr on pr.user_id = p.author_user_id
      left join rael_channels c on c.id = p.channel_id
      where p.visibility = 'PUBLIC'
        and p.reply_to_id is null
        and (p.moderation_state = 'VISIBLE'
             or (p.moderation_state = 'HELD' and p.author_user_id = v_user))
        and (upper(p_origin) = 'ALL' or p.origin::text = upper(p_origin))
        and (p_before is null or p.created_at < p_before)
        -- Blocked and muted people simply do not appear.
        and (v_user is null or not exists (
              select 1 from rael_blocks b
              where (b.blocker_user_id = v_user and b.blocked_user_id = p.author_user_id)
                 or (b.blocker_user_id = p.author_user_id and b.blocked_user_id = v_user)))
        and (v_user is null or not exists (
              select 1 from rael_mutes m
              where m.muter_user_id = v_user and m.muted_user_id = p.author_user_id))
      order by p.created_at desc
      limit least(greatest(p_limit, 1), 100)
    ) t
  ), '[]'::jsonb);
end $$;

create or replace function rael_set_block(p_user_id uuid, p_on boolean default true)
returns jsonb language plpgsql security definer set search_path = public as $$
declare v_user uuid := auth.uid();
begin
  if v_user is null then return jsonb_build_object('ok', false, 'code','NOT_SIGNED_IN'); end if;
  if v_user = p_user_id then return jsonb_build_object('ok', false, 'code','CANNOT_BLOCK_SELF'); end if;
  if p_on then
    insert into rael_blocks(blocker_user_id, blocked_user_id) values (v_user, p_user_id)
    on conflict do nothing;
  else
    delete from rael_blocks where blocker_user_id = v_user and blocked_user_id = p_user_id;
  end if;
  return jsonb_build_object('ok', true, 'blocked', p_on);
end $$;

grant execute on function rael_feed(text, integer, timestamptz) to anon, authenticated;
grant execute on function rael_create_post(jsonb) to authenticated;
grant execute on function rael_claim_profile(text, text) to authenticated;
grant execute on function rael_set_block(uuid, boolean) to authenticated;

commit;

