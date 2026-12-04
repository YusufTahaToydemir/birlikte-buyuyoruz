-- 0024: Bayılan kahraman artık canının yarısıyla değil, azami canının %10'uyla kalkar (en az 1). Kullanıcı isteği, 4 Aralık 2026.
-- Sorun: hiç görev yapmayan kahraman bayılıp yarı canla dönünce, görev yapıp hiç bayılmayan eşinden daha çok canla kalabiliyordu.
-- Altın kaybı (%10) aynı; boş günler sürdükçe her gece yeniden bayılır ve altın kaybeder. Mevcut canlara dokunulmaz.
-- bb_close_day 0015'tekiyle aynı; tek fark bayılma satırı. Test: supabase/tests/game_v2.sql

create or replace function bb_close_day(p_user uuid, p_date date) returns void
language plpgsql security definer set search_path = public as $$
declare
  hd hero_days; h heroes; v_missed int; v_total int; v_dmg int; v_lost_gold int; v_partner uuid; pd hero_days; c couples; b bosses; q record; v_cgold int;
  cfg jsonb := (select value from app_config where key = 'game');
begin
  select * into hd from hero_days where user_id = p_user and local_date = p_date for update;
  if hd.user_id is null or hd.closed then return; end if;
  select count(*) filter (where not done), count(*) into v_missed, v_total from quests where user_id = p_user and local_date = p_date and kind = 'DAILY' and not hidden;
  select * into h from heroes where user_id = p_user for update;
  v_dmg := 0;
  if not hd.izin and v_missed > 0 then
    v_dmg := greatest(1, round(v_missed * (bb_diff(hd.difficulty)->>'damage')::numeric * (1 - 0.08 * coalesce((h.equipped->>'armor')::int, 0))))::int;
    if hd.event = 'BOSS_RAGE' then v_dmg := v_dmg * 2; end if;
  end if;
  update hero_days set closed = true, all_done = (v_missed = 0 and v_total > 0), hp_lost = v_dmg where user_id = p_user and local_date = p_date returning * into hd;
  if hd.izin then
    null;
  elsif hd.all_done then
    update heroes set streak = streak + 1, best_streak = greatest(best_streak, streak + 1) where user_id = p_user;
  else
    update inventory set qty = qty - 1 where user_id = p_user and item_key = 'streak_shield' and qty > 0;
    if found and h.streak > 0 then
      insert into hero_log (user_id, kind) values (p_user, 'SHIELD');
      perform bb_event(p_user, 'STREAK_SAVED', jsonb_build_object('streak', h.streak, 'date', p_date));
    else
      if found then update inventory set qty = qty + 1 where user_id = p_user and item_key = 'streak_shield'; end if;
      update heroes set streak = 0 where user_id = p_user;
    end if;
  end if;
  for q in select code, done, hidden from quests where user_id = p_user and local_date = p_date and kind = 'DAILY' loop
    perform bb_chain_update(p_user, q.code, q.done, hd.izin or q.hidden, p_date);
  end loop;
  if v_dmg > 0 then
    update heroes set hp = hp - v_dmg where user_id = p_user returning * into h;
    insert into hero_log (user_id, kind, hp) values (p_user, 'MISSED', -v_dmg);
    perform bb_event(p_user, 'DAY_DAMAGE', jsonb_build_object('missed', v_missed, 'hp', v_dmg, 'date', p_date, 'rage', hd.event = 'BOSS_RAGE'));
    if h.hp <= 0 then
      v_lost_gold := floor(h.gold * 0.1)::int;
      update heroes set hp = greatest(1, bb_user_max_hp(p_user) / 10), gold = gold - v_lost_gold where user_id = p_user;
      insert into hero_log (user_id, kind, gold) values (p_user, 'FAINT', -v_lost_gold);
      perform bb_event(p_user, 'FAINT', jsonb_build_object('gold', v_lost_gold));
    end if;
  end if;
  v_partner := bb_partner_of(p_user);
  if hd.all_done and v_partner is not null then
    select * into pd from hero_days where user_id = v_partner and local_date = p_date;
    c := bb_couple_of(p_user);
    if pd.closed and pd.all_done then
      insert into couple_combos (couple_id, local_date) values (c.id, p_date) on conflict do nothing;
      if found then
        v_cgold := (cfg->>'comboGold')::int * case when hd.event = 'COMBO_DAY' then 2 else 1 end;
        update heroes set gold = gold + v_cgold where user_id in (p_user, v_partner);
        insert into hero_log (user_id, kind, gold) values (p_user, 'COMBO', v_cgold), (v_partner, 'COMBO', v_cgold);
        select * into b from bosses where couple_id = c.id and week_start = bb_week_start(p_date) for update;
        if b.id is not null and b.defeated_at is null then
          insert into boss_hits (boss_id, user_id, kind, damage) values (b.id, null, 'COMBO', least(b.hp, (cfg->>'comboDamage')::int));
          update bosses set hp = greatest(0, hp - (cfg->>'comboDamage')::int) where id = b.id returning * into b;
          if b.hp = 0 then perform bb_defeat_boss(b.id); end if;
        end if;
        perform bb_event(p_user, 'COMBO', jsonb_build_object('gold', v_cgold, 'damage', (cfg->>'comboDamage')::int));
        perform bb_event(v_partner, 'COMBO', jsonb_build_object('gold', v_cgold, 'damage', (cfg->>'comboDamage')::int));
      end if;
    end if;
  end if;
end $$;

select 'bayılma %10 ok' as result;
