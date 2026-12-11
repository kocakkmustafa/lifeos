// YENI-12: the server's own, conservative reading of which privacy classes a
// request's text carries. It extends the existing consent check (handler.ts
// `requiredClasses`, LIFE-194 task floor) and is not a second contract: the
// result can only RAISE the set of classes a request needs, never lower it.
// A client that declares a lower class than the text carries (or none) is
// still held to the class the server found. Only `health` and `finance` are
// detected; `relationships` stays a client declaration (names and phrases are
// too ambiguous to read safely). Turkish and English terms only: other
// languages fall back to the task floor and the client's declaration.
import type { Sensitivity } from "./handler.ts";

const HEALTH_TERMS = [
  "kalori",
  "uyku",
  "tansiyon",
  "ilaç",
  "hastane",
  "doktor",
  "nabız",
  "diyet",
  "kan şekeri",
  "depresyon",
  "calorie",
  "sleep",
  "blood pressure",
  "medication",
  "diagnos",
  "symptom",
  "heart rate",
  "therapy",
  "depress",
  "anxiety",
];

const FINANCE_TERMS = [
  "maaş",
  "harcama",
  "borç",
  "kredi",
  "fatura",
  "yatırım",
  "bütçe",
  "iban",
  "birikim",
  "faiz",
  "salary",
  "expense",
  "debt",
  "loan",
  "invoice",
  "mortgage",
  "budget",
  "savings",
  "interest rate",
];

const mentions = (haystack: string, terms: readonly string[]) =>
  terms.some((t) => haystack.includes(t));

/** Classes (beyond `normal`) the server finds in the given texts. */
export function detectClasses(texts: readonly string[]): Sensitivity[] {
  const lower = texts.join("\n").toLocaleLowerCase("tr");
  // Dotted/dotless i differ between the locales: read the text both ways.
  const plain = texts.join("\n").toLowerCase();
  const found: Sensitivity[] = [];
  if (mentions(lower, HEALTH_TERMS) || mentions(plain, HEALTH_TERMS)) {
    found.push("health");
  }
  if (mentions(lower, FINANCE_TERMS) || mentions(plain, FINANCE_TERMS)) {
    found.push("finance");
  }
  return found;
}
