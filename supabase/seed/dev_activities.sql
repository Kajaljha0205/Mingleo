-- DEV ONLY demo activities for S10–S14. Run after migrations 0001–0005 and dev_seed.sql. Safe to re-run.
-- Times are relative to today (Asia/Kolkata) so the feed always has upcoming activities.
-- Every real (non-seed) user also gets one hosted "Poker Night" with two requests and one person going.

do $$
begin
  if (select count(*) from auth.users where coalesce(raw_app_meta_data ->> 'provider', '') <> 'seed') > 50 then
    raise exception 'Refusing to seed: this looks like a production database.';
  end if;
end $$;

drop table if exists seed_activities;
create temporary table seed_activities (
  id uuid, host uuid, interest smallint, title text, description text, area text, lat double precision,
  lng double precision, address text, day_offset int, start_hour numeric, hours numeric, lim smallint, vis text,
  going uuid[]
);

insert into seed_activities values
  -- Rohan / Sneha are connected to every real user → "From your people".
  ('00000000-0000-4000-a000-000000000001', '00000000-0000-4000-8000-000000000005', 2, 'Early swim at the club',
   'Easy laps, then breakfast nearby.', 'BTM Layout', 12.9166, 77.6101, 'Aquatic Centre, 16th Main', 2, 6.5, 1.5, 4,
   'connections', '{00000000-0000-4000-8000-000000000002}'),
  ('00000000-0000-4000-a000-000000000002', '00000000-0000-4000-8000-000000000007', 6, 'Nandi Hills sunrise hike',
   'Pickup at Agara lake, back by 11.', 'Sarjapur Road', 12.9105, 77.6857, 'Agara lake gate', 6, 4.5, 6, 5,
   'connections_and_nearby', '{00000000-0000-4000-8000-000000000001}'),
  -- Non-connections nearby → "Nearby activities" when the interest matches.
  ('00000000-0000-4000-a000-000000000003', '00000000-0000-4000-8000-000000000001', 1, 'Saturday morning doubles',
   'Friendly intermediate doubles. I''ve booked the court and we split it four ways. Bring your own racquet, shuttles are on me.',
   'Koramangala', 12.9352, 77.6245, 'Court 3, Koramangala Indoor Stadium', 5, 7, 2, 4,
   'connections_and_nearby', '{00000000-0000-4000-8000-000000000007,00000000-0000-4000-8000-000000000005}'),
  ('00000000-0000-4000-a000-000000000004', '00000000-0000-4000-8000-000000000002', 8, 'Coffee exploration',
   'Trying three third-wave cafés in one morning.', 'BTM Layout', 12.9166, 77.6101, null, 5, 10, 3, 5,
   'connections_and_nearby', '{}'),
  ('00000000-0000-4000-a000-000000000005', '00000000-0000-4000-8000-000000000004', 7, 'Sunday ride to Hosa Road',
   null, 'HSR Layout', 12.9116, 77.6474, 'HSR BDA complex', 6, 6, 2, 2,
   'connections_and_nearby', '{00000000-0000-4000-8000-000000000005}'),
  ('00000000-0000-4000-a000-000000000006', '00000000-0000-4000-8000-000000000006', 4, 'Board game evening',
   'Catan and Codenames. Snacks sorted.', 'HSR Layout', 12.9116, 77.6474, null, 4, 19.5, 3, 6,
   'connections_and_nearby', '{00000000-0000-4000-8000-000000000002}'),
  ('00000000-0000-4000-a000-000000000007', '00000000-0000-4000-8000-000000000003', 5, 'FIFA night',
   null, 'Bellandur', 12.9304, 77.6784, null, 4, 20, 3, 4,
   'connections_and_nearby', '{00000000-0000-4000-8000-000000000008}'),
  -- Additional activities spanning days +1 to +10 (Dec 1–10) across interests and hosts.
  ('00000000-0000-4000-a000-000000000008', '00000000-0000-4000-8000-000000000005', 1, 'Evening badminton rally',
   'Casual singles and doubles after work. All levels welcome.', 'HSR Layout', 12.9116, 77.6474, 'Play Arena, 19th Main', 1, 19, 1.5, 4,
   'connections_and_nearby', '{00000000-0000-4000-8000-000000000004}'),
  ('00000000-0000-4000-a000-000000000009', '00000000-0000-4000-8000-000000000004', 8, 'Filter coffee walk',
   'Trying two old-school darshinis and a roastery in HSR.', 'HSR Layout', 12.9116, 77.6474, '27th Main, Sector 1', 1, 17.5, 1.5, 4,
   'connections_and_nearby', '{}'),
  ('00000000-0000-4000-a000-000000000010', '00000000-0000-4000-8000-000000000001', 10, 'Indie acoustic gig',
   'Local singer-songwriter set at a cosy courtyard venue.', 'Koramangala', 12.9352, 77.6245, 'Courtyard Stage, 4th Block', 2, 19.5, 2.5, 6,
   'connections_and_nearby', '{00000000-0000-4000-8000-000000000006}'),
  ('00000000-0000-4000-a000-000000000011', '00000000-0000-4000-8000-000000000007', 9, 'Thrift & street shopping',
   'Browsing indie boutiques and thrift racks, followed by iced tea.', 'Koramangala', 12.9352, 77.6245, '80 Feet Road', 3, 16, 2.5, 4,
   'connections_and_nearby', '{}'),
  ('00000000-0000-4000-a000-000000000012', '00000000-0000-4000-8000-000000000002', 14, 'Street food crawl',
   'Dosa, chaat and kulfi stops around 27th Main.', 'HSR Layout', 12.9116, 77.6474, 'BDA Complex entrance', 3, 19, 2, 5,
   'connections_and_nearby', '{00000000-0000-4000-8000-000000000006}'),
  ('00000000-0000-4000-a000-000000000013', '00000000-0000-4000-8000-000000000005', 7, 'Agara lake morning loop',
   'Easy 18 km ride at a conversational pace.', 'BTM Layout', 12.9166, 77.6101, 'Agara Lake south gate', 5, 7, 1.5, 5,
   'connections_and_nearby', '{}'),
  ('00000000-0000-4000-a000-000000000014', '00000000-0000-4000-8000-000000000006', 11, 'Acoustic jam session',
   'Bring a guitar, ukulele, or just sing along.', 'HSR Layout', 12.9116, 77.6474, 'Terrace Studio, Sector 2', 7, 18.5, 2, 6,
   'connections_and_nearby', '{00000000-0000-4000-8000-000000000003}'),
  ('00000000-0000-4000-a000-000000000015', '00000000-0000-4000-8000-000000000003', 12, 'Late evening movie night',
   'Catching the new sci-fi release and grabbing dinner after.', 'Bellandur', 12.9304, 77.6784, 'Central Mall Multiplex', 7, 20, 3, 4,
   'connections_and_nearby', '{}'),
  ('00000000-0000-4000-a000-000000000016', '00000000-0000-4000-8000-000000000007', 13, 'Lepakshi day road trip',
   'Early start, highway breakfast, back before evening traffic.', 'Sarjapur Road', 12.9105, 77.6857, 'Iblur Junction', 8, 6, 8, 4,
   'connections_and_nearby', '{00000000-0000-4000-8000-000000000001}'),
  ('00000000-0000-4000-a000-000000000017', '00000000-0000-4000-8000-000000000001', 4, 'Catan & Wingspan night',
   'Friendly table games over hot chocolate.', 'Koramangala', 12.9352, 77.6245, 'Dice & Brew, 5th Block', 8, 19, 3, 5,
   'connections_and_nearby', '{}'),
  ('00000000-0000-4000-a000-000000000018', '00000000-0000-4000-8000-000000000008', 3, 'Midweek Texas Hold''em',
   'Friendly low-stakes game, chips and cards ready.', 'Indiranagar', 12.9784, 77.6408, '12th Main', 9, 20, 3, 6,
   'connections_and_nearby', '{00000000-0000-4000-8000-000000000003}'),
  ('00000000-0000-4000-a000-000000000019', '00000000-0000-4000-8000-000000000005', 1, 'Mixed doubles at BTM',
   'Two courts booked for 90 minutes, feather shuttles included.', 'BTM Layout', 12.9166, 77.6101, 'Smash Arena, Stage 2', 9, 18.5, 1.5, 4,
   'connections_and_nearby', '{00000000-0000-4000-8000-000000000002}'),
  ('00000000-0000-4000-a000-000000000020', '00000000-0000-4000-8000-000000000002', 8, 'Pour-over coffee tasting',
   'Single-origin tasting flight with a barista walkthrough.', 'Koramangala', 12.9352, 77.6245, 'Roast Lab, 6th Block', 10, 9.5, 2, 5,
   'connections_and_nearby', '{}'),
  ('00000000-0000-4000-a000-000000000021', '00000000-0000-4000-8000-000000000007', 6, 'Skandagiri early trek',
   'Carpool from HSR, cloud views and breakfast on the way back.', 'HSR Layout', 12.9116, 77.6474, 'HSR BDA Complex', 10, 5.5, 6.5, 5,
   'connections_and_nearby', '{00000000-0000-4000-8000-000000000005}');

insert into public.activities (id, host_id, interest_id, title, description, area_name, city, address, lat, lng,
  starts_at, ends_at, participant_limit, visibility)
select s.id, s.host, s.interest, s.title, s.description, s.area, 'Bengaluru', s.address, s.lat, s.lng,
  (date_trunc('day', now() at time zone 'Asia/Kolkata') + make_interval(days => s.day_offset)
    + make_interval(mins => (s.start_hour * 60)::int)) at time zone 'Asia/Kolkata',
  (date_trunc('day', now() at time zone 'Asia/Kolkata') + make_interval(days => s.day_offset)
    + make_interval(mins => ((s.start_hour + s.hours) * 60)::int)) at time zone 'Asia/Kolkata',
  s.lim, s.vis
from seed_activities s
on conflict (id) do nothing;

insert into public.participations (activity_id, user_id, role, status, decided_at)
select s.id, s.host, 'host', 'accepted', now() from seed_activities s
union all
select s.id, g, 'participant', 'accepted', now() from seed_activities s, unnest(s.going) g
on conflict (activity_id, user_id) do nothing;

-- One varied hosted activity per real user, to try S14 (Kabir + Meera waiting, Rohan going).
-- Each real user gets a different activity from the rotation (trek, movies, cafe, UNO, poker, etc.).
drop table if exists seed_host_templates;
create temporary table seed_host_templates (
  idx int primary key, interest smallint, title text, description text, address text,
  day_offset int, start_hour numeric, lim smallint
);

insert into seed_host_templates values
  (0, 6,  'Skandagiri sunrise trek',
   'Early carpool out of the city, cloud views at the summit, and breakfast on the way back.',
   'Pickup at main junction', 3, 4.5, 5),
  (1, 12, 'Ramayana movie night',
   'Catching the evening show together and grabbing dinner nearby afterwards.',
   'PVR IMAX', 4, 19.5, 5),
  (2, 8,  'Weekend cafe exploration',
   'Trying two third-wave roasteries and a bakery in one relaxed morning.',
   'Third Wave Coffee', 5, 10.5, 5),
  (3, 12, 'Avengers: Doomsday IMAX',
   'Center-row seats for the evening IMAX show. Meeting 20 mins early for snacks.',
   'Cinepolis IMAX', 6, 18.5, 5),
  (4, 4,  'UNO & board games night',
   'UNO, Codenames, and snacks at a cosy table. Beginners welcome!',
   'Board game cafe', 7, 19.0, 6),
  (5, 3,  'Poker Night',
   'Friendly low-stakes Texas Hold''em. Beginners welcome, I''ll explain the rules.',
   'Flat 4B, 27th Main', 5, 19.0, 5),
  (6, 1,  'Evening badminton doubles',
   'Two courts booked for 90 minutes, friendly intermediate games.',
   'Indoor Badminton Arena', 2, 19.0, 4),
  (7, 14, 'Weekend food crawl',
   'Sampling local favourites, chaat, and desserts across three stops.',
   'Main market street', 8, 18.5, 5);

-- If an earlier run created duplicate "Poker Night" rows for every real user, diversify them in place.
alter table public.activities disable trigger activities_locked;
with ranked as (
  select u.id as user_id, ((row_number() over (order by u.id) - 1) % 8)::int as idx
  from public.users u
  join auth.users a on a.id = u.id and coalesce(a.raw_app_meta_data ->> 'provider', '') <> 'seed'
  where u.onboarding_completed_at is not null
)
update public.activities act
set interest_id = t.interest,
    title = t.title,
    description = t.description,
    address = t.address,
    starts_at = (date_trunc('day', now() at time zone 'Asia/Kolkata') + make_interval(days => t.day_offset)
      + make_interval(mins => (t.start_hour * 60)::int)) at time zone 'Asia/Kolkata',
    participant_limit = t.lim
from ranked r
join seed_host_templates t on t.idx = r.idx
where act.host_id = r.user_id
  and act.title = 'Poker Night'
  and act.address = 'Flat 4B, 27th Main';
alter table public.activities enable trigger activities_locked;

with ranked as (
  select u.id as user_id, ((row_number() over (order by u.id) - 1) % 8)::int as idx
  from public.users u
  join auth.users a on a.id = u.id and coalesce(a.raw_app_meta_data ->> 'provider', '') <> 'seed'
  where u.onboarding_completed_at is not null
),
real_users as (
  select r.user_id as id, r.idx from ranked r
  where not exists (
    select 1 from public.activities x
    where x.host_id = r.user_id
      and x.title in (select title from seed_host_templates)
  )
),
created as (
  insert into public.activities (host_id, interest_id, title, description, area_name, city, address, lat, lng,
    starts_at, participant_limit, visibility)
  select r.id, t.interest, t.title, t.description,
    coalesce(u.area_name, 'HSR Layout'), 'Bengaluru', t.address, coalesce(u.lat, 12.9116), coalesce(u.lng, 77.6474),
    (date_trunc('day', now() at time zone 'Asia/Kolkata') + make_interval(days => t.day_offset)
      + make_interval(mins => (t.start_hour * 60)::int)) at time zone 'Asia/Kolkata',
    t.lim, 'connections_and_nearby'
  from real_users r
  join public.users u on u.id = r.id
  join seed_host_templates t on t.idx = r.idx
  returning id, host_id
)
insert into public.participations (activity_id, user_id, role, status, requested_at, decided_at)
select c.id, c.host_id, 'host', 'accepted', now(), now() from created c
union all
select c.id, '00000000-0000-4000-8000-000000000005', 'participant', 'accepted', now(), now() from created c
union all
select c.id, '00000000-0000-4000-8000-000000000003', 'participant', 'requested', now() - interval '2 hours', null from created c
union all
select c.id, '00000000-0000-4000-8000-000000000001', 'participant', 'requested', now() - interval '1 hour', null from created c;

drop table if exists seed_host_templates;
drop table if exists seed_activities;
