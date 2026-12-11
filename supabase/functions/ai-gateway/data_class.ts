// YENI-12: the server's own, conservative reading of which privacy classes a
// request's text carries. It extends the existing consent check (handler.ts
// `requiredClasses`, LIFE-194 task floor) and is not a second contract: the
// result can only RAISE the set of classes a request needs, never lower it.
// Only `health` and `finance` are detected; `relationships` stays a client
// declaration (names and phrases are too ambiguous to read safely). Turkish and
// English terms only: other languages fall back to the task floor and the
// client's declaration. The handler applies this only when the operator has
// switched it on (`classDetect` port, default off).
import type { Sensitivity } from "./handler.ts";

const FOLD: Record<string, string> = {
  "ç": "c",
  "ğ": "g",
  "ı": "i",
  "ö": "o",
  "ş": "s",
  "ü": "u",
  "â": "a",
  "î": "i",
  "û": "u",
};

/** Lower-case, fold Turkish letters to ASCII, collapse whitespace. */
export function fold(s: string): string {
  return s.replace(/İ/g, "i").toLowerCase()
    .replace(/[çğıöşüâîû]/g, (c) => FOLD[c])
    .replace(/\s+/g, " ");
}

// Turkish terms: a word-START boundary only, because Turkish takes suffixes
// ("uykusuz", "ilaçlarım"). English terms: word start and an optional plural or
// verb ending, so "sleeper" and "Sloane" do not match. Terms are written with
// their own letters and folded when the patterns are built.
const START = "(?<![\\p{L}\\p{N}])";
const tr = (term: string, tail = "") => `${START}${fold(term)}${tail}`;
const en = (term: string) =>
  `${START}${fold(term)}(?:s|es|ed|ing)?(?![\\p{L}\\p{N}])`;

const HEALTH = new RegExp(
  [
    tr("kalori"),
    tr("uyku"),
    tr("tansiyon"),
    tr("ilaç"),
    tr("hastane"),
    // "doktora tezi" (doctorate) is not health; "doktorum", "doktoruma" are.
    tr("doktor", "(?!a(?![\\p{L}\\p{N}]))"),
    tr("nabız"),
    tr("diyet"),
    tr("kan şekeri"),
    tr("depresyon"),
    en("calorie"),
    en("sleep"),
    en("blood pressure"),
    en("medication"),
    en("diagnosis"),
    en("symptom"),
    en("heart rate"),
    en("therapy"),
    en("depression"),
    en("anxiety"),
  ].join("|"),
  "u",
);

const FINANCE = new RegExp(
  [
    tr("maaş"),
    tr("harcama"),
    tr("borç"),
    tr("kredi"),
    tr("fatura"),
    tr("yatırım"),
    tr("bütçe"),
    tr("iban"),
    tr("birikim"),
    tr("faiz"),
    en("salary"),
    en("expense"),
    en("debt"),
    en("loan"),
    en("invoice"),
    en("mortgage"),
    en("budget"),
    en("saving"),
    en("interest rate"),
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
