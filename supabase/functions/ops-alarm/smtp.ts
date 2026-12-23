// L2-148: hands one mail to the mail server that is set, over TLS on port 465
// (the platform lets nothing out on 25 and 587). Plain SMTP, so any mail account
// works and no further service is needed.
//
// An error carries the number of the server's answer, never its text: servers
// repeat addresses in it.
export type Mailbox = {
  host: string;
  user: string;
  password: string;
  from: string;
  to: string;
};
export type Mail = { subject: string; text: string };

type Conn = {
  read(p: Uint8Array): Promise<number | null>;
  write(p: Uint8Array): Promise<number>;
  close(): void;
};
export type Connect = (host: string, port: number) => Promise<Conn>;

const PORT = 465;
const TIMEOUT_MS = 20_000;
const MAX_ANSWER = 16_384;

export class MailError extends Error {
  /** 0: no usable answer. */
  constructor(readonly code: number) {
    super(`mail_${code}`);
  }
}

/** One plain address: nothing that could end a line or add a receiver. */
export function isAddress(value: string): boolean {
  return value.length <= 254 &&
    /^[A-Za-z0-9.!#$%&'*+\/=?^_`{|}~-]+@[A-Za-z0-9-]+(\.[A-Za-z0-9-]+)+$/.test(
      value,
    );
}

export function isHost(value: string): boolean {
  return /^[A-Za-z0-9-]+(\.[A-Za-z0-9-]+)+$/.test(value);
}

function base64(text: string): string {
  let binary = "";
  for (const byte of new TextEncoder().encode(text)) {
    binary += String.fromCharCode(byte);
  }
  return btoa(binary);
}

/** RFC 2047, in pieces that fit a header line and never split a letter. */
function headerText(text: string): string {
  const parts: string[] = [];
  let part = "";
  for (const letter of text) {
    if (new TextEncoder().encode(part + letter).length > 42) {
      parts.push(part);
      part = "";
    }
    part += letter;
  }
  parts.push(part);
  return parts.map((p) => `=?UTF-8?B?${base64(p)}?=`).join("\r\n ");
}

export function rawMail(
  box: Mailbox,
  mail: Mail,
  at = new Date(),
  id: string = crypto.randomUUID(),
): string {
  const body = base64(mail.text).replace(/.{76}(?=.)/g, "$&\r\n");
  return [
    `From: LifeOS <${box.from}>`,
    `To: <${box.to}>`,
    `Subject: ${headerText(mail.subject)}`,
    `Date: ${at.toUTCString().replace("GMT", "+0000")}`,
    `Message-ID: <${id}@${box.from.split("@")[1]}>`,
    "Auto-Submitted: auto-generated",
    "MIME-Version: 1.0",
    "Content-Type: text/plain; charset=utf-8",
    "Content-Transfer-Encoding: base64",
    "",
    body,
    "",
  ].join("\r\n");
}

export async function sendMail(
  box: Mailbox,
  mail: Mail,
  connect: Connect = (hostname, port) => Deno.connectTls({ hostname, port }),
  timeoutMs = TIMEOUT_MS,
): Promise<void> {
  let conn: Conn | undefined;
  let timer: ReturnType<typeof setTimeout> | undefined;
  let late = false;
  const limit = new Promise<never>((_, reject) => {
    timer = setTimeout(() => {
      late = true;
      reject(new MailError(0));
    }, timeoutMs);
  });
  const work = (async () => {
    conn = await connect(box.host, PORT);
    if (late) return conn.close();
    await talk(conn, box, mail);
  })();
  work.catch(() => {}); // after the limit nobody waits for it any more
  try {
    await Promise.race([work, limit]);
  } catch (error) {
    throw error instanceof MailError ? error : new MailError(0);
  } finally {
    clearTimeout(timer);
    try {
      conn?.close();
    } catch { /* already closed */ }
  }
}

async function talk(conn: Conn, box: Mailbox, mail: Mail): Promise<void> {
  const encoder = new TextEncoder();
  const decoder = new TextDecoder();
  let buffer = "";

  const send = async (text: string) => {
    let bytes = encoder.encode(text);
    while (bytes.length > 0) bytes = bytes.subarray(await conn.write(bytes));
  };
  const line = async (): Promise<string> => {
    while (!buffer.includes("\n")) {
      const chunk = new Uint8Array(1024);
      const n = await conn.read(chunk);
      if (n === null || buffer.length > MAX_ANSWER) throw new MailError(0);
      buffer += decoder.decode(chunk.subarray(0, n), { stream: true });
    }
    const end = buffer.indexOf("\n");
    const out = buffer.slice(0, end).trimEnd();
    buffer = buffer.slice(end + 1);
    return out;
  };
  const expect = async (...wanted: number[]): Promise<void> => {
    let text: string;
    let lines = 0;
    do {
      text = await line();
      if (!/^\d{3}([ -]|$)/.test(text) || ++lines > 100) throw new MailError(0);
    } while (text[3] === "-");
    const code = Number(text.slice(0, 3));
    if (!wanted.includes(code)) throw new MailError(code);
  };

  await expect(220);
  await send("EHLO lifeos.invalid\r\n");
  await expect(250);
  await send(`AUTH PLAIN ${base64(`\0${box.user}\0${box.password}`)}\r\n`);
  await expect(235);
  await send(`MAIL FROM:<${box.from}>\r\n`);
  await expect(250);
  await send(`RCPT TO:<${box.to}>\r\n`);
  await expect(250, 251); // 251: taken, and passed on to where the box is now
  await send("DATA\r\n");
  await expect(354);
  // Base64 and headers of ours: no line starts with a dot.
  await send(`${rawMail(box, mail)}.\r\n`);
  await expect(250);
  // Taken. What comes now cannot undo it.
  await send("QUIT\r\n").catch(() => {});
}
