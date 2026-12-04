-- 0024 testleri: bayılan kahraman azami canının %10'uyla kalkar, altının %10'unu kaybeder. SQL Editor'de çalıştır; sonunda HER ŞEYİ GERİ ALIR.
do $$
declare a uuid; g jsonb; res text := ''; v_today date; v_max int;
begin
  insert into setup_keys (key_hash, label) values (bb_hash('T24-KEY'), 'gametest24');
  insert into auth.users (id, instance_id, aud, role, email, encrypted_password, email_confirmed_at, raw_app_meta_data, raw_user_meta_data, created_at, updated_at)
  values (gen_random_uuid(), '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', 'g24_a@birlikte.local', 'x', now(),
    '{"provider":"email"}', '{"username":"g24_a","display_name":"Ayşe","setup_key":"T24-KEY"}', now(), now());
  select id into a from app_users where username = 'g24_a';
  perform set_config('request.jwt.claims', json_build_object('sub', a, 'role', 'authenticated')::text, true);
  perform set_config('request.jwt.claim.sub', a::text, true);
  g := create_hero('Ayşe', 'HEALER', '{"gender":"F"}', 1);
  v_today := (g->>'today')::date;
  v_max := bb_user_max_hp(a);

  -- 1) Boş gün canı sıfırın altına indirir: azami canın %10'u, altının %10'u gider
  update heroes set hp = 5, gold = 200 where user_id = a;
  perform bb_close_day(a, v_today);
  if (select hp from heroes where user_id = a) <> greatest(1, v_max / 10) then raise exception 'bayılma canı % (azami %)', (select hp from heroes where user_id = a), v_max; end if;
  if (select gold from heroes where user_id = a) <> 180 then raise exception 'bayılma altını %', (select gold from heroes where user_id = a); end if;
  if not exists (select 1 from hero_log where user_id = a and kind = 'FAINT') then raise exception 'bayılma kaydı yok'; end if;
  res := res || E'\nbayılma · can ' || (v_max / 10) || ' (azami ' || v_max || '), altın 200 → 180 ✓';

  -- 2) Bayılmayan kahraman yalnızca hasar alır
  perform bb_generate_day(a, v_today + 1);
  update heroes set hp = v_max where user_id = a;
  perform bb_close_day(a, v_today + 1);
  if (select hp from heroes where user_id = a) <> v_max - (select hp_lost from hero_days where user_id = a and local_date = v_today + 1) then raise exception 'normal hasar %', (select hp from heroes where user_id = a); end if;
  res := res || E'\nbayılmadan · yalnızca hasar ✓';

  raise exception E'TÜM TESTLER GEÇTİ (geri alındı):%', res;
end $$;
