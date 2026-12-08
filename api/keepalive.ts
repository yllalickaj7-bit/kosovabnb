// Mban projektin Supabase aktiv: Vercel Cron e thërret këtë endpoint çdo ditë (shih vercel.json).
// Plani Free i Supabase pezullon projektet pas 7 ditësh pa aktivitet; një lexim i vogël i bazës e parandalon.
// Kërkesa lexon 1 rresht (disa bajta), pra nuk ndikon në egress.
// Shënim: ky skedar NUK gjenerohet nga scripts/gen-api.mjs, redaktoje lirisht.
declare const process: { env: Record<string, string | undefined> };

const headers = { "content-type": "application/json", "cache-control": "no-store" };

export default {
  async fetch(_req: Request): Promise<Response> {
    const url = process.env.VITE_SUPABASE_URL;
    const key = process.env.VITE_SUPABASE_PUBLISHABLE_KEY;
    if (!url || !key) {
      return new Response(JSON.stringify({ ok: false, error: "Mungojnë VITE_SUPABASE_URL ose VITE_SUPABASE_PUBLISHABLE_KEY" }), { status: 500, headers });
    }
    try {
      const res = await fetch(`${url}/rest/v1/listings?select=id&limit=1`, {
        // Çelësat e rinj sb_publishable_* dërgohen vetëm te apikey (nuk janë JWT, pra jo si Bearer)
        headers: { apikey: key },
      });
      const ok = res.ok;
      return new Response(JSON.stringify({ ok, status: res.status, at: new Date().toISOString() }), { status: ok ? 200 : 502, headers });
    } catch (e) {
      return new Response(JSON.stringify({ ok: false, error: String(e) }), { status: 502, headers });
    }
  },
};
