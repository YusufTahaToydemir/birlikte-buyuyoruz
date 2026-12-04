-- 0025 testleri: dondurma ve çözme. SQL Editor'de çalıştır; sonunda HER ŞEYİ GERİ ALIR.
do $$
declare a uuid; cp uuid; g jsonb; res text := ''; v_today date; v_code text; b bosses; v_hp int;
begin
  insert into setup_keys (key_hash, label) values (bb_hash('T25-KEY'), 'gametest25');
  insert into auth.users (id, instance_id, aud, role, email, encrypted_password, email_confirmed_at, raw_app_meta_data, raw_user_meta_data, created_at, updated_at)
  values (gen_random_uuid(), '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', 'g25_a@birlikte.local', 'x', now(),
    '{"provider":"email"}', '{"username":"g25_a","display_name":"Ayşe","setup_key":"T25-KEY"}', now(), now());
  select id into a from app_users where username = 'g25_a';
  select couple_id into cp from memberships where user_id = a;
  perform set_config('request.jwt.claims', json_build_object('sub', a, 'role', 'authenticated')::text, true);
  perform set_config('request.jwt.claim.sub', a::text, true);
  g := create_hero('Ayşe', 'HEALER', '{"gender":"F"}', 1);
  v_today := (g->>'today')::date;

  -- hazırlık: can 50, seri 4, dünden kalan yapılmamış gün, 5 günlük zincir, hasar almış canavar
  update heroes set hp = 50, streak = 4 where user_id = a;
  perform bb_generate_day(a, v_today - 1);
  select code into v_code from quests where user_id = a and local_date = v_today - 1 and kind = 'DAILY' limit 1;
  insert into quest_chains (user_id, code, chain, best, last_date) values (a, v_code, 5, 5, v_today - 2)
    on conflict (user_id, code) do update set chain = 5, best = 5, last_date = v_today - 2;
  b := bb_ensure_boss(cp, bb_week_start(v_today));
  update bosses set hp = hp - 100 where id = b.id returning hp into v_hp;

  -- 1) Dondur: bugün izinli, iş yapılmaz
  perform bb_freeze(cp);
  if (select frozen_at from couples where id = cp) is null then raise exception 'donmadı'; end if;
  if not (select izin from hero_days where user_id = a and local_date = v_today) then raise exception 'bugün izinli değil'; end if;
  perform bb_process_user(a);
  if (select closed from hero_days where user_id = a and local_date = v_today - 1) then raise exception 'donukken gün kapandı'; end if;
  if (select hp from heroes where user_id = a) <> 50 then raise exception 'donukken can değişti'; end if;
  res := res || E'\ndondur · bugün izinli, gün kapanmaz, can 50 ✓';

  -- 2) Bir hafta sonra çöz: donuk günler izinli ve görevsiz, can/seri/zincir aynı, canavar taşındı
  perform bb_unfreeze(cp, v_today + 7);
  if (select frozen_at from couples where id = cp) is not null then raise exception 'çözülmedi'; end if;
  if (select hp from heroes where user_id = a) <> 50 then raise exception 'can %', (select hp from heroes where user_id = a); end if;
  if (select streak from heroes where user_id = a) <> 4 then raise exception 'seri %', (select streak from heroes where user_id = a); end if;
  if (select count(*) from hero_days where user_id = a and local_date between v_today - 1 and v_today + 6 and closed and izin and hp_lost = 0) <> 8 then raise exception 'izinli günler'; end if;
  if exists (select 1 from quests where user_id = a and local_date between v_today + 1 and v_today + 6) then raise exception 'donuk güne görev'; end if;
  if (select chain from quest_chains where user_id = a and code = v_code) <> 5 or (select last_date from quest_chains where user_id = a and code = v_code) <> v_today + 6 then raise exception 'zincir'; end if;
  if (select week_start from bosses where id = b.id) <> bb_week_start(v_today + 7) or (select hp from bosses where id = b.id) <> v_hp then raise exception 'canavar taşınmadı'; end if;
  res := res || E'\nçöz · 8 gün izinli, can 50, seri 4, zincir 5, canavar yeni haftada aynı canla ✓';

  if has_function_privilege('authenticated', 'bb_freeze(uuid)', 'execute') or has_function_privilege('authenticated', 'bb_unfreeze(uuid, date)', 'execute') then raise exception 'fazla yetki'; end if;
  raise exception E'TÜM TESTLER GEÇTİ (geri alındı):%', res;
end $$;
