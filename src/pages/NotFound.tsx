import { Link, useLocation } from "react-router-dom";
import { useEffect } from "react";
import { Home, Search } from "lucide-react";
import { SEOHead } from "@/components/SEOHead";

const NotFound = () => {
  const location = useLocation();
  useEffect(() => { console.error("404:", location.pathname); }, [location.pathname]);
  return (
    <div className="flex min-h-screen items-center justify-center bg-background px-4">
      <SEOHead title="404 – Faqja nuk u gjet | KosovaBnB" description="Faqja që po kërkoni nuk ekziston." noindex />
      <main className="text-center max-w-md">
        <p className="text-8xl font-extrabold tracking-tight mb-2" style={{ background: "var(--gradient-brand)", WebkitBackgroundClip: "text", WebkitTextFillColor: "transparent" }}>404</p>
        <h1 className="text-2xl font-extrabold mb-2">Kjo faqe nuk u gjet</h1>
        <p className="text-muted-foreground mb-7">Adresa mund të jetë shkruar gabim ose faqja është zhvendosur.</p>
        <div className="flex justify-center gap-2">
          <Link to="/" className="inline-flex items-center gap-2 rounded-xl gradient-brand text-white px-5 py-2.5 text-sm font-semibold"><Home className="h-4 w-4" />Kryefaqja</Link>
          <Link to="/planner" className="inline-flex items-center gap-2 rounded-xl border border-border px-5 py-2.5 text-sm font-semibold hover:bg-secondary"><Search className="h-4 w-4" />Planifiko udhëtim</Link>
        </div>
      </main>
    </div>
  );
};

export default NotFound;
