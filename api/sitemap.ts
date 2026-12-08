// Sitemap dinamik: faqet statike + qytetet + vetëm listimet reale (jo demo, të miratuara).
declare const process: { env: Record<string, string | undefined> };

const SITE = "https://kosovabnb.vercel.app";
const CITIES = "prishtine prizren peje gjakove mitrovice ferizaj gjilan vushtrri rugove brezovice shterpce podujeve malisheve lipjan kacanik istog drenas decan".split(" ");
const STATIC: [string, string, string][] = [
  ["/", "daily", "1.0"], ["/experiences", "weekly", "0.8"], ["/services", "weekly", "0.8"],
  ["/become-host", "monthly", "0.7"], ["/planner", "monthly", "0.6"],
  ["/terms", "yearly", "0.3"], ["/privacy", "yearly", "0.3"], ["/cancellation", "yearly", "0.3"],
];

export default {
  async fetch(_req: Request): Promise<Response> {
    const urls: [string, string, string, string?][] = [...STATIC];
    for (const c of CITIES) urls.push([`/qyteti/${c}`, "weekly", "0.8"]);
    const base = process.env.VITE_SUPABASE_URL;
    const key = process.env.VITE_SUPABASE_PUBLISHABLE_KEY;
    if (base && key) {
      try {
        const r = await fetch(`${base}/rest/v1/listings?select=id,updated_at&is_demo=eq.false&status=eq.approved&limit=1000`, { headers: { apikey: key } });
        if (r.ok) for (const l of (await r.json()) as { id: string; updated_at?: string }[]) urls.push([`/listing/${l.id}`, "weekly", "0.7", l.updated_at]);
      } catch { /* sitemap-i statik mjafton nëse baza nuk përgjigjet */ }
    }
    const body = `<?xml version="1.0" encoding="UTF-8"?>\n<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">\n` +
      urls.map(([p, f, pr, m]) => `  <url><loc>${SITE}${p}</loc>${m ? `<lastmod>${m.slice(0, 10)}</lastmod>` : ""}<changefreq>${f}</changefreq><priority>${pr}</priority></url>`).join("\n") + "\n</urlset>\n";
    return new Response(body, { headers: { "content-type": "application/xml; charset=utf-8", "cache-control": "public, s-maxage=3600, stale-while-revalidate=86400" } });
  },
};
