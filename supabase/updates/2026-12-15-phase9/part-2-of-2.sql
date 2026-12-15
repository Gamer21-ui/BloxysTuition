-- phase9 (2026-12-15). Paste into Supabase > SQL Editor > Run. Safe to run more than once.
-- Part 2 of 2: run the parts in order.

-- after a month ends: its most-voted item goes into the shop (ties: the cheaper, then the first by name). Idempotent.
create or replace function shop_vote_tick() returns int
language plpgsql security definer set search_path = public as $$
declare m date; win record; n int := 0;
begin
  for m in select distinct month from shop_vote_items c
           where month < month_local() and not exists (select 1 from shop_vote_results r where r.month = c.month) order by 1 loop
    select s.id, s.name, count(v.user_id)::int as votes into win
    from shop_vote_items c join shop_items s on s.id = c.item_id left join shop_votes v on v.month = c.month and v.item_id = c.item_id
    where c.month = m group by s.id, s.name, s.price order by count(v.user_id) desc, s.price, s.name limit 1;
    if win.votes = 0 then
      insert into shop_vote_results(month, item_id, votes) values (m, null, 0) on conflict do nothing;
      continue;
    end if;
    insert into shop_vote_results(month, item_id, votes) values (m, win.id, win.votes) on conflict do nothing;
    if not found then continue; end if;
    update shop_items set active = true where id = win.id;
    perform notify(p.id, '🛍️ New in the shop', win.name || ' won the vote and is in the shop now.', '/shop')
    from profiles p where p.status = 'approved' and p.role = 'student';
    n := n + 1;
  end loop;
  return n;
end $$;

create or replace function game_api_version() returns int language sql immutable as $$ select 5 $$;

-- ================================================================ who may call what
do $$ declare f text; begin
  foreach f in array array['grant_milestone(uuid,text)', 'track_info(uuid)', 'track_tick()', 'weekly_study_xp(uuid)', 'board_table(text)',
                           'game_leaderboard(text,integer,bigint)', 'game_track(bigint)', 'game_tycoon_complete(bigint)'] loop
    execute format('revoke all on function %s from public, anon, authenticated', f);
    execute format('grant execute on function %s to service_role', f);
  end loop;
  foreach f in array array['shop_vote(uuid)', 'shop_vote_state()', 'shop_vote_tick()'] loop
    execute format('revoke all on function %s from public, anon', f);
    execute format('grant execute on function %s to authenticated, service_role', f);
  end loop;
end $$;
