// L2-148: what is mailed, what is not, and what happens when it cannot be.
// testdata/take.json has the shape of the database's real answer
// (tool/tests/test_ops_alarms.py compares the two) with every alarm once.
import { createAlarmHandler, type Dependencies } from "./handler.ts";
import { buildMail, readTaken, type Taken, UNKNOWN } from "./message.ts";
import { type Mail, MailError } from "./smtp.ts";
import { databasePorts } from "./transport.ts";

function assert(ok: unknown, message = "assertion failed"): asserts ok {
  if (!ok) throw new Error(message);
}

const KEY = "k".repeat(40);
const MARK = "MARKED-PERSON";
const sample = async (): Promise<Taken> =>
  JSON.parse(
    await Deno.readTextFile(new URL("testdata/take.json", import.meta.url)),
  );
const post = (key = KEY, body = "{}") =>
  new Request("https://local.invalid/", {
    method: "POST",
    headers: { "x-ops-call-key": key },
    body,
  });

/** A handler whose steps are written down in `did`. */
function setUp(over: Partial<Dependencies>) {
  const did: string[] = [];
  const mails: Mail[] = [];
  const handler = createAlarmHandler({
    callKey: KEY,
    take: async () => {
      did.push("take");
      return await sample();
    },
    send: (mail) => {
      did.push("send");
      mails.push(mail);
      return Promise.resolve();
    },
    sent: (lease) => {
      did.push(`sent ${lease.slice(-3)}`);
      return Promise.resolve(true);
    },
    failed: (lease, code) => {
      did.push(`failed ${lease.slice(-3)} ${code}`);
      return Promise.resolve(true);
    },
    status: () => Promise.resolve({ watching: true }),
    ...over,
  });
  return { handler, did, mails };
}

async function withLog(run: () => Promise<void>): Promise<string> {
  const real = console.error;
  const logged: string[] = [];
  console.error = (...parts: unknown[]) => logged.push(parts.join(" "));
  try {
    await run();
  } finally {
    console.error = real;
  }
  return logged.join("\n");
}

Deno.test("without the key nothing is read, checked or sent", async () => {
  const t = setUp({});
  for (const key of ["", "x", KEY + "k", KEY.slice(1)]) {
    assert((await t.handler(post(key))).status === 401);
  }
  assert(
    (await t.handler(new Request("https://local.invalid/"))).status === 401,
  );
  assert(t.did.length === 0);
});

Deno.test("what waits is mailed once and then marked", async () => {
  const t = setUp({});
  const res = await t.handler(post());
  assert(res.status === 200 && (await res.json()).sent === true);
  assert(t.did.join() === "take,send,sent 148", t.did.join());
});

Deno.test("nothing waiting, or another call is at it: no mail", async () => {
  for (const busy of [true, false]) {
    const t = setUp({ take: () => Promise.resolve({ lease: null, busy }) });
    const res = await t.handler(post());
    assert(res.status === 200 && (await res.json()).sent === false);
    assert(t.did.length === 0);
  }
});

Deno.test("a mail that is not taken is written down with its number and is no success", async () => {
  for (
    const [error, code] of [[new MailError(535), 535], [
      new Error(MARK),
      0,
    ]] as const
  ) {
    const t = setUp({ send: () => Promise.reject(error) });
    const logged = await withLog(async () => {
      const res = await t.handler(post());
      assert(res.status === 502);
      assert(await res.text() === '{"error":"mail_failed"}');
    });
    assert(t.did.join() === `take,failed 148 ${code}`, t.did.join());
    assert(logged === `ops-alarm: the mail was not taken (${code})`, logged);
  }
  const t = setUp({
    send: () => Promise.reject(new MailError(0)),
    failed: () => Promise.reject(new Error(MARK)),
  });
  const logged = await withLog(async () => {
    assert((await t.handler(post())).status === 502);
  });
  assert(
    logged.includes("could not be written down") && !logged.includes(MARK),
  );
});

Deno.test("no database, a strange answer, or not marked: never a success", async () => {
  for (
    const take of [
      () => Promise.reject(new Error(MARK)),
      () => Promise.resolve(null),
      () => Promise.resolve([]),
      () => Promise.resolve({}),
      () => Promise.resolve({ lease: "x" }),
      () => Promise.resolve(MARK),
    ]
  ) {
    const t = setUp({ take });
    const logged = await withLog(async () => {
      assert((await t.handler(post())).status === 502);
    });
    assert(t.did.length === 0 && logged !== "" && !logged.includes(MARK));
  }
  for (
    const sent of [
      () => Promise.resolve(false),
      () => Promise.reject(new Error(MARK)),
    ]
  ) {
    const t = setUp({ sent });
    const logged = await withLog(async () => {
      assert((await t.handler(post())).status === 502);
    });
    assert(logged.includes("not marked") && !logged.includes(MARK));
  }
});

Deno.test("GET says whether the watcher works", async () => {
  const get = () =>
    new Request("https://local.invalid/", {
      headers: { "x-ops-call-key": KEY },
    });
  assert((await setUp({}).handler(get())).status === 200);
  for (
    const status of [
      () => Promise.resolve({ watching: false }),
      () => Promise.resolve({}),
      () => Promise.reject(new Error("x")),
    ]
  ) assert((await setUp({ status }).handler(get())).status === 503);
  const put = new Request("https://local.invalid/", {
    method: "PUT",
    headers: { "x-ops-call-key": KEY },
  });
  assert((await setUp({}).handler(put)).status === 405);
  assert((await setUp({}).handler(post(KEY, "x".repeat(2000)))).status === 413);
});

Deno.test("every alarm of the database has words, a place, both clocks and a number", async () => {
  const taken = await sample();
  const { subject, text } = buildMail(taken);
  assert(!text.includes(UNKNOWN) && !text.includes("undefined"), text);
  assert(
    subject ===
      "LifeOS: 13 yeni alarm, 1 haber, 1 alarmda yeni değişiklik, 12 alarm bitti",
    subject,
  );
  assert(text.includes("YENİDEN: Erişim hakları değişti · veritabanı"), text);
  assert(text.includes("BİTTİ: Yapay zekâ kapısı durdu"), text);
  // 21:00 UTC is midnight of the next day in Istanbul.
  assert(
    text.includes("Başladı: 2026-01-06 00:00 (UTC 2026-01-05 21:00)"),
    text,
  );
  assert(text.includes("Bitti: 2026-01-06 01:01 (UTC 2026-01-05 22:01)"), text);
  assert(text.includes("Sayı: 30 dakikadır"));
  assert(text.includes("2 bildirim daha var"));
  assert(text.includes("Günlük durum: bekçi çalışıyor. Açık alarmlar:"));
});

Deno.test("the first paid subscription is news, no alarm", async () => {
  const taken = await sample();
  const notices = taken.notices.filter((n) => n.kind === "first_paid");
  const { subject, text } = buildMail({
    ...taken,
    daily: false,
    more: 0,
    notices,
  });
  assert(subject === "LifeOS: 1 haber", subject);
  assert(
    text.startsWith(
      "HABER: İlk ücretli plan aboneliği geldi (mağaza denemesi de olabilir) · mağaza aboneliği\n" +
        "  Görüldü: 2026-01-06 00:22 (UTC 2026-01-05 21:22)\n" +
        "  Sayı: 1 abonelik",
    ),
    text,
  );
  assert(!/ALARM|Başladı|Bitti/.test(text), text);
});

Deno.test("the daily mail says that all is well, and what its absence means", async () => {
  const quiet = { ...await sample(), notices: [], open: [], more: 0 };
  const { subject, text } = buildMail(quiet);
  assert(subject === "LifeOS: bekçi çalışıyor, açık alarm yok", subject);
  assert(text.includes("Gelmediği gün bekçi çalışmıyor demektir."));
  const raised = buildMail({
    ...quiet,
    daily: false,
    notices: (await sample()).notices,
  });
  assert(!raised.text.includes("Günlük durum"));
});

Deno.test("no text of the database reaches the mail, whatever it holds", async () => {
  const taken = await sample();
  const entry = {
    kind: MARK,
    subject: `${MARK}@example.invalid`,
    phase: "end",
    openedAt: MARK,
    closedAt: MARK,
    count: MARK as unknown as number,
    note: MARK,
  } as const;
  const { subject, text } = buildMail({
    ...taken,
    notices: [entry, { ...entry, kind: "constructor", subject: "__proto__" }],
    open: [entry],
  });
  assert(!(subject + text).includes(MARK), text);
  assert(text.includes(`BİTTİ: ${UNKNOWN} · ${UNKNOWN}`), text);
});

Deno.test("the lists of the answer are looked at, not trusted", () => {
  const good = { lease: "x", daily: true, notices: [], open: [], more: 0 };
  assert(readTaken(good) !== null);
  for (const name of Object.keys(good)) {
    let threw = false;
    try {
      readTaken({ ...good, [name]: undefined });
    } catch {
      threw = true;
    }
    assert(threw, name);
  }
});

Deno.test("the database is called over https with the service key and no secret in the address", async () => {
  const calls: string[] = [];
  const fetcher = ((url: URL, init: RequestInit) => {
    calls.push(`${url} ${init.body}`);
    assert(new Headers(init.headers).get("apikey") === "synthetic");
    return Promise.resolve(
      calls.length === 5
        ? new Response(MARK, { status: 500 })
        : Response.json(true),
    );
  }) as typeof fetch;
  const d = databasePorts("https://db.invalid", "synthetic", fetcher);
  await d.take();
  await d.sent("a");
  await d.failed("a", 5);
  await d.status();
  assert(
    calls.join("|").replaceAll("https://db.invalid/rest/v1/rpc/", "") ===
      'ops_alarm_take {}|ops_alarm_sent {"p_lease":"a"}|ops_alarm_failed {"p_lease":"a","p_code":5}|ops_alarm_status {}',
    calls.join("|"),
  );
  let message = "";
  await d.take().catch((e) => message = String(e));
  assert(message !== "" && !message.includes(MARK));
  for (const bad of ["http://db.invalid", "https://db.invalid/x"]) {
    let threw = false;
    try {
      databasePorts(bad, "synthetic");
    } catch {
      threw = true;
    }
    assert(threw, bad);
  }
});
