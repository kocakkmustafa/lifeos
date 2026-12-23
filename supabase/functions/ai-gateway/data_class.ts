// YENI-12: the server's own, conservative reading of which privacy classes a
// request's text carries. It extends the existing consent check (handler.ts
// `requiredClasses`, LIFE-194 task floor) and is not a second contract: the
// result can only RAISE the set of classes a request needs, never lower it.
// Always on: the class is the server's decision, so a client that declares a
// lower class, or none, is treated by what the text says. It reads the app's
// own languages; a text in a script it cannot read counts as every class. It is
// a heuristic that catches common cases, not a guarantee: a text that spells
// terms apart ("s-a-l-a-r-y") or uses words not in the lists passes under the
// task floor and the client's declaration.
import type { Sensitivity } from "./handler.ts";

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
  "ł": "l",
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

// The app's other Latin-script languages: word starts, like the Turkish terms.
// "·" stands for the space inside a term.
const LATIN: Record<Exclude<Sensitivity, "normal">, string> = {
  health: `
    schlaf arzt ärzt krank medikament blutdruck schmerz krebs diabet
    gewicht gesundheit therapie symptom sommeil dormi médicament malad
    douleur tension·artérielle santé dépress hôpita sueño medic enferm
    dolor presión·arterial salud hospita ansiedad embaraz doença doente
    saúde remédio pressão·arterial sonno malat salute farmac
    pressione·sanguigna ospedal bezsenn spałem spałam lekarz lekarst chorob
    ciśnieni zdrow szpital tidur obat dokter sakit penyakit tekanan·darah
    kesehatan`,
  finance: `
    gehalt geld schulden kredit rechnung miete steuern ausgabe einkommen
    bezahl zinsen hypothek salaire argent dette factur loyer impôt dépens
    revenu banque épargne emprunt dinero sueldo salario deuda alquiler
    impuesto gasto gasté ingresos ahorr hipoteca préstamo dinheiro dívida
    aluguel aluguer poupan empréstimo gastei despesa soldi stipendio debiti
    bollett affitto tasse spese risparmi mutuo reddito prestito pieniądz
    pieniędz wynagrodz pensj długi rachun czynsz podat wydat oszczędn
    pożyczk zarob uang gaji utang hutang tagihan pajak pengeluaran tabungan
    pinjaman cicilan`,
  relationships: `
    eşim sevgili kocam(?!an) boşan nişanlı aldat ehemann ehefrau scheidung
    mon·mari ma·femme divorc petite·amie petit·ami esposa esposo marido
    marito mia·moglie namorad novio novia fidanzat mój·mąż moja·żona rozwód
    rozwod suami istri pacar cerai`,
};
// Japanese, Chinese, Korean and Hindi: no word boundary, and matched without
// `fold`, which would drop vowel signs that carry the meaning.
const OTHER: Record<Exclude<Sensitivity, "normal">, string> = {
  health: `
    睡眠 眠れ 薬 病 医者 血圧 体重 カロリー 痛み 健康 糖尿 失眠 睡觉 睡覺 药 藥 医生 醫生 血压 血壓 體重 卡路里 疼 医院
    醫院 抑郁 憂鬱 수면 불면 잠을 약을 약국 병원 의사 혈압 체중 칼로리 통증 건강 당뇨 우울 नींद दवा डॉक्टर
    बीमार रक्तचाप दर्द स्वास्थ्य अस्पताल वजन वज़न कैलोरी`,
  finance: `
    給料 給与 借金 家賃 お金 税 稅 請求書 貯金 貯蓄 支出 収入 ローン 銀行 予算 投資 工资 工資 薪水 债 債 贷款 貸款 房租
    账单 帳單 存款 钱 錢 花费 預算 预算 投资 银行 收入 월급 급여 빚 대출 월세 세금 돈 저축 지출 수입 은행 예산 투자
    पैसा पैसे वेतन तनख्वाह कर्ज किराया बैंक खर्च बचत निवेश लोन`,
  relationships: `
    妻 離婚 恋人 旦那 彼氏 (?<!大)丈夫 老公 老婆 离婚 男朋友 女朋友 남편 아내 남자친구 여자친구 이혼 애인 पति पत्नी
    तलाक`,
};
const plain = (s: string) => s.normalize("NFKC").replace(/\p{Cf}/gu, "");
const words = (list: string) => list.trim().split(/\s+/);
const latin = (list: string) =>
  words(list).map((w) => {
    const [, term, tail] = /^(.*?)(\(.*)?$/.exec(w.replaceAll("·", " "))!;
    return tr(term, tail ?? "");
  });
// Three letters in a row of a script none of the lists cover, not right after a
// Latin letter: those are look-alikes inside a word, which `fold` reads.
const UNREAD =
  /(?<!\p{Script=Latin})(?:(?![\p{Script=Latin}\p{Script=Han}\p{Script=Hiragana}\p{Script=Katakana}\p{Script=Hangul}\p{Script=Devanagari}\p{Script=Common}\p{Script=Inherited}])\p{L}){3}/u;

const RELATIONSHIPS_EN = [
  en("husband"),
  en("wife"),
  en("wives"),
  en("spouse"),
  en("girlfriend"),
  en("boyfriend"),
  en("fiance"),
  en("fiancee"),
  en("divorce"),
  en("my ex"),
];

const HEALTH = new RegExp(
  [
    ...latin(LATIN.health),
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
    en("pregnant"),
    en("pregnancy"),
    en("surgery"),
    en("migraine"),
    en("diet"),
    en("overweight"),
    en("my weight"),
    en("lose weight"),
    en("blood sugar"),
    en("blood test"),
    tr("hamile"),
    tr("gebelik"),
    tr("ameliyat"),
    tr("migren"),
  ].join("|"),
  "u",
);

const FINANCE = new RegExp(
  [
    ...latin(LATIN.finance),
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

const RELATIONSHIPS = new RegExp(
  [...latin(LATIN.relationships), ...RELATIONSHIPS_EN].join("|"),
  "u",
);
const other = (list: string) =>
  new RegExp(words(list).map((w) => w.normalize("NFKC")).join("|"), "u");
const READERS = [
  ["health", HEALTH, other(OTHER.health)],
  ["finance", FINANCE, other(OTHER.finance)],
  ["relationships", RELATIONSHIPS, other(OTHER.relationships)],
] as const;

/** Classes (beyond `normal`) the server finds in the given texts. */
export function detectClasses(texts: readonly string[]): Sensitivity[] {
  const raw = plain(texts.join("\n"));
  const text = fold(raw);
  const unread = UNREAD.test(raw);
  return READERS
    .filter(([, a, b]) => unread || a.test(text) || b.test(raw))
    .map(([name]) => name);
}
