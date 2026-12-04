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
