// YENI-12: the server's own, conservative reading of which privacy classes a
// request's text carries. It extends the existing consent check (handler.ts
// `requiredClasses`, LIFE-194 task floor) and is not a second contract: the
// result can only RAISE the set of classes a request needs, never lower it.
// Only `health` and `finance` are detected; `relationships` stays a client
// declaration (names and phrases are too ambiguous to read safely). Turkish and
// English terms only: other languages fall back to the task floor and the
// client's declaration. The handler applies this only when the operator has
// switched it on (`classDetect` port, default off). It is a heuristic that
// catches common cases, not a guarantee: a client that spells terms apart
// ("s-a-l-a-r-y") or uses words not in the list passes under the floor and its
// declaration.
import type { Sensitivity } from "./handler.ts";

/** The AI_TEXT_CLASS_DETECT value: only "1" or "true" (any case, trimmed) is on. */
export function switchOn(value: string | undefined): boolean {
  const v = (value ?? "").trim().toLowerCase();
  return v === "1" || v === "true";
}

// Letters that survive NFKD + mark stripping but read as Latin: the dotless
// Turkish i and common Cyrillic/Greek look-alikes (lower case).
const FOLD: Record<string, string> = {
  "ı": "i",
  "а": "a",
  "е": "e",
  "о": "o",
  "р": "p",
  "с": "c",
  "у": "y",
  "х": "x",
  "і": "i",
  "ѕ": "s",
  "ј": "j",
  "к": "k",
  "м": "m",
  "т": "t",
  "н": "h",
  "в": "b",
  "ԁ": "d",
  "α": "a",
  "ε": "e",
  "ο": "o",
  "ρ": "p",
  "ι": "i",
  "κ": "k",
  "τ": "t",
  "ν": "v",
  "υ": "u",
  "χ": "x",
};
const FOLD_RE = new RegExp(`[${Object.keys(FOLD).join("")}]`, "gu");
// Upper-case Greek look-alikes, mapped before lower-casing: their lower-case
// forms (ν, η, μ...) read as other Latin letters.
const UPPER: Record<string, string> = {
  "Α": "A",
  "Β": "B",
  "Ε": "E",
  "Ζ": "Z",
  "Η": "H",
  "Ι": "I",
  "Κ": "K",
  "Μ": "M",
  "Ν": "N",
  "Ο": "O",
  "Ρ": "P",
  "Τ": "T",
  "Υ": "Y",
  "Χ": "X",
};
const UPPER_RE = new RegExp(`[${Object.keys(UPPER).join("")}]`, "gu");

/**
 * Compatibility-decompose (fullwidth and similar forms become ASCII, "ş"
 * becomes "s" + mark), drop combining marks and invisible format characters
 * (zero-width space, soft hyphen, joiners), lower-case, fold the remaining
 * look-alike letters to Latin, collapse whitespace.
 */
export function fold(s: string): string {
  return s.normalize("NFKD")
    .replace(/[\p{M}\p{Cf}]/gu, "")
    .replace(UPPER_RE, (c) => UPPER[c])
    .toLowerCase()
    .replace(FOLD_RE, (c) => FOLD[c])
    .replace(/\s+/g, " ");
}

// Turkish terms: a word-START boundary only, because Turkish takes suffixes
// ("uykusuz", "ilaçlarım"). English terms: word start and an optional plural or
// verb ending, so "sleeper" and "Sloane" do not match; a final "y" also takes
// "ies". A digit before a term does not stop it ("2200kalori"). Terms are
// written with their own letters and folded when the patterns are built.
const START = "(?<!\\p{L})";
const END = "(?![\\p{L}\\p{N}])";
const tr = (term: string, tail = "") => `${START}${fold(term)}${tail}`;
const en = (term: string) => {
  const t = fold(term);
  const stem = t.endsWith("y") ? `${t.slice(0, -1)}(?:y|ie)` : t;
  return `${START}${stem}(?:s|es|d|ed|ing|less)?${END}`;
};

const HEALTH = new RegExp(
  [
    tr("kalori"),
    tr("uyku"),
    tr("uyuy"),
    tr("uyudu"),
    tr("uyuma"),
    tr("tansiyon"),
    tr("ilaç"),
    tr("hasta"),
    tr("ağrı"),
    // "doktora" is also "doctorate"; a false positive refuses (safe direction),
    // while "doktora gittim" (went to the doctor) must be read.
    tr("doktor"),
    tr("nabız"),
    tr("diyet"),
    tr("kilo", "(?!metre)"),
    tr("kan şekeri"),
    tr("depresyon"),
    tr("diyabet"),
    tr("kanser"),
    en("calorie"),
    en("sleep"),
    en("slept"),
    en("blood pressure"),
    en("medication"),
    en("medicine"),
    en("pill"),
    en("insulin"),
    en("diabetes"),
    en("cancer"),
    en("doctor"),
    en("hospital"),
    en("diagnosis"),
    en("diagnose"),
    en("symptom"),
    en("heart rate"),
    tr("sağlı"), // sağlık, sağlığım

    en("therapy"),
    en("therapist"),
    en("medical"),
    en("drug"),
    en("depression"),
    en("depressed"),
    en("anxiety"),
  ].join("|"),
  "u",
);

const FINANCE = new RegExp(
  [
    tr("maaş"),
    tr("harca"),
    tr("borç"),
    tr("kredi"),
    tr("fatura"),
    tr("yatırım"),
    tr("bütçe"),
    tr("iban"),
    tr("birikim"),
    tr("faiz"),
    // "paragraf", "paralel", "paraşüt", "parazit", "parantez" are not money.
    tr("para", "(?!graf|lel|sut|zit|ntez|metre|f)"),
    tr("kira", "(?!z)"),
    tr("banka"),
    tr("vergi"),
    tr("taksit"),
    en("salary"),
    en("expense"),
    en("debt"),
    en("loan"),
    en("invoice"),
    en("mortgage"),
    en("budget"),
    en("saving"),
    en("interest rate"),
    en("money"),
    en("rent"),
    en("bank"),
    en("tax"),
    en("credit card"),
    en("spend"),
    en("spent"),
    en("payment"),
    en("paid"),
    en("income"),
  ].join("|"),
  "u",
);

/** Classes (beyond `normal`) the server finds in the given texts. */
export function detectClasses(texts: readonly string[]): Sensitivity[] {
  const text = fold(texts.join("\n"));
  const found: Sensitivity[] = [];
  if (HEALTH.test(text)) found.push("health");
  if (FINANCE.test(text)) found.push("finance");
  return found;
}
