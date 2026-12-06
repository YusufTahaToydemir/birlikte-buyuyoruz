-- 0026: canavar canı kişi başı 1260 → 840 (üçte bir az). Az görevli haftalarda da canavar düşebilsin.
-- Hasar katsayısı (bossDailyDamage = 300) ve öfke evresi (son %25 yarım hasar) değişmez. SQL Editor'de bir kez çalıştır.

-- bb_ensure_boss: 0015 kopyası, yalnızca katsayı 0.6 → 0.4
create or replace function bb_ensure_boss(p_couple uuid, p_week date) returns bosses
language plpgsql security definer set search_path = public as $$
declare b bosses; v_hp int; v_list jsonb := (select value->'bosses' from app_config where key = 'game'); v_idx int; v_pick jsonb;
  v_per int := round(coalesce(((select value from app_config where key = 'game')->>'bossDailyDamage')::numeric, 300) * 7 * 0.4)::int;
begin
  select * into b from bosses where couple_id = p_couple and week_start = p_week;
  if b.id is not null then return b; end if;
  select count(*) * v_per into v_hp from memberships m join heroes h on h.user_id = m.user_id where m.couple_id = p_couple and m.ended_at is null;
  v_hp := greatest(300, v_hp);
  v_idx := (extract(week from p_week)::int) % jsonb_array_length(v_list);
  v_pick := v_list->v_idx;
  insert into bosses (couple_id, week_start, boss_key, name, max_hp, hp) values (p_couple, p_week, v_pick->>'key', v_pick->>'name', v_hp, v_hp)
    on conflict (couple_id, week_start) do nothing;
  select * into b from bosses where couple_id = p_couple and week_start = p_week;
  return b;
end $$;

-- Bu haftanın yenilmemiş canavarları yeni ölçeğe oranla taşınır (kalan can yüzdesi korunur; tekrar çalıştırmak zararsız)
update bosses b set hp = greatest(1, round(b.hp::numeric * m.nh / b.max_hp))::int, max_hp = m.nh
from (select m.couple_id, greatest(300, count(*) * 840)::int nh from memberships m join heroes h on h.user_id = m.user_id where m.ended_at is null group by m.couple_id) m
where m.couple_id = b.couple_id and b.defeated_at is null and b.week_start >= current_date - 6 and b.max_hp > 0;
