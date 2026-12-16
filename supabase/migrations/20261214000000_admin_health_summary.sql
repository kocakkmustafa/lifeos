-- LIFE-029: sunucu gozlemi. Yalniz servis erisimli, toplu (kisisel veri icermeyen)
-- saglik ozeti. Yalniz ekleme: var olan tablo/islev degismez, yeni tablo yok.
--
-- Satir basina bir kaynak x pencere (source = 'ai_gateway' | 'mcp'; window_label
-- = '24h' | '1h'; pencere simdiye gore geriye dogru). Kullanici, token, istek
-- kimligi ve ozet (digest) KOLONU YOK; yalniz sayilar.
--
-- Tanimlar
--  * total             penceredeki tum satirlar (ai_gateway'de bekleyen `pending` dahil).
--  * ok_count          mcp: outcome='ok'; ai_gateway: state='succeeded'.
--  * denied_403        mcp: outcome='denied'. ai_gateway'de SAKLANMIYOR (reddedilen
--                      istek satir yazmaz) -> NULL. NULL = "bilinmiyor", 0 = "sifir".
--  * rate_limited_429  mcp: outcome='rate_limited'. ai_gateway'de saklanmiyor -> NULL.
--  * server_error_5xx  mcp: outcome='error'. ai_gateway: state='uncertain' (saglayici
--                      sonucu belirsiz kaldi; tam rezerv tahsil edilir, reconcile
--                      terminal_verified_at ya da quarantined_at ile isaretleyebilir,
--                      yine 'uncertain' sayilir).
--  * error_rate        basarisiz / total, 4 hane; total=0 ise NULL. Basarisiz =
--                      mcp: total - ok_count (403+429+5xx); ai_gateway: 5xx
--                      (bekleyen satir basarisiz sayilmaz ama paydadadir).
--  * p95_ms            ai_gateway: (settled_at - created_at) milisaniye, 95. yuzdelik
--                      (percentile_cont), yalniz sonuclanmis satirlar. mcp: sure
--                      verisi yok -> NULL.
--  * remaining_budget_nano_usd  ai_gateway: policy.total_budget_nano_usd - totals.spent
--                      - totals.held (policy/totals tekil satir; butce NULL ise NULL;
--                      pencereden bagimsiz, her pencere satirinda ayni). mcp: NULL.
--                      Butce NULL = sayisal butce tanimli degil (sinir yok); canlida
--                      bugun bu durumdadir, kalan NULL doner. Borc tutulursa
--                      (spent+held > butce) deger NEGATIF olur; bilerek kirpilmaz.
--
-- Bilinen alt-sayimlar (kapsam bilincli olarak kismi):
--  * mcp 429: handler, token basina sinir penceresinde tek satir yazar; gercek
--    reddedilen istek sayisindan dusuk olabilir.
--  * mcp 403: gecersiz/bilinmeyen token mcp_log'a hic yazilmaz (token yoksa satir
--    yok); yalniz bilinen token'in reddi sayilir.
--  * ai_gateway 403/429 ve mcp p95 icin kaynak veri yok -> NULL. Bunlari saymak
--    sunucu islevlerinde sonuc kaydi gerektirir (ayri is).

create view public.admin_health_summary with (security_invoker = true) as
with w(window_label, span) as (
  values ('24h'::text, interval '24 hours'), ('1h'::text, interval '1 hour')
)
select
  'ai_gateway'::text as source,
  w.window_label,
  count(r.request_id)::bigint as total,
  (count(r.request_id) filter (where r.state = 'succeeded'))::bigint as ok_count,
  null::bigint as denied_403,
  null::bigint as rate_limited_429,
  (count(r.request_id) filter (where r.state = 'uncertain'))::bigint as server_error_5xx,
  case when count(r.request_id) = 0 then null::numeric
       else round((count(r.request_id) filter (where r.state = 'uncertain'))::numeric
                  / count(r.request_id), 4) end as error_rate,
  round((percentile_cont(0.95) within group
          (order by extract(epoch from (r.settled_at - r.created_at)) * 1000)
         filter (where r.settled_at is not null))::numeric, 1) as p95_ms,
  (select p.total_budget_nano_usd - t.spent_nano_usd - t.held_nano_usd
     from ai_gateway_private.policy p, ai_gateway_private.totals t
    where p.singleton and t.singleton)::bigint as remaining_budget_nano_usd
from w
left join ai_gateway_private.requests r on r.created_at >= now() - w.span
group by w.window_label
union all
select
  'mcp'::text,
  w.window_label,
  count(l.id)::bigint,
  (count(l.id) filter (where l.outcome = 'ok'))::bigint,
  (count(l.id) filter (where l.outcome = 'denied'))::bigint,
  (count(l.id) filter (where l.outcome = 'rate_limited'))::bigint,
  (count(l.id) filter (where l.outcome = 'error'))::bigint,
  case when count(l.id) = 0 then null::numeric
       else round((count(l.id) filter (where l.outcome <> 'ok'))::numeric
                  / count(l.id), 4) end,
  null::numeric,
  null::bigint
from w
left join mcp_private.access_log l on l.at >= now() - w.span
group by w.window_label;

comment on view public.admin_health_summary is
  'LIFE-029: yalniz service_role. Toplu sunucu sagligi (ai_gateway + mcp, 24h/1h). Kisisel veri yok; ai_gateway 403/429 NULL (saklanmiyor).';

-- Varsayilan ACL'ye (20261027* goclerinde daraltildi) guvenmeden acikca: istemci
-- rolleri hicbir sey, service_role yalniz select. service_role'un alttaki
-- tablolarda select'i ve semalarda usage'i ai_gateway_limits / mcp_readonly
-- goclerinde verilmistir (security_invoker bunu gerektirir).
revoke all on public.admin_health_summary from public, anon, authenticated, service_role;
grant select on public.admin_health_summary to service_role;
