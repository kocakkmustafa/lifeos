// The only place that knows how mail leaves. To change the sender, replace this.
// Cloudflare's send_email binding, to an address verified in the account.
export async function sendAlarm(env, { subject, text }) {
  if (!env.EMAIL || !env.ALARM_FROM) throw new Error("sender not configured");
  await env.EMAIL.send({ from: env.ALARM_FROM, to: env.ALARM_TO, subject, text });
}
