// L2-148: the mail itself, against a mail server that lives in memory.
import {
  type Connect,
  isAddress,
  isHost,
  type Mailbox,
  MailError,
  rawMail,
  sendMail,
} from "./smtp.ts";

function assert(ok: unknown, message = "assertion failed"): asserts ok {
  if (!ok) throw new Error(message);
}

const box: Mailbox = {
  host: "mail.example.invalid",
  user: "sender",
  password: ["made", "up"].join("-"),
  from: "from@example.invalid",
  to: "to@example.invalid",
};
const mail = {
  subject: "LifeOS: 2 yeni alarm, 1 alarm bitti ığüşöç",
  text: "İş\n.\nson",
};

/** Answers each command by its first word; `answers` replaces single ones. */
function server(answers: Record<string, string> = {}, pieces = 1000) {
  const seen: string[] = [];
  const state = { closed: false, port: 0 };
  let out = answers.greeting ?? "220 ready\r\n";
  let data = false;
  let input = "";
  const reply = (word: string, usual: string) => {
    out += answers[word] ?? usual;
  };
  const connect: Connect = (_host, port) => {
    state.port = port;
    return Promise.resolve({
      read(p) {
        if (out === "") return Promise.resolve(null);
        const bytes = new TextEncoder().encode(out.slice(0, pieces));
        out = out.slice(pieces);
        p.set(bytes);
        return Promise.resolve(bytes.length);
      },
      write(p) {
        const part = p.subarray(0, pieces);
        input += new TextDecoder().decode(part);
        while (true) {
          const end = data ? input.indexOf("\r\n.\r\n") : input.indexOf("\r\n");
          if (end < 0) break;
          const text = input.slice(0, end);
          input = input.slice(end + (data ? 5 : 2));
          seen.push(text);
          if (data) {
            data = false;
            reply("body", "250 taken\r\n");
          } else {
            const word = text.split(" ")[0];
            if (word === "EHLO") reply(word, "250-hello\r\n250 AUTH PLAIN\r\n");
            else if (word === "AUTH") reply(word, "235 ok\r\n");
            else if (word === "DATA") {
              data = true;
              reply(word, "354 go\r\n");
            } else reply(word, "250 ok\r\n");
          }
        }
        return Promise.resolve(part.length);
      },
      close() {
        state.closed = true;
      },
    });
  };
  return { connect, seen, state };
}

const code = async (work: Promise<void>): Promise<number> => {
  try {
    await work;
  } catch (error) {
    assert(error instanceof MailError, `${error}`);
    assert(error.message === `mail_${error.code}`, error.message);
    return error.code;
  }
  return -1;
};

const decode = (text: string) =>
  new TextDecoder().decode(
    Uint8Array.from(atob(text), (c) => c.charCodeAt(0)),
  );

Deno.test("one mail goes to the one receiver, in small pieces as well", async () => {
  for (const pieces of [1000, 7]) {
    const s = server({}, pieces);
    await sendMail(box, mail, s.connect);
    assert(s.state.port === 465 && s.state.closed);
    assert(
      s.seen.slice(0, 5).join("|") ===
        `EHLO lifeos.invalid|AUTH PLAIN ${
          btoa(`\0${box.user}\0${box.password}`)
        }|MAIL FROM:<${box.from}>|RCPT TO:<${box.to}>|DATA`,
      s.seen.join("|"),
    );
    assert(s.seen[6] === "QUIT");
    const [head, body] = s.seen[5].split("\r\n\r\n");
    assert(decode(body.replaceAll("\r\n", "")) === mail.text);
    const subject = head.match(/Subject: ((?:.|\r\n )*)/)![1];
    assert(
      subject.split("\r\n ").map((p) => decode(p.slice(10, -2))).join("") ===
        mail.subject,
      subject,
    );
    assert(s.seen[5].split("\r\n").every((l) => l.length <= 78));
  }
});

Deno.test("a long text is broken into lines a server takes", () => {
  const raw = rawMail(box, { subject: "x", text: "ş".repeat(3000) });
  assert(raw.split("\r\n").every((l) => l.length <= 78));
  assert(!raw.split("\r\n").some((l) => l.startsWith(".")));
});

Deno.test("each refusal is a number, never the server's words", async () => {
  const said = `${box.to} MARKED-PERSON\r\n`;
  for (
    const [word, number] of [
      ["greeting", 554],
      ["EHLO", 502],
      ["AUTH", 535],
      ["MAIL", 451],
      ["RCPT", 550],
      ["DATA", 452],
      ["body", 552],
    ] as const
  ) {
    const s = server({ [word]: `${number}-${said}${number} ${said}` });
    assert(await code(sendMail(box, mail, s.connect)) === number, word);
    assert(s.state.closed, `${word}: left open`);
  }
});

Deno.test("a receiver whose mail is passed on is a receiver", async () => {
  const s = server({ RCPT: "251 will forward\r\n" });
  await sendMail(box, mail, s.connect);
  // Only there: anywhere else 251 is not the answer that was asked for.
  const other = server({ MAIL: "251 will forward\r\n" });
  assert(await code(sendMail(box, mail, other.connect)) === 251);
});

Deno.test("no connection, no answer, nonsense and silence count as not sent", async () => {
  const none = () => Promise.reject(new Error(`no route to ${box.to}`));
  assert(await code(sendMail(box, mail, none)) === 0);
  assert(
    await code(
      sendMail(box, mail, () => {
        throw new Error("x");
      }),
    ) === 0,
  );
  assert(
    await code(sendMail(box, mail, server({ greeting: "hm\r\n" }).connect)) ===
      0,
  );
  assert(await code(sendMail(box, mail, server({ body: "" }).connect)) === 0);
  assert(
    await code(
      sendMail(
        box,
        mail,
        server({ greeting: "220-" + "x".repeat(99_999) }).connect,
      ),
    ) === 0,
  );
  let closed = false;
  const silent: Connect = () =>
    Promise.resolve({
      read: () => new Promise(() => {}),
      write: (p) => Promise.resolve(p.length),
      close: () => {
        closed = true;
      },
    });
  assert(await code(sendMail(box, mail, silent, 20)) === 0 && closed);
});

Deno.test("a mail that was taken stays taken when the goodbye fails", async () => {
  const s = server();
  const broken: Connect = async (host, port) => {
    const conn = await s.connect(host, port);
    return {
      ...conn,
      write: (p) =>
        new TextDecoder().decode(p).startsWith("QUIT")
          ? Promise.reject(new Error("gone"))
          : conn.write(p),
    };
  };
  await sendMail(box, mail, broken);
});

Deno.test("an address cannot carry a second line, receiver or command", () => {
  assert(isAddress("a.b+c@mail.example.invalid"));
  for (
    const bad of [
      "",
      "a",
      "a@b",
      "a@b.c\r\nRCPT TO:<x@y.z>",
      "a@b.c\n",
      "a@b.c,x@y.z",
      "<a@b.c>",
      "a b@c.d",
      "a@b.c>",
      "ı@b.c",
    ]
  ) assert(!isAddress(bad), JSON.stringify(bad));
  assert(isHost("smtp.example.invalid"));
  for (const bad of ["", "localhost", "a.b:25", "https://a.b", "a.b\n"]) {
    assert(!isHost(bad), JSON.stringify(bad));
  }
});
