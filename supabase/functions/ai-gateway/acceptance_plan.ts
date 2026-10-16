import { acceptanceCases } from "./acceptance_cases.ts";
import { HAIKU_MODEL } from "./haiku.ts";

// Offline plan only. No HTTP, secret, identity/subscription creation or runner.
export const acceptanceLimits = Object.freeze({
  cases: 8,
  metadataGets: 8,
  aiPosts: 8,
  providerCounts: 8,
  providerGenerations: 8,
  providerHttpCalls: 16,
  maxParallelCases: 1,
  retries: 0,
  minimumCaseStartSpacingMs: 31000,
  wholeRunDeadlineMs: 480000,
  providerStageDeadlineMs: 20000,
  clientRequestDeadlineMs: 35000,
});
export function buildAcceptancePlan() {
  return {
    executable: false,
    model: HAIKU_MODEL,
    spendAuthority: false,
    proposedTotalBudgetNanoUsd: 500000000,
    providerSpendControlsVerified: false,
    exactCountsAndActualUsage: "UNMEASURED",
    limits: acceptanceLimits,
    stopOn: [
      "unknown/timeout",
      "any HTTP or validation failure",
      "usage/reserve overrun",
      "unexpected billing dimensions",
      "limit or duration reached",
    ],
    prerequisites: [
      "authorized Supabase project access",
      "existing Claude organization/workspace and credit confirmation",
      "verified provider spend controls",
      "separate budget/secret/activation/deployment and live-test authorization",
      "existing authorized test identity and explicit text consent",
    ],
    cases: acceptanceCases.map((c, i) => ({
      sequence: i + 1,
      earliestStartMs: i * 31000,
      ...c,
    })),
    planningOnly: {
      perCaseInputTokens: [1000, 2000],
      perCaseOutputTokens: [200, 300],
      eightCaseExpectedUsd: [0.0016, 0.0028],
      maximumEstimatedReserveEachUsd: 0.006528,
      eightEstimatedFullChargesUsd: 0.052224,
      externalInvoiceGuarantee: false,
    },
  };
}

// A future separately-authorized runner must use these gates at every case and
// provider dispatch. This guard performs no calls and cannot activate the app.
export class AcceptanceRunGate {
  private active: number | null = null;
  private next = 0;
  private stopped = false;
  private previousStart: number | null = null;
  private lastNow: number;
  private counts = new Set<number>();
  private generations = new Set<number>();
  constructor(private readonly startedAt: number) {
    if (!Number.isFinite(startedAt)) throw new Error("acceptance_clock");
    this.lastNow = startedAt;
  }
  private check(now: number) {
    if (
      this.stopped || !Number.isFinite(now) || now < this.lastNow ||
      now - this.startedAt >= 480000
    ) {
      this.stopped = true;
      throw new Error("acceptance_stopped");
    }
    this.lastNow = now;
  }
  requestTimeoutMs(now: number): number {
    this.check(now);
    return Math.min(35000, 480000 - (now - this.startedAt));
  }
  beginCase(index: number, now: number) {
    this.check(now);
    if (
      this.active !== null || index !== this.next || index >= 8 ||
      (this.previousStart !== null && now - this.previousStart < 31000)
    ) {
      this.stopped = true;
      throw new Error("acceptance_case_limit");
    }
    this.active = index;
    this.next++;
    this.previousStart = now;
  }
  beforeProvider(kind: "count" | "generation", index: number, now: number) {
    this.check(now);
    const set = kind === "count" ? this.counts : this.generations;
    if (
      this.active !== index || set.has(index) || set.size >= 8 ||
      (kind === "generation" && !this.counts.has(index))
    ) {
      this.stopped = true;
      throw new Error("acceptance_call_limit");
    }
    set.add(index); // Consume before dispatch; timeout never restores a call.
  }
  finishCase(index: number, success: boolean, now: number) {
    this.check(now);
    if (this.active !== index || !success || !this.generations.has(index)) {
      this.stopped = true;
      throw new Error("acceptance_failed");
    }
    this.active = null;
  }
}
