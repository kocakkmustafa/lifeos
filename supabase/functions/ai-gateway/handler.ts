// No provider SDK, prompt logging, retry, tool execution or background work.
// Production and synthetic HTTP tests share this exact request boundary.
import { readLimitedText } from "../_shared/body_limit.ts";
import { detectClasses } from "./data_class.ts";

export type Task =
  | "journal_extract"
  | "metrics_extract"
  | "ask"
  | "narrative_extract";
export const CONSENT_VERSION = "ai-text-v2";
// Privacy classes a consent can cover (LIFE-169; same names as the record
// `sensitivity`). `normal` is the base grant; the rest are extra, explicit.
export const CONSENT_SCOPES = [
  "normal",
  "health",
  "finance",
  "relationships",
] as const;
export type Sensitivity = typeof CONSENT_SCOPES[number];
const isSensitivity = (v: unknown): v is Sensitivity =>
  typeof v === "string" && (CONSENT_SCOPES as readonly string[]).includes(v);
// LIFE-194 (joint decision 25427fe, KARAR 2 = B): the privacy classes a request
// needs are not only what the client declares. The task type sets a floor the
// server derives itself. The extraction tasks run over free text (journal,
// metric entries, narrative) and their prompts pull out health and finance
// fields (haiku.ts), whether or not the client labels the text, so they need
// both grants. `ask` carries only the user's question and keeps the base class
// (a change here is a change of the list in docs/AI_GATEWAY.md, "Task floor").
// The client's declaration can only RAISE the set (the declared class is added
// to it), never lower it.
export const TASK_FLOOR: Readonly<Record<Task, readonly Sensitivity[]>> = {
  journal_extract: ["health", "finance"],
  metrics_extract: ["health", "finance"],
  ask: [],
  narrative_extract: ["health", "finance"],
};
export function requiredClasses(
  task: Task,
  declared: Sensitivity,
  detected: readonly Sensitivity[] = [],
): Sensitivity[] {
  // `detected` is the server's own reading of the text (data_class.ts, YENI-12):
  // like the declaration it can only add classes, never remove any.
  return [
    ...new Set<Sensitivity>([
      "normal",
      ...TASK_FLOOR[task],
      declared,
      ...detected,
    ]),
  ];
}
export type ConsentState = { granted: boolean; scope: string[] };
// Multi-turn mentor chat (decision 2026-11-04). The conversation lives
// on the device only; the client may attach the most recent turns to an `ask`
// request. The server never stores them (only the request digest, as before)
// and they count against the same max_input_bytes as the question itself, so
// the per-request input/cost envelope is unchanged.
export const MAX_HISTORY_MESSAGES = 8;
export type ChatTurn = { role: "user" | "assistant"; text: string };
export type Caller = { userId: string; sessionId: string };
export type Policy = {
  version: string;
  enabled: boolean;
  provider: string | null;
  model: string | null;
  billing_version: string | null;
  daily_requests: number | null;
  requests_per_minute: number | null;
  concurrent_requests: number | null;
  global_concurrent_requests: number | null;
  max_input_bytes: number | null;
  max_input_estimate_tokens: number | null;
  input_context_ceiling_tokens: number | null; // Provider usage validity, not reservation.
  estimate_margin_percent: number | null;
  estimate_padding_tokens: number | null;
  long_input_nano_usd_per_token: number | null;
  long_output_nano_usd_per_token: number | null;
  max_output_tokens: number | null;
  max_output_bytes: number | null;
  input_nano_usd_per_token: number | null;
  output_nano_usd_per_token: number | null;
  total_budget_nano_usd: number | null;
  // Money for a UTC day and a UTC month. The database checks them with each
  // reservation; transport.ts refuses a policy that carries none.
  daily_budget_nano_usd?: number | null;
  monthly_budget_nano_usd?: number | null;
};
export type TerminalReceipt = {
  providerRequestId: string;
  messageId: string;
  model: string;
  inputTokens: number;
  outputTokens: number;
  responseSha256: string;
  stopReason: string;
};
export type Provider = {
  complete(input: {
    task: Task;
    text: string;
    history?: ChatTurn[]; // Only for "ask"; already validated and bounded.
    model: string;
    maxOutputTokens: number;
    thinking: "disabled";
    signal: AbortSignal;
    onTerminal?(receipt: TerminalReceipt): void;
    onEstimate?(tokens: number): Promise<boolean>;
  }): Promise<{ result: unknown; inputTokens: number; outputTokens: number }>;
};
// The provider answered with a receipted, measured usage but the output is
// unusable (bad JSON/shape) or the model refused. Carries only a fixed kind
// and the numeric usage; never model text.
export type ModelOutputKind = "model_output_invalid" | "model_refused";
export class ModelOutputError extends Error {
  constructor(
    readonly kind: ModelOutputKind,
    readonly usage: { inputTokens: number; outputTokens: number },
  ) {
    super(kind);
  }
}
// retry_after: seconds the account waits for its own place (concurrent_limit,
// 20261224310000); absent when all places of the service are taken.
export type Reservation = {
  outcome: string;
  lease?: string;
  retry_after?: number;
};
export type Dependencies = {
  providerDeadlineMs?: number; // Test port may shorten; production maximum is 20s.
  authenticate(req: Request): Promise<Caller | null>;
  policy(): Promise<Policy>;
  provider(policy: Policy): Provider | null;
  // Server-side consent record (LIFE-169). Required, not optional: a missing
  // port must be a type error, never a gateway that skips the check.
  consentStatus(caller: Caller, version: string): Promise<ConsentState>;
  // true = recorded; false = the session is not live (nothing was written).
  grantConsent(
    caller: Caller,
    version: string,
    scope: Sensitivity[],
  ): Promise<boolean>;
  withdrawConsent(caller: Caller): Promise<void>;
  reserve(
    caller: Caller,
    id: string,
    digest: string,
    version: string,
    task: Task,
    // What the record must cover at this very moment. The port refuses in the
    // same transaction that writes the reservation (outcome
    // `consent_required`): a withdrawal after the check above still counts.
    consent: { version: string; classes: Sensitivity[] },
    // Nobody is waiting for the answer: refused from 90 % of a budget on.
    background?: boolean,
  ): Promise<Reservation>;
  // The request ended before the paid call could start: the hold goes back and
  // the request is not counted. The database refuses (false) once the token
  // count is confirmed, because from then on the call may have been made.
  release?(caller: Caller, id: string, lease: string): Promise<boolean>;
  reviewRequired?(caller: Caller): Promise<boolean>;
  estimateReservation?(
    caller: Caller,
    id: string,
    lease: string,
    tokens: number,
  ): Promise<boolean>;
  reconcile?(
    caller: Caller,
    id: string,
    lease: string,
    receipt: TerminalReceipt,
  ): Promise<boolean>;
  settle(
    caller: Caller,
    id: string,
    lease: string,
    cost: number,
    outcome: "succeeded" | "uncertain",
    usage?: { inputTokens: number; outputTokens: number },
  ): Promise<boolean>;
};

async function withDeadline<T>(
  ms: number,
  run: (signal: AbortSignal) => Promise<T>,
): Promise<T> {
  const controller = new AbortController();
  let timer: ReturnType<typeof setTimeout> | undefined;
  const deadline = new Promise<never>((_, reject) => {
    timer = setTimeout(() => {
      controller.abort();
      reject(new Error("deadline"));
    }, ms);
  });
  try {
    return await Promise.race([run(controller.signal), deadline]);
  } finally {
    clearTimeout(timer);
  }
}

const uuid =
  /^[0-9a-f]{8}-[0-9a-f]{4}-[1-5][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i;
const positive = (x: unknown): x is number =>
  Number.isSafeInteger(x) && Number(x) > 0;
const count = (x: unknown): x is number =>
  Number.isSafeInteger(x) && Number(x) >= 0;
// Retry-After seconds (LIFE-011). The edge function is stateless: there is no
// server-side queue; the "queue" is the client retrying after this delay.
// concurrent_limit: a slot frees when an in-flight call (typically a few
// seconds, hard cap 20 s provider deadline) settles, so retry soon: 3 s.
// rate_limit: the per-user window is 60 s (ai_gateway_reserve), so 60 s.
export const RETRY_AFTER_CONCURRENT_SECONDS = 3;
export const RETRY_AFTER_RATE_SECONDS = 60;
// The longest wait the database names: an open request closes ten minutes after
// admission (ai_gateway_private.closing_time()).
export const RETRY_AFTER_OWN_PLACE_MAX_SECONDS = 600;

const json = (status: number, error: string, retryAfterSeconds?: number) =>
  Response.json({ error }, {
    status,
    headers: retryAfterSeconds === undefined
      ? { "Cache-Control": "no-store" }
      : {
        "Cache-Control": "no-store",
        "Retry-After": String(retryAfterSeconds),
      },
  });

function validPolicy(p: Policy): boolean {
  return p.enabled === true && !!p.version && !!p.provider && !!p.model &&
    !!p.billing_version &&
    [
      p.daily_requests,
      p.requests_per_minute,
      p.concurrent_requests,
      p.global_concurrent_requests,
      p.max_input_bytes,
      p.max_input_estimate_tokens,
      p.input_context_ceiling_tokens,
      p.max_output_tokens,
      p.max_output_bytes,
      p.input_nano_usd_per_token,
      p.output_nano_usd_per_token,
      p.long_input_nano_usd_per_token,
      p.long_output_nano_usd_per_token,
    ].every(positive) &&
    // Decision 2026-10-21: no global ceiling. NULL = no cap; a value,
    // if an operator configures one, must still be a positive amount.
    (p.total_budget_nano_usd === null || positive(p.total_budget_nano_usd)) &&
    count(p.estimate_margin_percent) && p.estimate_margin_percent! <= 100 &&
    count(p.estimate_padding_tokens) && p.estimate_padding_tokens! <= 4096 &&
    p.max_input_bytes! <= 16384 && p.max_input_estimate_tokens! <= 32768 &&
    p.input_context_ceiling_tokens! <= 1048576 &&
    p.global_concurrent_requests! <= 64 &&
    p.max_output_tokens! <= 4096 && p.max_output_bytes! <= 32768 &&
    positive(estimatedReserve(p)) &&
    (!(p.provider === "anthropic" && p.model === "claude-haiku-5-5") ||
      (p.input_context_ceiling_tokens! >= 1048576 &&
        p.input_nano_usd_per_token! >= 100 &&
        p.output_nano_usd_per_token! >= 500 &&
        p.long_input_nano_usd_per_token! >= 500 &&
        p.long_output_nano_usd_per_token! >= 2500 &&
        p.max_input_estimate_tokens! <= 8192 && p.max_input_bytes! <= 4096 &&
        p.max_output_tokens! <= 512 &&
        p.billing_version === "haiku55-estimate-margin-20261016"));
}
// Engineering estimate, NOT a tokenizer proof or external invoice guarantee.
export function estimatedReserve(
  p: Policy,
  tokens = p.max_input_estimate_tokens!,
): number {
  const padded = Math.ceil(tokens * (100 + p.estimate_margin_percent!) / 100) +
    p.estimate_padding_tokens!;
  return padded * p.long_input_nano_usd_per_token! +
    p.max_output_tokens! * p.long_output_nano_usd_per_token!;
}
/// A loggable failure code: our own fixed snake_case messages pass through;
/// anything else (runtime/library text) collapses to its error class name.
export function failureStage(error: unknown): string {
  if (error instanceof Error) {
    if (/^[a-z][a-z0-9_]{0,63}$/.test(error.message)) return error.message;
    if (/^[A-Za-z]{1,40}$/.test(error.name)) return `exception_${error.name}`;
  }
  return "unknown";
}
export function usageCost(p: Policy, inputs: number, outputs: number): number {
  const long = inputs > 100000;
  return inputs *
      (long ? p.long_input_nano_usd_per_token! : p.input_nano_usd_per_token!) +
    outputs *
      (long ? p.long_output_nano_usd_per_token! : p.output_nano_usd_per_token!);
}
function limitedBody(req: Request): Promise<string> {
  // Stream cap also covers chunked requests and a dishonest Content-Length
  // (shared helper, YENI-6). Callers treat any throw as an invalid request.
  return readLimitedText(req, 24576);
}

function validResult(task: Task, value: unknown): boolean {
  if (task === "ask") {
    return typeof value === "string" && value.trim().length > 0;
  }
  if (!value || typeof value !== "object" || Array.isArray(value)) return false;
  const v = value as Record<string, unknown>;
  if (task === "narrative_extract") return validNarrative(v);
  if (task === "metrics_extract") {
    return Object.keys(v).every((k) => k === "metrics") &&
      Array.isArray(v.metrics) &&
      v.metrics.length <= 32 && v.metrics.every((m: unknown) => {
        if (!m || typeof m !== "object" || Array.isArray(m)) return false;
        const a = m as Record<string, unknown>;
        if ("absent" in a && typeof a.absent !== "boolean") return false;
        const common = Object.keys(a).every((k) =>
          ["metricKind", "domain", "absent", "value", "kind", "unit"].includes(
            k,
          )
        ) &&
          typeof a.metricKind === "string" && a.metricKind.length <= 40 &&
          ["health", "life", "education", "vehicle", "finance"].includes(
            String(a.domain),
          );
        if (!common) {
          return false;
        }
        if (a.absent === true) {
          // "Olmadı" record: valueless; kind/unit optional but checked if present.
          return (a.value === undefined || a.value === null) &&
            (a.kind === undefined ||
              ["total", "increment", "unknown"].includes(String(a.kind))) &&
            (a.unit === undefined ||
              (typeof a.unit === "string" && a.unit.length <= 32));
        }
        return typeof a.value === "number" && Number.isFinite(a.value) &&
          ["total", "increment", "unknown"].includes(String(a.kind)) &&
          typeof a.unit === "string" && a.unit.length <= 32;
      });
  }
  return Object.keys(v).every((k) => ["confidence", "actions"].includes(k)) &&
    typeof v.confidence === "number" && Number.isFinite(v.confidence) &&
    v.confidence >= 0 && v.confidence <= 1 && Array.isArray(v.actions) &&
    v.actions.length <= 32 && v.actions.every(validAction);
}

// F1.2 — mirror of the client registry (lib/domain/narrative/narrative_item.dart,
// kNarrativeKinds). The client re-validates every item; this gate only keeps a
// malformed or out-of-schema answer from being returned as a success.
const narrativeKinds: Record<
  string,
  { domain: string; unit?: string; min?: number; max?: number; int?: boolean }
> = {
  expense: { domain: "finance", unit: "money", min: 0 },
  income: { domain: "finance", unit: "money", min: 0 },
  sleep_hours: { domain: "sleep", unit: "h", min: 0, max: 24 },
  water_ml: { domain: "nutrition", unit: "ml", min: 0, max: 10000 },
  caffeine_count: {
    domain: "nutrition",
    unit: "count",
    min: 0,
    max: 30,
    int: true,
  },
  calories: { domain: "nutrition", unit: "kcal", min: 0, max: 10000 },
  workout_minutes: { domain: "exercise", unit: "min", min: 0, max: 1440 },
  steps: { domain: "exercise", unit: "count", min: 0, max: 200000, int: true },
  study_minutes: { domain: "learning", unit: "min", min: 0, max: 1440 },
  mood_score: { domain: "mood", unit: "score5", min: 1, max: 5, int: true },
  energy_score: { domain: "mood", unit: "score5", min: 1, max: 5, int: true },
  work_note: { domain: "work" },
  relationship_note: { domain: "relationships" },
  free_note: { domain: "note" },
};
const isoDate = (d: unknown): boolean =>
  typeof d === "string" && /^\d{4}-\d{2}-\d{2}$/.test(d) &&
  Number.isFinite(Date.parse(d)) &&
  new Date(d).toISOString().slice(0, 10) === d;

function validNarrative(v: Record<string, unknown>): boolean {
  if (
    Object.keys(v).some((k) => !["items", "question"].includes(k)) ||
    !Array.isArray(v.items) || v.items.length > 32 ||
    ("question" in v &&
      (typeof v.question !== "string" || !v.question.trim() ||
        v.question.length > 280))
  ) return false;
  return v.items.every((raw: unknown) => {
    if (!raw || typeof raw !== "object" || Array.isArray(raw)) return false;
    const a = raw as Record<string, unknown>;
    // Own keys only: an inherited name ("constructor", "__proto__") is no kind.
    // A string only: String(["x"]) === "x" would let an array through.
    const spec = typeof a.kind === "string" &&
        Object.hasOwn(narrativeKinds, a.kind)
      ? narrativeKinds[a.kind]
      : undefined;
    if (
      !spec ||
      Object.keys(a).some((k) =>
        ![
          "domain",
          "kind",
          "value",
          "unit",
          "text",
          "date",
          "confidence",
          "span",
        ].includes(k)
      ) ||
      a.domain !== spec.domain || !isoDate(a.date) ||
      typeof a.confidence !== "number" || !(a.confidence >= 0) ||
      a.confidence > 1 || typeof a.span !== "string" || !a.span.trim() ||
      a.span.length > 200
    ) return false;
    if (spec.unit === undefined) {
      return typeof a.text === "string" && a.text.trim().length > 0 &&
        a.text.length <= 280 && !("value" in a) && !("unit" in a);
    }
    const x = a.value;
    return typeof x === "number" && Number.isFinite(x) &&
      a.unit === spec.unit &&
      (spec.unit === "money" ? x > 0 : x >= spec.min!) &&
      (spec.max === undefined || x <= spec.max) &&
      (!spec.int || Number.isSafeInteger(x)) &&
      (!("text" in a) ||
        (typeof a.text === "string" && a.text.length <= 280));
  });
}

function validAction(value: unknown): boolean {
  if (!value || typeof value !== "object" || Array.isArray(value)) return false;
  const a = value as Record<string, unknown>;
  const date = a.date;
  if (
    (a.type !== "unknown" || "date" in a) && (typeof date !== "string" ||
      !/^\d{4}-\d{2}-\d{2}$/.test(date) || !Number.isFinite(Date.parse(date)) ||
      new Date(date).toISOString().slice(0, 10) !== date)
  ) return false;
  const sets: Record<string, string[]> = {
    health_log: [
      "calories",
      "protein_g",
      "carbs_g",
      "fats_g",
      "water_ml",
      "sleep_hours",
      "cardio_minutes",
      "workout_completed",
      "stretch_completed",
    ],
    education_log: ["course_name", "minutes_studied", "completed"],
    finance_tx: ["tx_type", "amount", "category", "note"],
    life_alignment: ["alignment_score", "note"],
    unknown: ["reason"],
  };
  // Own keys only: an inherited name would throw below, not fail the schema.
  const keys = typeof a.type === "string" && Object.hasOwn(sets, a.type)
    ? sets[a.type]
    : undefined;
  if (
    !keys || Object.keys(a).some((k) => !["type", "date", ...keys].includes(k))
  ) return false;
  for (const [k, v] of Object.entries(a)) {
    if (["type", "date"].includes(k)) continue;
    if (
      ["workout_completed", "stretch_completed", "completed"].includes(k)
    ) {
      if (typeof v !== "boolean") return false;
    } else if (
      ["course_name", "tx_type", "category", "note", "reason"].includes(k)
    ) {
      if (typeof v !== "string" || v.length > 512) return false;
    } else if (
      typeof v !== "number" || !Number.isFinite(v) || v < 0 || v > 1000000000 ||
      (!["sleep_hours", "amount"].includes(k) && !Number.isSafeInteger(v))
    ) return false;
  }
  if (a.type === "health_log") {
    return keys.some((k) => k in a) &&
      (!("sleep_hours" in a) || Number(a.sleep_hours) <= 24) &&
      (!("cardio_minutes" in a) || Number(a.cardio_minutes) <= 1440);
  }
  if (a.type === "education_log") {
    return typeof a.course_name === "string" &&
      a.course_name.trim().length > 0 && Number(a.minutes_studied) > 0 &&
      Number(a.minutes_studied) <= 1440;
  }
  if (a.type === "finance_tx") {
    return ["income", "expense", "saving", "invest", "withdraw"].includes(
      String(a.tx_type),
    ) && Number(a.amount) > 0;
  }
  if (a.type === "life_alignment") {
    return typeof a.alignment_score === "number" && a.alignment_score <= 100;
  }
  return typeof a.reason === "string" && a.reason.trim().length > 0;
}

// Alternating user/assistant pairs, oldest first, ending with the assistant
// reply the new question follows. Exact keys only: no ids, timestamps,
// records or other context ride along with a turn.
export function validHistory(value: unknown): value is ChatTurn[] {
  return Array.isArray(value) && value.length >= 2 &&
    value.length <= MAX_HISTORY_MESSAGES && value.length % 2 === 0 &&
    value.every((turn: unknown, i: number) => {
      if (!turn || typeof turn !== "object" || Array.isArray(turn)) {
        return false;
      }
      const t = turn as Record<string, unknown>;
      return Object.keys(t).length === 2 &&
        t.role === (i % 2 === 0 ? "user" : "assistant") &&
        typeof t.text === "string" && t.text.trim().length > 0;
    });
}
const utf8Bytes = (s: string) => new TextEncoder().encode(s).byteLength;

// Strict parse of the database answer: any other shape fails closed (the
// caller turns the throw into 503, never into "consented").
function checkedConsent(raw: unknown): ConsentState {
  const r = raw as Record<string, unknown> | null;
  if (
    !r || typeof r !== "object" || typeof r.granted !== "boolean" ||
    !Array.isArray(r.scope) || !r.scope.every(isSensitivity)
  ) throw new Error("consent_shape");
  return { granted: r.granted, scope: r.granted ? r.scope : [] };
}

const consentOk = (granted: boolean, scope: string[]) =>
  Response.json(
    {
      consentVersion: CONSENT_VERSION,
      consentGranted: granted,
      consentScope: scope,
    },
    { headers: { "Cache-Control": "no-store" } },
  );

// PUT = the user's explicit grant, DELETE = withdrawal. The account comes only
// from the verified session; the body can name nothing but version and scope.
async function consentRoute(
  deps: Dependencies,
  req: Request,
  caller: Caller,
): Promise<Response> {
  if (req.method === "DELETE") {
    try {
      await deps.withdrawConsent(caller);
    } catch {
      return json(503, "consent_unavailable");
    }
    return consentOk(false, []);
  }
  if (
    req.headers.get("content-type")?.split(";")[0].trim() !== "application/json"
  ) return json(400, "invalid_request");
  let scope: Sensitivity[];
  try {
    const body = JSON.parse(await limitedBody(req));
    if (
      !body || typeof body !== "object" || Array.isArray(body) ||
      Object.keys(body).some((k) => !["consentVersion", "scope"].includes(k)) ||
      body.consentVersion !== CONSENT_VERSION || !Array.isArray(body.scope) ||
      body.scope.length < 1 || body.scope.length > CONSENT_SCOPES.length ||
      !body.scope.every(isSensitivity) || !body.scope.includes("normal")
    ) throw new Error("shape");
    scope = [...new Set(body.scope as Sensitivity[])];
  } catch {
    return json(400, "invalid_request");
  }
  let recorded: boolean;
  try {
    recorded = await deps.grantConsent(caller, CONSENT_VERSION, scope);
  } catch {
    return json(503, "consent_unavailable");
  }
  // Anything but a clear `true` is not a grant (no live session behind it).
  if (recorded !== true) return json(401, "unauthorized");
  return consentOk(true, scope);
}

export function createAiGateway(deps: Dependencies) {
  return async (req: Request): Promise<Response> => {
    if (!["POST", "GET", "PUT", "DELETE"].includes(req.method)) {
      return json(405, "method_not_allowed");
    }
    let caller: Caller | null;
    let p: Policy;
    try {
      caller = await deps.authenticate(req);
      if (
        !caller || !uuid.test(caller.userId) || !uuid.test(caller.sessionId)
      ) return json(401, "unauthorized");
      // Consent grant/withdraw come before the policy, provider and review
      // gates on purpose: taking consent back must work even while the gateway
      // is disabled or the account is under review.
      if (req.method === "PUT" || req.method === "DELETE") {
        return await consentRoute(deps, req, caller);
      }
      p = await deps.policy();
    } catch {
      return json(503, "gateway_unavailable");
    }
    if (!p || typeof p !== "object" || !validPolicy(p)) {
      return json(503, "gateway_disabled");
    }
    let provider: Provider | null;
    try {
      provider = deps.provider(p);
    } catch {
      return json(503, "provider_unconfigured");
    }
    if (!provider) return json(503, "provider_unconfigured");
    try {
      if (await deps.reviewRequired?.(caller)) {
        return json(409, "review_required");
      }
    } catch {
      return json(503, "review_unavailable");
    }
    if (req.method === "GET") {
      let consent: ConsentState;
      try {
        consent = checkedConsent(
          await deps.consentStatus(caller, CONSENT_VERSION),
        );
      } catch {
        return json(503, "consent_unavailable");
      }
      return Response.json({
        policyVersion: p.version,
        provider: p.provider,
        model: p.model,
        consentVersion: CONSENT_VERSION,
        // The server's own record for this account (LIFE-169). A client shows
        // its consent screen from this, not from a local flag.
        consentGranted: consent.granted,
        consentScope: consent.scope,
        dailyRequests: p.daily_requests,
        maxInputBytes: p.max_input_bytes,
        // Advertised so a client only sends history to a gateway that
        // accepts it (an older deployment answers without this field).
        maxHistoryMessages: MAX_HISTORY_MESSAGES,
        // L2-057: this gateway takes `temporary` (a client sends a temporary
        // chat's text only to a gateway that says so).
        temporaryRequests: true,
      }, { headers: { "Cache-Control": "no-store" } });
    }

    if (
      req.headers.get("content-type")?.split(";")[0].trim() !==
        "application/json"
    ) {
      return json(400, "invalid_request");
    }
    let body: Record<string, unknown>;
    let task: Task;
    let text: string;
    let history: ChatTurn[] | undefined;
    let id: string;
    let digest: string;
    let sensitivity: Sensitivity;
    let background: boolean;
    let temporary: boolean;
    try {
      body = JSON.parse(await limitedBody(req));
      if (
        !body || Array.isArray(body) ||
        Object.keys(body).some((k) =>
          ![
            "id",
            "task",
            "text",
            "history",
            "consentVersion",
            "policyVersion",
            "sensitivity",
            "background",
            "temporary",
          ].includes(k)
        )
      ) throw new Error("shape");
      id = String(body.id);
      if ("background" in body && typeof body.background !== "boolean") {
        throw new Error("shape");
      }
      background = body.background === true;
      if ("temporary" in body && typeof body.temporary !== "boolean") {
        throw new Error("shape");
      }
      temporary = body.temporary === true;
      task = body.task as Task;
      // Privacy class the client declares for the text. It can only add to
      // the classes the server derives itself (task floor and text reading);
      // an unknown name is refused, an absent key adds nothing.
      if ("sensitivity" in body && !isSensitivity(body.sensitivity)) {
        throw new Error("shape");
      }
      sensitivity = "sensitivity" in body
        ? body.sensitivity as Sensitivity
        : "normal";
      if (
        !uuid.test(id) ||
        !["journal_extract", "metrics_extract", "ask", "narrative_extract"]
          .includes(task) ||
        body.policyVersion !== p.version ||
        body.consentVersion !== CONSENT_VERSION || typeof body.text !== "string"
      ) throw new Error("shape");
      text = body.text;
      if ("history" in body) {
        // Extraction tasks never take conversation context.
        if (task !== "ask" || !validHistory(body.history)) {
          throw new Error("history");
        }
        history = body.history.map((t) => ({ role: t.role, text: t.text }));
      }
      const inputBytes = utf8Bytes(text) +
        (history ?? []).reduce((n, t) => n + utf8Bytes(t.text), 0);
      if (!text.trim() || inputBytes > p.max_input_bytes!) {
        throw new Error("input");
      }
      // The provider would refuse these before the paid call: no request at all.
      if (
        !/[^\p{Cc}\p{Cf}\p{Cs}\s]/u.test(text) ||
        ![text, ...(history ?? []).map((t) => t.text)].every((t) =>
          t.isWellFormed()
        )
      ) throw new Error("input");
      // A history-less request keeps the original digest; with history the
      // digest binds the whole conversation sent under this request id.
      // L2-057: a temporary chat's request keeps no fingerprint of its text:
      // its digest is made of the task and its own id only. The request row
      // keeps what every request keeps (account, request id, sign-in session,
      // time, task, policy version, price list, plan, token counts, cost,
      // state); the dialog text aiShareTemporaryNote names the same list.
      const hash = await crypto.subtle.digest(
        "SHA-256",
        new TextEncoder().encode(
          JSON.stringify(
            temporary
              ? [task, "temporary", id]
              : history
              ? [task, text, history]
              : [task, text],
          ),
        ),
      );
      digest = Array.from(
        new Uint8Array(hash),
        (b) => b.toString(16).padStart(2, "0"),
      ).join("");
    } catch {
      return json(400, "invalid_request");
    }
    let needed: Sensitivity[];
    // Consent is read from the server's record, never from the request body:
    // `consentVersion` above is only an echo that the client knows the current
    // text. Checked before reserve so a refused request uses no quota/budget.
    try {
      const consent = checkedConsent(
        await deps.consentStatus(caller, CONSENT_VERSION),
      );
      // The base class, the task's floor, the declared class and the classes
      // the server reads from the text (YENI-12): every one of them must be in
      // the record (the declaration can only add to the set).
      needed = requiredClasses(
        task,
        sensitivity,
        detectClasses([text, ...(history ?? []).map((t) => t.text)]),
      );
      const held = consent.granted ? consent.scope : [];
      const missing = needed.filter((c) => !held.includes(c));
      if (missing.length > 0) {
        // Class names only: never the text or the term that matched.
        return Response.json({ error: "consent_required", missing }, {
          status: 403,
          headers: { "Cache-Control": "no-store" },
        });
      }
    } catch {
      return json(503, "consent_unavailable");
    }
    let reservation: Reservation;
    try {
      reservation = await deps.reserve(caller, id, digest, p.version, task, {
        version: CONSENT_VERSION,
        classes: needed,
      }, background);
    } catch {
      return json(503, "quota_unavailable");
    }
    if (
      !reservation || typeof reservation !== "object" ||
      reservation.outcome !== "reserved" || !reservation.lease ||
      !uuid.test(reservation.lease)
    ) {
      const denied = reservation?.outcome;
      if (["review_required", "request_not_retryable"].includes(denied)) {
        return json(409, denied);
      }
      if (denied === "concurrent_limit") {
        // The account's own place can be held by a request that died; the
        // database then names the time until it closes.
        const wait = reservation.retry_after;
        return json(
          429,
          denied,
          Number.isSafeInteger(wait) &&
            wait! >= RETRY_AFTER_CONCURRENT_SECONDS &&
            wait! <= RETRY_AFTER_OWN_PLACE_MAX_SECONDS
            ? wait
            : RETRY_AFTER_CONCURRENT_SECONDS,
        );
      }
      if (denied === "rate_limit") {
        return json(429, denied, RETRY_AFTER_RATE_SECONDS);
      }
      if (
        [
          "daily_limit",
          "rate_limit",
          "concurrent_limit",
          "budget_limit",
          "budget_overrun",
          "background_paused",
        ]
          .includes(denied)
      ) return json(429, denied);
      if (
        ["pending", "succeeded", "uncertain", "idempotency_conflict"].includes(
          denied,
        )
      ) return json(409, denied);
      // This id ended before the paid call; a new request needs a new id.
      if (denied === "released") return json(503, "provider_unavailable");
      if (denied === "consent_required") return json(403, "consent_required");
      if (denied === "entitlement_required") {
        return json(403, "entitlement_required");
      }
      if (denied === "unauthorized") return json(401, "unauthorized");
      return json(503, "quota_unavailable");
    }
    const lease = reservation.lease;
    let terminal: TerminalReceipt | undefined;
    let reserveAmount = estimatedReserve(p);
    let estimateStarted = false;
    let estimateConfirmed = false;
    let acceptingReceipt = true;
    let answered = false;
    const reconcile = async () => {
      if (!terminal || !deps.reconcile) return false;
      try {
        return await deps.reconcile(caller!, id, lease, terminal);
      } catch {
        return false;
      } // No proof/DB confirmation: keep the hold.
    };
    // Measured spend on an unusable/refused answer is settled as real usage;
    // null = usage not provable, caller falls back to the uncertain rule.
    const settleRejected = async (
      kind: ModelOutputKind,
      u: { inputTokens: number; outputTokens: number },
    ): Promise<Response | null> => {
      if (
        (p.provider === "anthropic" && p.model === "claude-haiku-5-5" &&
          !estimateConfirmed) ||
        !count(u.inputTokens) || !count(u.outputTokens) ||
        u.inputTokens > p.input_context_ceiling_tokens! ||
        u.outputTokens > p.max_output_tokens!
      ) return null;
      const cost = usageCost(p, u.inputTokens, u.outputTokens);
      if (!count(cost)) return null;
      let ok = false;
      try {
        ok = await deps.settle(caller!, id, lease, cost, "succeeded", u);
      } catch { /* treated as unsettled below */ }
      if (!ok) {
        await reconcile();
        return json(503, "settlement_unavailable");
      }
      return json(kind === "model_refused" ? 422 : 502, kind);
    };
    try {
      // Exactly one provider attempt. No automatic fallback provider or retries.
      // Output tokens MUST include thinking/reasoning if an adapter ever allows it.
      const out = await withDeadline(
        Math.min(deps.providerDeadlineMs ?? 20000, 20000),
        (signal) =>
          provider!.complete({
            task,
            text,
            ...(history ? { history } : {}),
            model: p.model!,
            maxOutputTokens: p.max_output_tokens!,
            thinking: "disabled",
            signal,
            onEstimate: async (tokens) => {
              if (
                !acceptingReceipt || signal.aborted || estimateStarted ||
                !positive(tokens) ||
                tokens > p.max_input_estimate_tokens! ||
                !deps.estimateReservation
              ) return false;
              estimateStarted = true;
              const confirmed = await deps.estimateReservation(
                caller!,
                id,
                lease,
                tokens,
              );
              if (!confirmed || signal.aborted || !acceptingReceipt) {
                return false;
              }
              reserveAmount = estimatedReserve(p, tokens);
              estimateConfirmed = true;
              return true;
            },
            onTerminal: (receipt) => {
              if (acceptingReceipt) terminal = receipt;
            },
          }),
      );
      answered = true;
      if (
        (p.provider === "anthropic" && p.model === "claude-haiku-5-5" &&
          !estimateConfirmed) ||
        !count(out.inputTokens) || !count(out.outputTokens) ||
        out.inputTokens > p.input_context_ceiling_tokens! ||
        out.outputTokens > p.max_output_tokens!
      ) throw new Error("output");
      if (
        !validResult(task, out.result) ||
        new TextEncoder().encode(JSON.stringify(out.result)).byteLength >
          p.max_output_bytes!
      ) {
        const rejected = await settleRejected("model_output_invalid", {
          inputTokens: out.inputTokens,
          outputTokens: out.outputTokens,
        });
        if (rejected) return rejected;
        throw new Error("output");
      }
      const cost = usageCost(p, out.inputTokens, out.outputTokens);
      if (!count(cost)) throw new Error("usage");
      // Never clip known debt to the estimate. SQL records actual usage/cost
      // atomically and freezes global admission on any reservation overrun.
      if (
        !await deps.settle(caller, id, lease, cost, "succeeded", {
          inputTokens: out.inputTokens,
          outputTokens: out.outputTokens,
        })
      ) {
        await reconcile(); // Full charge only, never a refund on an ambiguous save.
        return json(503, "settlement_unavailable");
      }
      return Response.json({ id, result: out.result }, {
        headers: { "Cache-Control": "no-store" },
      });
    } catch (error) {
      // Operators need the failing stage; nothing else is logged (no text,
      // user, request id, key or provider body).
      console.error(JSON.stringify({
        event: "ai_gateway_provider_failure",
        stage: failureStage(error),
        estimateConfirmed,
        terminal: Boolean(terminal),
      }));
      if (error instanceof ModelOutputError) {
        const rejected = await settleRejected(error.kind, error.usage);
        if (rejected) return rejected;
      } else if (
        // haiku.ts makes the paid call only after a confirmed count.
        p.provider === "anthropic" && !estimateConfirmed && !answered &&
        !terminal && deps.release
      ) {
        try {
          if (await deps.release(caller, id, lease)) {
            return json(503, "provider_unavailable");
          }
        } catch { /* not released: the rule below applies */ }
      }
      // An HTTP error/abort is not proof of zero bill. Keep/charge the entire
      // estimated reservation (SQL reads the row, never stale local amount); never free it for a client retry. The database ends the review after ten minutes; the charge stays.
      try {
        await deps.settle(caller, id, lease, reserveAmount, "uncertain");
      } catch { /* held in DB */ }
      await reconcile();
      return json(409, terminal ? "request_not_retryable" : "review_required");
    } finally {
      // No background DB work after a deadline/response. A late receipt is not
      // an instruction to free a hold; a durable recovery path needs proof.
      acceptingReceipt = false;
    }
  };
}
