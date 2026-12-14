-- roblox-game-link (2026-12-14). Paste into Supabase > SQL Editor > Run. Safe to run more than once.
-- Part 2 of 2: run the parts in order.

do $$ declare f text; begin
  foreach f in array array['game_today(uuid)', 'game_profile(bigint)', 'game_redeem_link(text,bigint)',
                           'game_questions(bigint,int)', 'game_record(bigint,text,text,boolean,jsonb)', 'deck_add_mistake(uuid,uuid)'] loop
    execute format('grant execute on function %s to service_role', f);
  end loop;
end $$;
