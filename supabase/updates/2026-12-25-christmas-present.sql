-- christmas-present (2026-12-25). Paste into Supabase > SQL Editor > Run. Safe to run more than once.
-- A Christmas present: 20 tokens for every approved student, once each, with a notification.
-- Running it again pays nobody twice; students approved since the last run get theirs then.
-- Tokens go to the Roblox mini-games, or turn into coins in the shop. No UPDATE or DELETE.
do $$
declare
  tutor uuid := (select id from profiles where role = 'tutor' and status = 'approved' order by created_at limit 1);
  s record; paid int; n int := 0;
begin
  for s in select id from profiles where role = 'student' and status = 'approved' loop
    insert into token_ledger(user_id, request_id, source, amount, requested, base, note, created_by)
    values (s.id, 'tutor-grant:christmas-present-2026', 'tutor_grant', 20, 20, 20, 'Merry Christmas! A present from your tutor.', tutor)
    on conflict (user_id, request_id) do nothing;
    get diagnostics paid = row_count;
    if paid > 0 then
      perform notify(s.id, '🎁 Merry Christmas! +20 tokens',
        'A present from your tutor. Use them in the Roblox mini-games, or turn them into coins in the shop.', '/shop');
      n := n + 1;
    end if;
  end loop;
  raise notice 'Christmas present: 20 tokens each for % student(s) this run', n;
end $$;

-- ================================================================ check: the last result shows who has the present
select count(*) as students_with_present, coalesce(sum(amount), 0) as tokens_given,
  (select count(*) from profiles where role = 'student' and status = 'approved') as approved_students
from token_ledger where request_id = 'tutor-grant:christmas-present-2026';
