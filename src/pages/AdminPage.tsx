import { useState } from "react";
import { Link } from "react-router-dom";
import { LayoutDashboard, Hotel, Users, CalendarCheck, LogOut, Globe } from "lucide-react";
import { useAuth } from "@/contexts/AuthContext";
import { SEOHead } from "@/components/SEOHead";
import { OverviewTab } from "./admin/OverviewTab";
import { ListingsManager } from "./admin/ListingsManager";
import { UsersTab } from "./admin/UsersTab";
import { BookingsTab } from "./admin/BookingsTab";

const TABS = [
  { id: "overview", label: "Pasqyra", icon: LayoutDashboard },
  { id: "listings", label: "Pronat", icon: Hotel },
  { id: "bookings", label: "Rezervimet", icon: CalendarCheck },
  { id: "users", label: "Përdoruesit", icon: Users },
] as const;
type Tab = (typeof TABS)[number]["id"];

// Qasja kontrollohet nga <RequireRole role="admin"> te rruga; edhe të dhënat mbrohen nga RLS dhe funksionet SQL
const AdminPage = () => {
  const { user, signOut } = useAuth();
  const [tab, setTab] = useState<Tab>("overview");
  return (
    <div className="min-h-screen bg-secondary/30 lg:grid lg:grid-cols-[240px_1fr]">
      <SEOHead title="Paneli i administratorit | KosovaBnB" description="Menaxhimi i platformës." canonical="/admin" noindex />
      <aside className="bg-card border-b lg:border-b-0 lg:border-r border-border lg:min-h-screen lg:sticky lg:top-0 lg:h-screen flex lg:flex-col">
        <div className="flex items-center gap-3 px-5 h-16 lg:h-20 shrink-0">
          <span className="flex h-9 w-9 items-center justify-center rounded-xl gradient-brand text-white font-extrabold">K</span>
          <div className="hidden sm:block leading-tight"><p className="font-extrabold">KosovaBnB</p><p className="text-xs text-muted-foreground">Administrim</p></div>
        </div>
        <nav aria-label="Seksionet e adminit" className="flex lg:flex-col gap-1 px-2 lg:px-3 overflow-x-auto flex-1 items-center lg:items-stretch">
          {TABS.map((t) => (
            <button key={t.id} onClick={() => setTab(t.id)} aria-current={tab === t.id ? "page" : undefined}
              className={`flex items-center gap-2.5 rounded-xl px-3.5 py-2.5 text-sm font-semibold whitespace-nowrap transition ${tab === t.id ? "gradient-brand text-white shadow" : "text-muted-foreground hover:bg-secondary hover:text-foreground"}`}>
              <t.icon className="h-4 w-4" aria-hidden="true" />{t.label}
            </button>
          ))}
        </nav>
        <div className="hidden lg:block p-3 border-t border-border space-y-1">
          <p className="px-3 pb-2 text-xs text-muted-foreground truncate">{user?.email}</p>
          <Link to="/" className="flex items-center gap-2.5 rounded-xl px-3.5 py-2.5 text-sm text-muted-foreground hover:bg-secondary"><Globe className="h-4 w-4" />Shiko faqen</Link>
          <button onClick={() => signOut()} className="w-full flex items-center gap-2.5 rounded-xl px-3.5 py-2.5 text-sm text-destructive hover:bg-destructive/10"><LogOut className="h-4 w-4" />Dil</button>
        </div>
      </aside>
      <main className="px-4 sm:px-8 py-6 lg:py-8 max-w-[1200px] w-full">
        {tab === "overview" && (<><h1 className="text-2xl font-extrabold mb-1">Pasqyra</h1><p className="text-muted-foreground mb-6">Gjendja e platformës në një vështrim.</p><OverviewTab /></>)}
        {tab === "listings" && <ListingsManager />}
        {tab === "bookings" && <BookingsTab />}
        {tab === "users" && <UsersTab />}
        <div className="lg:hidden mt-8 flex gap-2"><Link to="/" className="rounded-xl border border-border px-4 py-2 text-sm">Shiko faqen</Link><button onClick={() => signOut()} className="rounded-xl border border-border px-4 py-2 text-sm text-destructive">Dil</button></div>
      </main>
    </div>
  );
};

export default AdminPage;
