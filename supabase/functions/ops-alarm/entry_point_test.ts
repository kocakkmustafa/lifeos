// L2-148: the entry point started the way the platform starts it: closed, and
// said so by name, while a value is missing or cannot be used.
import { completeEnv, expectAnswers } from "../_shared/entry_point_check.ts";

const usable = {
  ...completeEnv("ops-alarm"),
  OPS_CALL_KEY: "synthetic-".repeat(4),
  OPS_MAIL_HOST: "mail.synthetic.invalid",
  OPS_MAIL_FROM: "from@synthetic.invalid",
  OPS_MAIL_TO: "to@synthetic.invalid",
};
const answers = (status: number) => ({ main: { path: "/ops-alarm", status } });

Deno.test("ops-alarm: closed without its environment", () =>
  expectAnswers({}, () => import("./index.ts?empty"), answers(503)));

Deno.test("ops-alarm: a complete environment opens it to its own check of the key", () =>
  expectAnswers(usable, () => import("./index.ts?complete"), answers(401)));

Deno.test("ops-alarm: values that cannot be used keep it closed, and are not logged", async () => {
  await expectAnswers(
    { ...usable, OPS_CALL_KEY: "synthetic" },
    () => import("./index.ts?key"),
    answers(503),
  );
  await expectAnswers(
    { ...usable, OPS_MAIL_TO: "a@synthetic.invalid, b@synthetic.invalid" },
    () => import("./index.ts?to"),
    answers(503),
  );
  await expectAnswers(
    { ...usable, OPS_MAIL_HOST: "synthetic" },
    () => import("./index.ts?host"),
    answers(503),
  );
  await expectAnswers(
    { ...usable, SUPABASE_URL: "http://synthetic.invalid" },
    () => import("./index.ts?url"),
    answers(503),
  );
});
