// L2-148: how many callers a door turned away, and nothing about them.
import { countingRefusals, isRefusal } from "./refused_calls.ts";

function assert(ok: unknown, message = "assertion failed"): asserts ok {
  if (!ok) throw new Error(message);
}

const call = () =>
  new Request("https://local.invalid/", {
    headers: { authorization: "Bearer MARKED-PERSON" },
  });
const settled = () => new Promise((resolve) => setTimeout(resolve, 0));

async function quietly(run: () => Promise<void>): Promise<string[]> {
  const real = console.error;
  const logged: string[] = [];
  console.error = (...parts: unknown[]) => logged.push(parts.join(" "));
  try {
    await run();
  } finally {
    console.error = real;
  }
  return logged;
}

Deno.test("a refusal is 401, 403, a forged store notice or a refused code, and nothing else", async () => {
  const json = (error: string, status: number) =>
    Response.json({ error }, { status });
  assert(await isRefusal(json("unauthorized", 401)));
  assert(await isRefusal(json("owner_conflict", 403)));
  assert(await isRefusal(json("invalid_signature", 400)));
  assert(await isRefusal(json("invalid_grant", 400)));
  for (
    const [error, status] of [
      ["invalid_json", 400],
      ["invalid_request", 400],
      ["unavailable", 503],
      [
        "invalid_signature",
        502,
      ],
      ["x", 200],
      ["rate", 429],
    ] as const
  ) assert(!await isRefusal(json(error, status)), `${error} ${status}`);
});

Deno.test("the first refusal goes out at once, the rest in tens, and the answer is untouched", async () => {
  const sent: number[] = [];
  let clock = 0;
  const door = countingRefusals(
    "door",
    () => Response.json({ error: "invalid_signature" }, { status: 400 }),
    (count) => {
      sent.push(count);
      return Promise.resolve({ error: null });
    },
    () => clock,
  );
  const first = await door(call());
  assert(await first.text() === '{"error":"invalid_signature"}');
  await settled();
  assert(sent.join() === "1");
  for (let i = 0; i < 9; i++) await door(call());
  await settled();
  assert(sent.join() === "1", `too early: ${sent}`);
  await door(call());
  await settled();
  assert(sent.join() === "1,10", `${sent}`);
  await door(call());
  clock = 10_000;
  await door(call());
  await settled();
  assert(sent.join() === "1,10,2", `${sent}`);
});

Deno.test("while one report is on its way the others are added up, not lost", async () => {
  const sent: number[] = [];
  let release = () => {};
  const door = countingRefusals(
    "door",
    () => new Response(null, { status: 401 }),
    (count) => {
      sent.push(count);
      return new Promise((resolve) => {
        release = () => resolve({ error: null });
      });
    },
    () => 0,
  );
  for (let i = 0; i < 31; i++) await door(call());
  assert(sent.join() === "1");
  release();
  await settled();
  assert(sent.join() === "1,30", `${sent}`);
  release();
  await settled();
});

Deno.test("a report that hangs does not end the counting", async () => {
  const sent: number[] = [];
  let clock = 0;
  const logged = await quietly(async () => {
    const door = countingRefusals(
      "door",
      () => new Response(null, { status: 401 }),
      (count) => {
        sent.push(count);
        return new Promise(() => {});
      },
      () => clock,
      5,
    );
    await door(call());
    await new Promise((resolve) => setTimeout(resolve, 40));
    clock = 10_000;
    await door(call());
    await new Promise((resolve) => setTimeout(resolve, 40));
  });
  assert(sent.join() === "1,1", `${sent}`);
  assert(logged.length === 2, `${logged}`);
});

Deno.test("an allowed call is not counted", async () => {
  const door = countingRefusals("door", () => new Response("ok"), () => {
    throw new Error("must not be called");
  });
  assert((await door(call())).status === 200);
});

Deno.test("a count that is not taken changes no answer and logs no reason", async () => {
  for (
    const report of [
      () => Promise.reject(new Error("MARKED-PERSON")),
      () => Promise.resolve({ error: { message: "MARKED-PERSON" } }),
      () => {
        throw new Error("MARKED-PERSON");
      },
    ]
  ) {
    const logged = await quietly(async () => {
      const door = countingRefusals(
        "door",
        () => new Response(null, { status: 401 }),
        report,
      );
      assert((await door(call())).status === 401);
      await settled();
    });
    assert(
      logged.join() === "door: refused calls were not counted",
      `${logged}`,
    );
  }
});
