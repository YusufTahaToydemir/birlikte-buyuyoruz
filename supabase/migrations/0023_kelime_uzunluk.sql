-- 0023: Günün Kelimesi 5, 6 ya da 7 harfli. Uzunluk her gün çifte göre rastgele seçilir (eşit olasılık);
-- o çifte daha önce çıkmamış kelimeler önceliklidir. Testler: supabase/tests/progression_games.sql

insert into word_list (word)
select w from unnest(string_to_array(
  -- 6 harf (267)
  'TOPRAK,YAPRAK,YAĞMUR,RÜZGAR,ŞELALE,VOLKAN,KUMSAL,SÜMBÜL,ORKİDE,ZAMBAK,NERGİS,MAĞARA,YILDIZ,ŞİMŞEK,MEVSİM,KIRAĞI,MELTEM,AKARSU,KAYNAK,BOZKIR,KÖRFEZ,KAPLAN,LEOPAR,ZÜRAFA,MAYMUN,TAVŞAN,SİNCAP,KUNDUZ,TİMSAH,BÜLBÜL,YENGEÇ,BALİNA,KARTAL,ATMACA,LEYLEK,KEKLİK,CEYLAN,KARACA,BUZAĞI,KISRAK,YARASA,BAYKUŞ,PANTER,ALPAKA,SANSAR,PORSUK,LEVREK,ÇİPURA,PIRASA,LAHANA,BULGUR,KÜNEFE,REVANİ,SÜTLAÇ,KAYISI,KARPUZ,ZEYTİN,PEYNİR,YOĞURT,POĞAÇA,SALATA,PEKMEZ,FINDIK,FISTIK,TARÇIN,KİMYON,ŞERBET,BUĞDAY,ÇAVDAR,PİRİNÇ,TUZLUK,MUTFAK,KOLTUK,KANEPE,YASTIK,YORGAN,ÇARŞAF,MUMLUK,ŞAMDAN,SÜZGEÇ,BARDAK,FİNCAN,DEMLİK,SÜRAHİ,PASPAS,TERLİK,BALKON,BODRUM,ŞÖMİNE,TAKVİM,DEFTER,CETVEL,PERGEL,SÖZLÜK,GAZETE,MEKTUP,KARDEŞ,AĞABEY,ENİŞTE,BALDIZ,DOKTOR,AVUKAT,BERBER,BAKKAL,ÇİFTÇİ,RESSAM,GARSON,KAPTAN,ECZACI,SULTAN,BÜYÜCÜ,KORSAN,GEZGİN,SEVİNÇ,ŞEFKAT,ADALET,TEVAZU,RAHMET,HİKMET,İBADET,CENNET,SADAKA,KURBAN,BAYRAM,KANDİL,TESBİH,MİNARE,MİHRAP,MİNBER,ABDEST,CEMAAT,SÜNNET,AHİRET,ŞÜKRAN,MİNNET,HASRET,HEDİYE,BAŞARI,GAYRET,HİKAYE,DESTAN,EFSANE,MELODİ,KONSER,SİNEMA,HEYKEL,KÜLTÜR,ALFABE,KELİME,KALKAN,MİĞFER,MIZRAK,HANÇER,TILSIM,HAZİNE,SANDIK,HARİTA,PUSULA,DÜRBÜN,MEŞALE,ZİNDAN,MACERA,OYUNCU,FUTBOL,YÜZÜCÜ,KOŞUCU,DOMİNO,MİSKET,KASABA,MEYDAN,MARKET,DÜKKAN,MAĞAZA,OTOBÜS,SANDAL,KAMYON,İSKELE,REHBER,TURİST,OTOYOL,KAVŞAK,TRAFİK,ECZANE,MESCİT,GÖMLEK,ELBİSE,KRAVAT,PAPYON,MENDİL,GÖZLÜK,CÜZDAN,PİJAMA,TİŞÖRT,KADİFE,DANTEL,YÜKSÜK,NEŞELİ,AKILLI,TEMBEL,CÖMERT,KORKAK,YÜKSEK,PARLAK,RENKLİ,ÖNEMLİ,FARKLI,BENZER,SESSİZ,SAĞLAM,YORGUN,UYKULU,DÜRÜST,DAKİKA,SANİYE,TEMMUZ,ARALIK,İKİNDİ,GÜNDÜZ,YÜZYIL,GEÇMİŞ,ALTMIŞ,YETMİŞ,SEKSEN,DOKSAN,MİLYON,MİLYAR,PARMAK,DİRSEK,KİRPİK,TIRNAK,YUMRUK,BÖBREK,BOSTAN,TERAZİ,KANTAR,TERMOS,MATARA,KİBRİT,ÇAKMAK,MANGAL,PİKNİK,AKASYA,KAKTÜS,ANANAS,PANCAR,KAYMAK,GÜLLAÇ,PUDİNG,KAMPÜS,BENZİN,LASTİK,KAYKAY,KLAVYE,YAZICI,KAMERA,PARFÜM,MİSVAK,SAADET,TAKDİR,TEBRİK,ÖZVERİ,İYİLİK,METEOR,UZAYLI,CİVCİV,MERCAN,JAGUAR' || ',' ||
  -- 7 harf (170)
  'FIRTINA,OKYANUS,PAPATYA,MENEKŞE,YASEMİN,LAVANTA,KAYALIK,GEZEGEN,SAĞANAK,GÖKYÜZÜ,KURBAĞA,PAPAĞAN,KANARYA,KARINCA,KELEBEK,AHTAPOT,PENGUEN,ÖRÜMCEK,ÇEKİRGE,SOLUCAN,KANGURU,İSTAKOZ,KARİDES,PALAMUT,USKUMRU,DOMATES,PATATES,ISPANAK,BROKOLİ,BEZELYE,FASULYE,MAKARNA,BAKLAVA,KADAYIF,ŞEFTALİ,MUŞMULA,AHUDUDU,YUMURTA,KAVURMA,GÖZLEME,SANDVİÇ,LEBLEBİ,KESTANE,DEREOTU,BİSKÜVİ,PENCERE,ÇEKMECE,TENCERE,SÜPÜRGE,ÇAMAŞIR,KİREMİT,ANAHTAR,TELEFON,GÖRÜMCE,ARKADAŞ,DOSTLUK,MİSAFİR,ÖĞRENCİ,HEMŞİRE,FIRINCI,BALIKÇI,DEMİRCİ,KUYUMCU,DENİZCİ,POSTACI,KRALİÇE,PRENSES,ŞÖVALYE,PADİŞAH,KOMUTAN,EJDERHA,CANAVAR,HAYALET,NİŞANLI,SEVGİLİ,İHTİYAR,CESARET,SADAKAT,NEZAKET,BEREKET,RAMAZAN,TERAVİH,SECCADE,İMTİHAN,HEYECAN,KAHKAHA,GÜLÜCÜK,SÜRPRİZ,ARMAĞAN,ÇALIŞMA,ÖĞRENME,BİLMECE,BULMACA,OYUNCAK,TİYATRO,FELSEFE,YENİLGİ,GANİMET,MADALYA,YARIŞMA,TURNUVA,SATRANÇ,BİLARDO,UÇURTMA,MAHALLE,LOKANTA,KARAVAN,TRAMVAY,TRAKTÖR,SEYAHAT,HASTANE,ELDİVEN,ŞEMSİYE,BİLEZİK,FERMUAR,HÜZÜNLÜ,SEVİMLİ,SABIRLI,KIRMIZI,TURUNCU,TURKUAZ,EFLATUN,DEĞERLİ,GÜRÜLTÜ,YUMUŞAK,MERAKLI,GURURLU,UTANGAÇ,SAYGILI,HAZİRAN,AĞUSTOS,GELECEK,İSKELET,KAPLICA,ORMANCI,KUMBARA,PAZARCI,TESTERE,PASTANE,MANZARA,ÇİFTLİK,ÇİÇEKÇİ,İLKOKUL,DİPLOMA,KOZALAK,IHLAMUR,MANOLYA,BEGONYA,ORTANCA,NİLÜFER,ZERDALİ,AVOKADO,KARADUT,ENGİNAR,KEREVİZ,TULUMBA,ASANSÖR,OTOPARK,ÇERÇEVE,KOLONYA,MÜBAREK,SELAMET,FEDAKAR,EVLİLİK,GALAKSİ,YÖRÜNGE,BUZDAĞI,KARTOPU,PELİKAN,HAMSTER',
  ',')) as w
on conflict do nothing;

create or replace function bb_word_game(p_couple uuid, p_date date) returns word_games
language plpgsql security definer set search_path = public as $$
declare w word_games;
begin
  select * into w from word_games where couple_id = p_couple and local_date = p_date;
  if w.couple_id is not null then return w; end if;
  insert into word_games (couple_id, local_date, word)
    select p_couple, p_date, wl.word from word_list wl
    where char_length(wl.word) = 5 + get_byte(decode(md5(p_couple::text || p_date::text), 'hex'), 0) % 3
    order by exists (select 1 from word_games g where g.couple_id = p_couple and g.word = wl.word),
      md5(p_couple::text || p_date::text || wl.word)
    limit 1
  on conflict do nothing;
  select * into w from word_games where couple_id = p_couple and local_date = p_date;
  return w;
end $$;

-- G = doğru yer, Y = kelimede var, B = yok (tekrarlı harfler doğru sayılır)
create or replace function bb_word_score(p_guess text, p_word text) returns text
language plpgsql immutable as $$
declare res text[] := array_fill('B'::text, array[char_length(p_word)]); cnt jsonb := '{}'::jsonb; i int; ch text;
begin
  for i in 1..char_length(p_word) loop
    if substr(p_guess, i, 1) = substr(p_word, i, 1) then res[i] := 'G';
    else ch := substr(p_word, i, 1); cnt := jsonb_set(cnt, array[ch], to_jsonb(coalesce((cnt->>ch)::int, 0) + 1)); end if;
  end loop;
  for i in 1..char_length(p_word) loop
    if res[i] <> 'G' then
      ch := substr(p_guess, i, 1);
      if coalesce((cnt->>ch)::int, 0) > 0 then
        res[i] := 'Y'; cnt := jsonb_set(cnt, array[ch], to_jsonb((cnt->>ch)::int - 1));
      end if;
    end if;
  end loop;
  return array_to_string(res, '');
end $$;

create or replace function word_guess(p_word text) returns jsonb
language plpgsql security definer set search_path = public as $$
declare u uuid := bb_current_user(); c couples; v_today date; w word_games; g text := trim(coalesce(p_word, '')); r text; n int; v_mine int;
  v_partner uuid; v_xp int; v_gold int; v_win boolean;
begin
  v_partner := bb_partner_of(u);
  if v_partner is null then raise exception 'NO_PARTNER'; end if;
  if g !~ '^[A-ZÇĞİÖŞÜ]{5,7}$' then raise exception 'INVALID_WORD'; end if;
  c := bb_couple_of(u);
  v_today := bb_local_date(now(), c.timezone);
  perform bb_word_game(c.id, v_today);
  select * into w from word_games where couple_id = c.id and local_date = v_today for update;
  if w.finished then raise exception 'INVALID_STATE'; end if;
  select count(*) into v_mine from jsonb_array_elements(w.guesses) x where x->>'by' = u::text;
  if v_mine >= 3 then raise exception 'NO_GUESSES_LEFT'; end if;
  if char_length(g) <> char_length(w.word) then raise exception 'INVALID_WORD'; end if;
  r := bb_word_score(g, w.word);
  v_win := r = repeat('G', char_length(w.word));
  n := jsonb_array_length(w.guesses) + 1;
  update word_games set guesses = guesses || jsonb_build_array(jsonb_build_object('by', u, 'word', g, 'res', r, 'at', now())),
      solved = v_win, finished = (v_win or n >= 6)
    where couple_id = c.id and local_date = v_today returning * into w;
  if w.solved then
    v_xp := 15 + 8 * (7 - n); v_gold := 10 + 5 * (7 - n);
    perform bb_grant(u, 'WORD', v_xp, v_gold);
    perform bb_grant(v_partner, 'WORD', v_xp, v_gold);
    perform bb_event(v_partner, 'WORD_SOLVED', jsonb_build_object('word', w.word, 'tries', n, 'xp', v_xp, 'gold', v_gold), u);
    perform bb_check_achievements(u); perform bb_check_achievements(v_partner);
  elsif w.finished then
    perform bb_event(v_partner, 'WORD_FAILED', jsonb_build_object('word', w.word), u);
  else
    perform bb_event(v_partner, 'WORD_GUESS', jsonb_build_object('res', r, 'left', 3 - (select count(*) from jsonb_array_elements(w.guesses) x where x->>'by' = v_partner::text)), u);
  end if;
  return get_games();
end $$;

create or replace function word_hint() returns jsonb
language plpgsql security definer set search_path = public as $$
declare u uuid := bb_current_user(); c couples; v_partner uuid; v_today date; w word_games; h heroes; v_pos int; g jsonb; v_cost int := 10;
begin
  v_partner := bb_partner_of(u);
  if v_partner is null then raise exception 'NO_PARTNER'; end if;
  c := bb_couple_of(u);
  v_today := bb_local_date(now(), c.timezone);
  w := bb_word_game(c.id, v_today);
  select * into w from word_games where couple_id = c.id and local_date = v_today for update;
  if w.finished then raise exception 'INVALID_STATE'; end if;
  if jsonb_array_length(w.hints) >= 2 then raise exception 'DAILY_LIMIT'; end if;
  select * into h from heroes where user_id = u for update;
  if h.gold < v_cost then raise exception 'INSUFFICIENT_GOLD'; end if;
  -- açığa çıkmamış ilk konum (yeşil harf ya da önceki ipucu değil)
  v_pos := null;
  for i in 1..char_length(w.word) loop
    if not exists (select 1 from jsonb_array_elements(w.guesses) ge where substr(ge->>'res', i, 1) = 'G')
       and not exists (select 1 from jsonb_array_elements(w.hints) x where (x->>'pos')::int = i) then v_pos := i; exit; end if;
  end loop;
  if v_pos is null then raise exception 'INVALID_STATE'; end if;
  update heroes set gold = gold - v_cost where user_id = u;
  insert into hero_log (user_id, kind, gold) values (u, 'HINT', -v_cost);
  update word_games set hints = hints || jsonb_build_object('pos', v_pos, 'letter', substr(w.word, v_pos, 1), 'by', u) where couple_id = c.id and local_date = v_today;
  perform bb_event(v_partner, 'WORD_HINT', jsonb_build_object('pos', v_pos, 'letter', substr(w.word, v_pos, 1)), u);
  return get_games();
end $$;

-- 0009'daki get_games; tek fark: word.length (istemci kutu sayısını buradan bilir)
create or replace function get_games() returns jsonb
language plpgsql security definer set search_path = public as $$
declare u uuid := bb_current_user(); c couples; v_partner uuid; v_today date; ws date; w word_games; v_limit int; q quiz_games; r raids;
begin
  c := bb_couple_of(u);
  v_partner := bb_partner_of(u);
  v_today := bb_local_date(now(), c.timezone);
  ws := bb_week_start(v_today);
  update duels set status = 'EXPIRED' where couple_id = c.id and status = 'OPEN' and expires_at <= now();
  if v_partner is not null then
    w := bb_word_game(c.id, v_today);
    select * into w from word_games where couple_id = c.id and local_date = v_today;
    q := bb_quiz_game(c.id, ws);
    r := bb_raid_today(c.id, v_today);
  end if;
  v_limit := coalesce(((select value from app_config where key = 'game')->>'duelRewardsPerDay')::int, 5);
  return jsonb_build_object(
    'duels', (select coalesce(jsonb_agg(bb_duel_json(d) order by d.created_at desc), '[]'::jsonb) from (
        select * from duels where couple_id = c.id and (status = 'OPEN' or finished_at > now() - interval '7 days') order by created_at desc limit 30) d),
    'record', jsonb_build_object(
        'me', (select count(*) from duels where couple_id = c.id and winner = u),
        'partner', (select count(*) from duels where couple_id = c.id and winner = v_partner and v_partner is not null),
        'draws', (select count(*) from duels where couple_id = c.id and status = 'DONE' and winner is null)),
    'duelRewardsLeft', greatest(0, v_limit - (select count(*) from hero_log where user_id = u and kind = 'DUEL' and created_at >= bb_today_start(u))),
    'word', case when w.couple_id is null then null else jsonb_build_object(
        'date', w.local_date, 'length', char_length(w.word), 'guesses', w.guesses, 'solved', w.solved, 'finished', w.finished, 'hints', w.hints,
        'answer', case when w.finished then w.word end,
        'solvedDays', (select count(*) from word_games where couple_id = c.id and solved)) end,
    'together', (select coalesce(jsonb_agg(jsonb_build_object('code', t.code, 'icon', t.icon, 'title', t.title,
          'status', l.status, 'proposedBy', l.proposed_by, 'confirmedAt', l.confirmed_at)), '[]'::jsonb)
        from bb_together_week(c.id, ws) t left join together_log l on l.couple_id = c.id and l.week_start = ws and l.code = t.code),
    'togetherDone', (select count(*) from together_log where couple_id = c.id and status = 'DONE'),
    'quiz', case when q.couple_id is null then null else bb_quiz_json(q, u, v_partner) end,
    'raid', case when r.couple_id is null then null else bb_raid_json(r) end,
    'notes', jsonb_build_object(
        'letterSent', exists (select 1 from notes where couple_id = c.id and author = u and kind = 'LETTER' and local_date = v_today),
        'thanksMe', (select text from notes where couple_id = c.id and author = u and kind = 'THANKS' and local_date = v_today),
        'thanksPartner', (select text from notes where couple_id = c.id and author = v_partner and kind = 'THANKS' and local_date = v_today),
        'total', (select count(*) from notes where couple_id = c.id)),
    'config', (select jsonb_build_object('togetherXP', value->'togetherXP', 'togetherGold', value->'togetherGold', 'togetherDamage', value->'togetherDamage') from app_config where key = 'game')
  );
end $$;

select 'kelime 5-6-7 ok' as result, (select count(*) from word_list where char_length(word) = 5) as harf5,
  (select count(*) from word_list where char_length(word) = 6) as harf6, (select count(*) from word_list where char_length(word) = 7) as harf7;
