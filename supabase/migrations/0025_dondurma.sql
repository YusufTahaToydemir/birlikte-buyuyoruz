-- 0025: Oyunu dondurma (kullanıcı isteği, 4 Aralık 2026).
-- Donmuş çiftte zaman işlemez: gün üretilmez ve kapanmaz (hasar yok), haftalar ve sezon değerlendirilmez,
-- akşam hatırlatması gitmez (dondurulan gün izinli sayılır).
-- Çözülünce donuk günler izinli ve görevsiz kapanır: can, seri ve görev zincirleri korunur; yarım kalan canavar yeni haftaya taşınır.
-- Yalnızca SQL Editor'den: select bb_freeze('<couple_id>');  ...  select bb_unfreeze('<couple_id>');
-- Test: supabase/tests/dondurma.sql

alter table couples add column if not exists frozen_at timestamptz;

create or replace function bb_freeze(p_couple uuid) returns void
language plpgsql security definer set search_path = public as $$
declare c couples;
begin
  select * into c from couples where id = p_couple for update;
  if c.id is null then raise exception 'NOT_FOUND'; end if;
  if c.frozen_at is not null then return; end if;
  update couples set frozen_at = now() where id = p_couple;
  update hero_days d set izin = true from memberships m
    where m.couple_id = p_couple and m.ended_at is null and d.user_id = m.user_id
      and d.local_date = bb_local_date(now(), c.timezone) and not d.closed;
end $$;

-- p_today yalnızca test için (varsayılan: çiftin bugünü)
create or replace function bb_unfreeze(p_couple uuid, p_today date default null) returns void
language plpgsql security definer set search_path = public as $$
declare c couples; v_today date; v_from date; v_ws date; m record; d date;
begin
  select * into c from couples where id = p_couple for update;
  if c.id is null or c.frozen_at is null then return; end if;
  v_today := coalesce(p_today, bb_local_date(now(), c.timezone));
  v_from := bb_local_date(c.frozen_at, c.timezone);
  for m in select user_id from memberships where couple_id = p_couple and ended_at is null loop
    update hero_days set izin = true where user_id = m.user_id and not closed and local_date < v_today;
    for d in select local_date from hero_days where user_id = m.user_id and not closed and local_date < v_today order by local_date loop
      perform bb_close_day(m.user_id, d);
    end loop;
    insert into hero_days (user_id, local_date, difficulty, izin, closed)
      select m.user_id, g::date, h.difficulty, true, true
      from heroes h, generate_series((select max(local_date) + 1 from hero_days where user_id = m.user_id), v_today - 1, interval '1 day') g
      where h.user_id = m.user_id
    on conflict do nothing;
    update quest_chains set last_date = v_today - 1 where user_id = m.user_id and last_date >= v_from - 1 and last_date < v_today - 1;
  end loop;
  v_ws := bb_week_start(v_today);
  update bosses set week_start = v_ws
    where couple_id = p_couple and week_start = bb_week_start(v_from) and week_start < v_ws and defeated_at is null
      and not exists (select 1 from bosses b2 where b2.couple_id = p_couple and b2.week_start = v_ws);
  update couples set frozen_at = null where id = p_couple;
  for m in select user_id from memberships where couple_id = p_couple and ended_at is null loop
    perform bb_process_user(m.user_id);
  end loop;
end $$;

-- 0005'teki bb_process_user; tek fark: donmuş çiftte hiçbir şey yapmaz
create or replace function bb_process_user(p_user uuid) returns void
language plpgsql security definer set search_path = public as $$
declare c couples; v_today date; v_start date; d date; r record;
begin
  if not exists (select 1 from heroes where user_id = p_user) then return; end if;
  c := bb_couple_of(p_user);
  if c.id is null or c.frozen_at is not null then return; end if; -- 0025: donmuş çiftte zaman işlemez
  v_today := bb_local_date(now(), c.timezone);
  select coalesce(max(local_date) + 1, v_today) into v_start from hero_days where user_id = p_user;
  if v_start < v_today - 14 then v_start := v_today - 14; end if;
  d := v_start;
  while d <= v_today loop
    perform bb_generate_day(p_user, d);
    d := d + 1;
  end loop;
  for r in select local_date from hero_days where user_id = p_user and not closed and local_date < v_today order by local_date loop
    perform bb_close_day(p_user, r.local_date);
  end loop;
  perform bb_process_weeks(p_user, v_today);
  perform bb_ensure_boss(c.id, bb_week_start(v_today));
  perform bb_check_achievements(p_user);
end $$;

-- 0010'daki bb_run_jobs; tek fark: donmuş çiftin sezonu kapanmaz
create or replace function bb_run_jobs() returns int
language plpgsql security definer set search_path = public as $$
declare u record; n int := 0; cpl record;
begin
  for u in select m.user_id from memberships m join heroes h on h.user_id = m.user_id where m.ended_at is null loop
    begin
      perform bb_process_user(u.user_id);
      n := n + 1;
    exception when others then
      insert into audit_events (actor_id, event_type) values (u.user_id, 'JOB_ERROR:' || left(sqlerrm, 80));
    end;
  end loop;
  for cpl in select id from couples where status = 'ACTIVE' and frozen_at is null loop
    begin perform bb_close_seasons(cpl.id);
    exception when others then insert into audit_events (actor_id, event_type) values (null, 'SEASON_ERROR:' || left(sqlerrm, 80)); end;
  end loop;
  update ticket_redemptions r set status = 'EXPIRED', resolved_at = now() where r.status = 'REQUESTED' and r.expires_at <= now();
  update tickets tk set status = 'AVAILABLE' where tk.status = 'REQUESTED' and not exists (select 1 from ticket_redemptions r where r.ticket_id = tk.id and r.status = 'REQUESTED');
  update duels set status = 'EXPIRED' where status = 'OPEN' and expires_at <= now();
  delete from idempotency_records where expires_at < now();
  return n;
end $$;

revoke all on function bb_freeze(uuid), bb_unfreeze(uuid, date) from public, anon, authenticated;

select 'dondurma ok' as result;
