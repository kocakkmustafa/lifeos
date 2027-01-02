// L2-148: turns what the database hands out into one mail. Kind, time and count,
// in words from this file. A code that is not in the lists below is shown as
// unknown and never copied, so nothing the database could hold gets out.
import type { Mail } from "./smtp.ts";

export type Entry = {
  kind: string;
  subject: string;
  openedAt: string;
  closedAt?: string | null;
  phase?: "start" | "again" | "end";
  count: number;
};
export type Taken = {
  lease: string;
  daily: boolean;
  notices: Entry[];
  open: Entry[];
  more: number;
};

/** What happened, and what the number counts. */
const KINDS: Record<string, [string, string]> = {
  job_late: ["İş zamanında çalışmadı", "dakikadır"],
  job_stuck: ["İş takıldı, bitmiyor", "dakikadır"],
  backup_late: ["Yedek gecikti ya da hiç alınmadı", "saattir"],
  retention_overdue: ["Süresi dolan kayıtlar silinmedi", "kayıt"],
  access_refused: ["Çok sayıda izinsiz erişim denemesi", "deneme, son 1 saat"],
  access_rights_changed: ["Erişim hakları değişti", "değişiklik"],
  budget_used: ["Yapay zekâ harcaması sınıra geldi", "yüzde kullanıldı"],
  mail_failing: ["Alarm postası gönderilemedi", "bildirim bekledi"],
  check_failed: ["Denetimin kendisi hata verdi", "kural çalışmadı"],
};

/** News, no fault: said once, with a word of its own and without an end. */
const NEWS: Record<string, [string, string]> = {
  first_paid: [
    "İlk ücretli plan aboneliği geldi (mağaza denemesi de olabilir)",
    "abonelik",
  ],
};

const SUBJECTS: Record<string, string> = {
  "redrive-failed-subscription-writes": "abonelik yazımlarını yineleme",
  "purge-sync-pairing-sessions": "eski eşleştirme kayıtlarını silme",
  "ai-gateway-close-open-requests": "açık kalan yapay zekâ isteklerini kapatma",
  "ops-alarm-check": "alarm denetimi",
  "ops-alarm-send": "alarm postası",
  "database": "veritabanı",
  "sync-pairing-sessions": "eşleştirme kayıtları",
  "mcp": "dış erişim kapısı",
  "apple-asn-v2": "Apple abonelik kapısı",
  "google-rtdn": "Google abonelik kapısı",
  "day-70": "günlük tutarın yüzde 70'i",
  "day-90": "günlük tutarın yüzde 90'ı",
  "day-100": "günlük tutarın tamamı",
  "month-70": "aylık tutarın yüzde 70'i",
  "month-90": "aylık tutarın yüzde 90'ı",
  "month-100": "aylık tutarın tamamı",
  "stopped": "yeni istek alınmıyor",
  "mail": "posta",
  "subscription": "mağaza aboneliği",
};

export const UNKNOWN = "bilinmeyen";

const known = <T>(list: Record<string, T>, key: string): T | undefined =>
  Object.prototype.hasOwnProperty.call(list, key) ? list[key] : undefined;

function clock(iso: string | null | undefined): string {
  const at = new Date(iso ?? "");
  if (Number.isNaN(at.getTime())) return UNKNOWN;
  const show = (timeZone: string) =>
    new Intl.DateTimeFormat("sv-SE", {
      timeZone,
      dateStyle: "short",
      timeStyle: "short",
    }).format(at);
  return `${show("Europe/Istanbul")} (UTC ${show("UTC")})`;
}

function entry(e: Entry): string {
  const news = known(NEWS, e.kind);
  const stopped = e.kind === "budget_used" && e.subject === "stopped";
  const [what, unit] = stopped
    ? ["Yapay zekâ kapısı durdu", "kapı"]
    : news ?? known(KINDS, e.kind) ?? [UNKNOWN, ""];
  const where = known(SUBJECTS, e.subject) ?? UNKNOWN;
  const over = e.phase === "end";
  const word = over ? "BİTTİ" : e.phase === "again" ? "YENİDEN" : "ALARM";
  const lines = [`${news ? "HABER" : word}: ${what} · ${where}`];
  lines.push(`  ${news ? "Görüldü" : "Başladı"}: ${clock(e.openedAt)}`);
  if (over) lines.push(`  Bitti: ${clock(e.closedAt)}`);
  const count = Number.isSafeInteger(e.count) ? String(e.count) : UNKNOWN;
  lines.push(`  Sayı: ${count} ${unit}`.trimEnd());
  return lines.join("\n");
}

export function buildMail(taken: Taken): Mail {
  const ended = taken.notices.filter((n) => n.phase === "end").length;
  const again = taken.notices.filter((n) => n.phase === "again").length;
  const news =
    taken.notices.filter((n) => known(NEWS, n.kind) !== undefined).length;
  const started = taken.notices.length - ended - again - news;
  const parts = [
    started > 0 ? `${started} yeni alarm` : "",
    news > 0 ? `${news} haber` : "",
    again > 0 ? `${again} alarmda yeni değişiklik` : "",
    ended > 0 ? `${ended} alarm bitti` : "",
    taken.notices.length === 0
      ? taken.open.length > 0
        ? `bekçi çalışıyor, ${taken.open.length} alarm açık`
        : "bekçi çalışıyor, açık alarm yok"
      : "",
  ].filter(Boolean);

  const text = taken.notices.map(entry);
  if (taken.more > 0) {
    text.push(`${taken.more} bildirim daha var, sıradaki postada.`);
  }
  if (taken.daily) {
    text.push(
      taken.open.length === 0
        ? "Günlük durum: bekçi çalışıyor, açık alarm yok."
        : `Günlük durum: bekçi çalışıyor. Açık alarmlar:\n\n${
          taken.open.map(entry).join("\n\n")
        }`,
      "Bu posta her sabah gelir. Gelmediği gün bekçi çalışmıyor demektir.",
    );
  }
  return { subject: `LifeOS: ${parts.join(", ")}`, text: text.join("\n\n") };
}

/** The database's answer, or null when there is nothing to send. */
export function readTaken(raw: unknown): Taken | null {
  const answer = raw as Partial<Taken> | null;
  if (answer === null || typeof answer !== "object") {
    throw new Error("unexpected answer");
  }
  if (answer.lease === null) return null;
  if (
    typeof answer.lease !== "string" || typeof answer.daily !== "boolean" ||
    !Array.isArray(answer.notices) || !Array.isArray(answer.open) ||
    typeof answer.more !== "number"
  ) throw new Error("unexpected answer");
  return answer as Taken;
}
