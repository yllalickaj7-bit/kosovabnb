import { ReactNode } from "react";
import { Link, Navigate, useLocation } from "react-router-dom";
import { ShieldAlert } from "lucide-react";
import { useRoles } from "@/hooks/useRoles";

/** Mbron një faqe: kërkon kyçje dhe, opsionalisht, rolin host ose admin. */
export const RequireRole = ({ role, children }: { role: "host" | "admin"; children: ReactNode }) => {
  const { user, isHost, isAdmin, loading } = useRoles();
  const location = useLocation();
  if (loading) return <div className="min-h-screen flex items-center justify-center text-muted-foreground">Duke ngarkuar…</div>;
  if (!user) return <Navigate to={`/auth?mode=${role === "admin" ? "admin" : "business"}&redirect=${encodeURIComponent(location.pathname)}`} replace />;
  const ok = role === "admin" ? isAdmin : isHost;
  if (ok) return <>{children}</>;
  return (
    <div className="min-h-screen flex items-center justify-center px-4">
      <div className="max-w-md text-center">
        <div className="mx-auto mb-4 flex h-14 w-14 items-center justify-center rounded-2xl bg-destructive/10 text-destructive"><ShieldAlert className="h-7 w-7" /></div>
        <h1 className="text-2xl font-extrabold mb-2">Qasje e kufizuar</h1>
        <p className="text-muted-foreground mb-6">
          {role === "admin" ? "Kjo faqe është vetëm për administratorët." : "Kjo faqe është për llogaritë e biznesit. Regjistro biznesin tënd për ta hapur."}
        </p>
        <div className="flex justify-center gap-2">
          <Link to="/" className="rounded-xl border border-border px-5 py-2.5 text-sm font-semibold hover:bg-secondary">Kryefaqja</Link>
          {role === "host" && <Link to="/become-host" className="rounded-xl gradient-brand text-white px-5 py-2.5 text-sm font-semibold">Regjistro biznesin</Link>}
        </div>
      </div>
    </div>
  );
};
