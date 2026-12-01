-- Season 1 start fix (1 Dec 2026). Paste into Supabase > SQL Editor > Run. Safe to run more than once.
-- Fix: Season 1 stuck on "upcoming" (1 Dec 2026).
-- Supabase blocks UPDATE without a WHERE clause when a function is called from the site (pg-safeupdate),
-- so the ranked reset inside season_tick failed and the season never switched on. Same reset, now with a WHERE.
create or replace function season_tick() returns void
language plpgsql security definer set search_path = public as $$
declare s seasons%rowtype; nxt_start timestamptz; nxt_end timestamptz; guard int := 0;
begin
  loop
    guard := guard + 1; exit when guard > 6;
    select * into s from seasons where status = 'active' and ends_at <= now() order by number limit 1 for update skip locked;
    if found then
      perform season_award(s.id);
      update seasons set status = 'ended' where id = s.id;
      if not exists (select 1 from seasons where number = s.number + 1) then
        -- next season: from the end of this one to the end of the following month (Mauritius time)
        nxt_start := s.ends_at + interval '1 second';
        nxt_end := ((date_trunc('month', (nxt_start at time zone 'Indian/Mauritius') + interval '1 day') + interval '1 month' - interval '1 second')
                    at time zone 'Indian/Mauritius');
        if nxt_end - nxt_start < interval '20 days' then   -- too short: run to the end of the month after
          nxt_end := ((date_trunc('month', (nxt_start at time zone 'Indian/Mauritius') + interval '1 day') + interval '2 months' - interval '1 second')
                      at time zone 'Indian/Mauritius');
        end if;
        insert into seasons(number, name, starts_at, ends_at) values (s.number + 1, 'Season ' || (s.number + 1), nxt_start, nxt_end);
      end if;
      continue;
    end if;
    select * into s from seasons where status = 'upcoming' and starts_at <= now() order by number limit 1 for update skip locked;
    if found then
      update seasons set status = 'active' where id = s.id;
      update profiles set rating = 1000, ranked_played = 0, ranked_wins = 0
        where rating is distinct from 1000 or ranked_played <> 0 or ranked_wins <> 0;   -- fresh ranked ladder each season
      continue;
    end if;
    exit;
  end loop;
end $$;
revoke all on function season_tick() from public, anon;
grant execute on function season_tick() to authenticated, service_role;

-- switch Season 1 on right now
select season_tick();
select number, name, status, starts_at, ends_at from seasons order by number;
