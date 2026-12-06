import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { supabase } from "@/integrations/supabase/client";
import { toast } from "@/hooks/use-toast";
import { StatusBadge } from "./OverviewTab";

const STATUSES = ["pending", "confirmed", "cancelled", "completed"] as const;
type Row = { id: string; guest_name: string; guest_email: string; check_in: string; check_out: string; guests: number; total_price: number; status: string; created_at: string; listings: { title: string } | null };

export const BookingsTab = () => {
  const qc = useQueryClient();
  const q = useQuery({
    queryKey: ["admin-bookings"],
    queryFn: async () => {
      const { data, error } = await supabase.from("bookings")
        .select("id,guest_name,guest_email,check_in,check_out,guests,total_price,status,created_at,listings(title)")
        .order("created_at", { ascending: false }).limit(200);
      if (error) throw error;
      return (data ?? []) as unknown as Row[];
    },
  });
  const upd = useMutation({
    mutationFn: async (v: { id: string; status: (typeof STATUSES)[number] }) => {
      const { error } = await supabase.from("bookings").update({ status: v.status }).eq("id", v.id);
      if (error) throw error;
    },
    onSuccess: () => { qc.invalidateQueries({ queryKey: ["admin-bookings"] }); qc.invalidateQueries({ queryKey: ["admin-overview"] }); toast({ title: "Statusi u ndryshua" }); },
    onError: (e: Error) => toast({ title: "Nuk u ndryshua", description: e.message, variant: "destructive" }),
  });
  return (
    <div>
      <div className="mb-4"><h2 className="text-xl font-extrabold">Rezervimet</h2><p className="text-sm text-muted-foreground">{q.data?.length ?? 0} të fundit</p></div>
      {q.error && <p className="text-destructive mb-3">{(q.error as Error).message}</p>}
      <div className="rounded-2xl border border-border bg-card shadow-sm overflow-x-auto">
        <table className="w-full text-sm">
          <thead><tr className="bg-secondary/50 text-left text-muted-foreground"><th className="px-4 py-3 font-medium">Mysafiri</th><th className="px-4 py-3 font-medium">Prona</th><th className="px-4 py-3 font-medium">Datat</th><th className="px-4 py-3 font-medium">Totali</th><th className="px-4 py-3 font-medium">Statusi</th><th className="px-4 py-3 font-medium">Ndrysho</th></tr></thead>
          <tbody>
            {(q.data ?? []).map((b) => (
              <tr key={b.id} className="border-t border-border">
                <td className="px-4 py-3"><p className="font-medium">{b.guest_name}</p><p className="text-xs text-muted-foreground">{b.guest_email} · {b.guests} mysafirë</p></td>
                <td className="px-4 py-3 max-w-[220px] truncate">{b.listings?.title ?? "—"}</td>
                <td className="px-4 py-3 whitespace-nowrap">{b.check_in} → {b.check_out}</td>
                <td className="px-4 py-3 font-semibold">€{Number(b.total_price).toFixed(0)}</td>
                <td className="px-4 py-3"><StatusBadge s={b.status} /></td>
                <td className="px-4 py-3">
                  <select value={b.status} onChange={(e) => upd.mutate({ id: b.id, status: e.target.value as (typeof STATUSES)[number] })} aria-label="Statusi i rezervimit" className="rounded-lg border border-input bg-background px-2 py-1.5 text-xs">
                    {STATUSES.map((s) => <option key={s} value={s}>{s}</option>)}
                  </select>
                </td>
              </tr>
            ))}
            {(q.data ?? []).length === 0 && !q.isLoading && <tr><td colSpan={6} className="px-4 py-10 text-center text-muted-foreground">Ende nuk ka rezervime.</td></tr>}
          </tbody>
        </table>
      </div>
    </div>
  );
};
