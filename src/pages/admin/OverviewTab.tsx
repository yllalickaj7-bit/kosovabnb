import { useQuery } from "@tanstack/react-query";
import { supabase } from "@/integrations/supabase/client";
import { Users, Building2, CalendarCheck, Euro, Hotel, Clock, XCircle, DoorOpen } from "lucide-react";

type Overview = {
  users: number; hosts: number; listings: number; rooms: number; bookings: number; confirmed: number; pending: number; cancelled: number; revenue: number;
  by_type: { type: string; n: number }[]; by_city: { city: string; n: number }[];
  recent: { id: string; guest_name: string; check_in: string; check_out: string; total_price: number; status: string; title: string }[];
};

const STATUS: Record<string, string> = { pending: "Në pritje", confirmed: "Konfirmuar", cancelled: "Anuluar", completed: "Përfunduar" };
const STATUS_CLS: Record<string, string> = {
  pending: "bg-amber-100 text-amber-800", confirmed: "bg-emerald-100 text-emerald-800", cancelled: "bg-red-100 text-red-800", completed: "bg-blue-100 text-blue-800",
};
export const StatusBadge = ({ s }: { s: string }) => <span className={`inline-block rounded-full px-2.5 py-0.5 text-xs font-semibold ${STATUS_CLS[s] ?? "bg-secondary"}`}>{STATUS[s] ?? s}</span>;

const Stat = ({ icon: Icon, label, value, tone }: { icon: typeof Users; label: string; value: string | number; tone: string }) => (
  <div className="rounded-2xl border border-border bg-card p-5 shadow-sm">
    <div className={`mb-3 flex h-10 w-10 items-center justify-center rounded-xl ${tone}`}><Icon className="h-5 w-5" aria-hidden="true" /></div>
    <p className="text-2xl font-extrabold tracking-tight">{value}</p>
    <p className="text-sm text-muted-foreground">{label}</p>
  </div>
);

const Bars = ({ title, rows }: { title: string; rows: { label: string; n: number }[] }) => {
  const max = Math.max(1, ...rows.map((r) => r.n));
  return (
    <div className="rounded-2xl border border-border bg-card p-5 shadow-sm">
      <h3 className="font-bold mb-4">{title}</h3>
      <div className="space-y-3">
        {rows.length === 0 && <p className="text-sm text-muted-foreground">Nuk ka të dhëna.</p>}
        {rows.map((r) => (
          <div key={r.label}>
            <div className="flex justify-between text-sm mb-1"><span>{r.label}</span><span className="font-semibold">{r.n}</span></div>
            <div className="h-2 rounded-full bg-secondary overflow-hidden"><div className="h-full rounded-full gradient-brand" style={{ width: `${(r.n / max) * 100}%` }} /></div>
          </div>
        ))}
      </div>
    </div>
  );
};

export const OverviewTab = () => {
  const q = useQuery({
    queryKey: ["admin-overview"],
    queryFn: async () => {
      const { data, error } = await supabase.rpc("admin_overview");
      if (error) throw error;
      return data as unknown as Overview;
    },
  });
  if (q.isLoading) return <p className="text-muted-foreground">Duke ngarkuar statistikat…</p>;
  if (q.error || !q.data) return <p className="text-destructive">Statistikat nuk u ngarkuan: {(q.error as Error)?.message}. Sigurohu që migrimi i fundit SQL është ekzekutuar në Supabase.</p>;
  const o = q.data;
  return (
    <div className="space-y-6">
      <div className="grid grid-cols-2 lg:grid-cols-4 gap-4">
        <Stat icon={Users} label="Përdorues" value={o.users} tone="bg-blue-100 text-blue-700" />
        <Stat icon={Building2} label="Biznese (host)" value={o.hosts} tone="bg-violet-100 text-violet-700" />
        <Stat icon={Hotel} label="Pronat" value={o.listings} tone="bg-sky-100 text-sky-700" />
        <Stat icon={DoorOpen} label="Dhoma" value={o.rooms} tone="bg-teal-100 text-teal-700" />
        <Stat icon={CalendarCheck} label="Rezervime gjithsej" value={o.bookings} tone="bg-indigo-100 text-indigo-700" />
        <Stat icon={Clock} label="Në pritje" value={o.pending} tone="bg-amber-100 text-amber-700" />
        <Stat icon={XCircle} label="Të anuluara" value={o.cancelled} tone="bg-red-100 text-red-700" />
        <Stat icon={Euro} label="Të ardhura (simulim)" value={`€${Number(o.revenue).toLocaleString("sq-AL", { maximumFractionDigits: 0 })}`} tone="bg-emerald-100 text-emerald-700" />
      </div>
      <div className="grid lg:grid-cols-2 gap-4">
        <Bars title="Pronat sipas llojit" rows={o.by_type.map((r) => ({ label: r.type, n: r.n }))} />
        <Bars title="Pronat sipas qytetit" rows={o.by_city.map((r) => ({ label: r.city, n: r.n }))} />
      </div>
      <div className="rounded-2xl border border-border bg-card shadow-sm overflow-hidden">
        <h3 className="font-bold px-5 py-4 border-b border-border">Rezervimet e fundit</h3>
        <div className="overflow-x-auto">
          <table className="w-full text-sm">
            <thead><tr className="bg-secondary/50 text-left text-muted-foreground"><th className="px-5 py-3 font-medium">Mysafiri</th><th className="px-5 py-3 font-medium">Prona</th><th className="px-5 py-3 font-medium">Datat</th><th className="px-5 py-3 font-medium">Totali</th><th className="px-5 py-3 font-medium">Statusi</th></tr></thead>
            <tbody>
              {o.recent.map((b) => (
                <tr key={b.id} className="border-t border-border"><td className="px-5 py-3">{b.guest_name}</td><td className="px-5 py-3 max-w-[220px] truncate">{b.title}</td><td className="px-5 py-3 whitespace-nowrap">{b.check_in} → {b.check_out}</td><td className="px-5 py-3 font-semibold">€{Number(b.total_price).toFixed(0)}</td><td className="px-5 py-3"><StatusBadge s={b.status} /></td></tr>
              ))}
              {o.recent.length === 0 && <tr><td colSpan={5} className="px-5 py-8 text-center text-muted-foreground">Ende nuk ka rezervime.</td></tr>}
            </tbody>
          </table>
        </div>
      </div>
    </div>
  );
};
