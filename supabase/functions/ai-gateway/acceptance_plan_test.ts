import { AcceptanceRunGate, buildAcceptancePlan } from "./acceptance_plan.ts";
function assert(x: unknown): asserts x {
  if (!x) throw new Error("assertion");
}
function denied(run: () => void) {
  let rejected = false;
  try {
    run();
  } catch {
    rejected = true;
  }
  assert(rejected);
}
Deno.test("offline eight-case plan is synthetic, unapproved and has no executable API runner", () => {
  const p = buildAcceptancePlan();
  assert(
    p.cases.length === 8 && !p.executable && !p.spendAuthority &&
      !p.providerSpendControlsVerified,
  );
  assert(
    p.proposedTotalBudgetNanoUsd === 500000000 &&
      p.limits.providerHttpCalls === 16 && p.limits.retries === 0,
  );
  assert(
    p.cases[7].earliestStartMs === 217000 &&
      p.planningOnly.externalInvoiceGuarantee === false,
  );
});
Deno.test("acceptance hard caps allow only eight ordered single cases and one count/generation each", () => {
  const g = new AcceptanceRunGate(0);
  for (let i = 0; i < 8; i++) {
    g.beginCase(i, i * 31000);
    g.beforeProvider("count", i, i * 31000 + 1);
    g.beforeProvider("generation", i, i * 31000 + 2);
    g.finishCase(i, true, i * 31000 + 3);
  }
  denied(() => g.beginCase(8, 248000));
});
Deno.test("duplicate dispatch, parallel case, no-count generation and retry after unknown all latch stop", () => {
  for (const mode of ["duplicate", "parallel", "no-count", "unknown"]) {
    const g = new AcceptanceRunGate(0);
    g.beginCase(0, 0);
    if (mode === "duplicate") {
      g.beforeProvider("count", 0, 1);
      denied(() => g.beforeProvider("count", 0, 2));
    }
    if (mode === "parallel") denied(() => g.beginCase(1, 31000));
    if (mode === "no-count") denied(() => g.beforeProvider("generation", 0, 1));
    if (mode === "unknown") {
      g.beforeProvider("count", 0, 1);
      g.beforeProvider("generation", 0, 2);
      denied(() => g.finishCase(0, false, 3));
    }
    denied(() => g.beginCase(1, 62000));
  }
});
Deno.test("eight-minute whole run and minimum start spacing are enforced", () => {
  const timeout = new AcceptanceRunGate(0);
  assert(
    timeout.requestTimeoutMs(0) === 35000 &&
      timeout.requestTimeoutMs(479000) === 1000,
  );
  denied(() => timeout.requestTimeoutMs(480000));
  const expired = new AcceptanceRunGate(0);
  denied(() => expired.beginCase(0, 480000));
  const g = new AcceptanceRunGate(0);
  g.beginCase(0, 0);
  g.beforeProvider("count", 0, 1);
  g.beforeProvider("generation", 0, 2);
  g.finishCase(0, true, 3);
  denied(() => g.beginCase(1, 30000));
});
