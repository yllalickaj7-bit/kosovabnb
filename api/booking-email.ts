// Dërgon emailet e konfirmimit pas rezervimit (mysafir + pronar) përmes Resend.
// Sekretet (Vercel env): RESEND_API_KEY (i detyrueshëm për dërgim), MAIL_FROM (opsional, p.sh. "KosovaBnB <rezervime@domeni.com>").
// Pa RESEND_API_KEY kthen {sent:false} dhe rezervimi mbetet i pandryshuar. Nuk gjenerohet nga gen-api.mjs.
declare const process: { env: Record<string, string | undefined> };

const headers = { "content-type": "application/json", "cache-control": "no-store" };
const UUID_RE = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
const reply = (body: unknown, status = 200) => new Response(JSON.stringify(body), { status, headers });
const esc = (v: unknown) => String(v ?? "").replace(/[&<>"']/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" })[c]!);

// deno-lint-ignore no-explicit-any
type Notice = any;

async function rpc(name: string, token: string, args: Record<string, unknown>) {
  const url = process.env.VITE_SUPABASE_URL;
  const key = process.env.VITE_SUPABASE_PUBLISHABLE_KEY;
  if (!url || !key) throw new Error("Mungon konfigurimi i Supabase");
  const res = await fetch(`${url}/rest/v1/rpc/${name}`, {
    method: "POST",
    headers: { "content-type": "application/json", apikey: key, Authorization: `Bearer ${token}` },
    body: JSON.stringify(args),
  });
  if (!res.ok) throw new Error(`Supabase ${res.status}`);
  const text = await res.text();
  return text ? JSON.parse(text) : null;
}

async function send(apiKey: string, to: string, subject: string, html: string) {
  const res = await fetch("https://api.resend.com/emails", {
    method: "POST",
    headers: { "content-type": "application/json", Authorization: `Bearer ${apiKey}` },
    body: JSON.stringify({ from: process.env.MAIL_FROM ?? "KosovaBnB <onboarding@resend.dev>", to: [to], subject, html }),
  });
  if (!res.ok) throw new Error(`Resend ${res.status}`);
}

function details(n: Notice) {
  return `<table cellpadding="6" style="border-collapse:collapse;font-size:15px">
    <tr><td><b>Prona</b></td><td>${esc(n.listing_title)}, ${esc(n.location)}</td></tr>
    <tr><td><b>Check-in</b></td><td>${esc(n.check_in)}</td></tr>
    <tr><td><b>Check-out</b></td><td>${esc(n.check_out)}</td></tr>
    <tr><td><b>Net / mysafirë</b></td><td>${esc(n.nights)} / ${esc(n.guests)}</td></tr>
    <tr><td><b>Totali</b></td><td>€${Number(n.total).toFixed(2)} (paguhet në mbërritje)</td></tr>
  </table>`;
}

export default {
  async fetch(req: Request): Promise<Response> {
    if (req.method !== "POST") return reply({ error: "Metodë e palejuar" }, 405);
    try {
      const token = (req.headers.get("authorization") ?? "").replace(/^Bearer\s+/i, "");
      const body = await req.json().catch(() => ({}));
      const id = String(body?.booking_id ?? "");
      if (!token || !UUID_RE.test(id)) return reply({ error: "Kërkesë e pavlefshme" }, 400);

      const apiKey = process.env.RESEND_API_KEY;
      if (!apiKey) return reply({ sent: false, reason: "email_not_configured" });

      const n: Notice = await rpc("claim_booking_notice", token, { _booking_id: id });
      if (!n) return reply({ sent: false, reason: "already_sent_or_not_found" });

      try {
        await send(apiKey, n.guest_email, `Rezervimi u konfirmua: ${n.listing_title}`,
          `<p>Përshëndetje ${esc(n.guest_name)},</p><p>Rezervimi juaj u konfirmua.</p>${details(n)}
           <p>Kontakti i pronarit: ${esc(n.host_name)}${n.host_phone ? `, ${esc(n.host_phone)}` : ""}.</p><p>Faleminderit që zgjodhët KosovaBnB.</p>`);
        if (n.host_email) {
          await send(apiKey, n.host_email, `Rezervim i ri: ${n.listing_title}`,
            `<p>Keni një rezervim të ri.</p>${details(n)}<p>Mysafiri: ${esc(n.guest_name)} (${esc(n.guest_email)}).</p>`);
        }
      } catch (e) {
        await rpc("release_booking_notice", token, { _booking_id: id }).catch(() => undefined);
        return reply({ sent: false, reason: "send_failed", detail: String(e) }, 502);
      }
      return reply({ sent: true });
    } catch (e) {
      return reply({ sent: false, error: String(e) }, 500);
    }
  },
};
