import { useState } from "react";
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { supabase } from "@/integrations/supabase/client";
import { useAuth } from "@/contexts/AuthContext";
import { toast } from "@/hooks/use-toast";
import { Search } from "lucide-react";

const ROLE_CLS: Record<string, string> = { admin: "bg-red-100 text-red-800", host: "bg-violet-100 text-violet-800", guest: "bg-secondary text-muted-foreground" };

export const UsersTab = () => {
  const { user: me } = useAuth();
  const qc = useQueryClient();
  const [filter, setFilter] = useState("");
  const q = useQuery({
    queryKey: ["admin-users"],
    queryFn: async () => {
      const { data, error } = await supabase.rpc("admin_list_users");
      if (error) throw error;
      return data ?? [];
    },
  });
  const setRole = useMutation({
    mutationFn: async (v: { user: string; role: "host" | "admin"; grant: boolean }) => {
      const { error } = await supabase.rpc("admin_set_role", { _user: v.user, _role: v.role, _grant: v.grant });
      if (error) throw error;
    },
    onSuccess: () => { qc.invalidateQueries({ queryKey: ["admin-users"] }); toast({ title: "Roli u përditësua" }); },
    onError: (e: Error) => toast({ title: "Nuk u ndryshua", description: e.message, variant: "destructive" }),
  });
  const rows = (q.data ?? []).filter((u) => `${u.email} ${u.full_name ?? ""} ${u.business_name ?? ""}`.toLowerCase().includes(filter.toLowerCase()));
  return (
    <div>
      <div className="flex items-center justify-between gap-3 mb-4">
        <div><h2 className="text-xl font-extrabold">Përdoruesit</h2><p className="text-sm text-muted-foreground">{q.data?.length ?? 0} llogari</p></div>
        <div className="relative w-full max-w-xs"><Search className="absolute left-3 top-1/2 -translate-y-1/2 h-4 w-4 text-muted-foreground" aria-hidden="true" />
          <input value={filter} onChange={(e) => setFilter(e.target.value)} placeholder="Kërko email ose emër" className="w-full pl-9 pr-3 py-2 border border-input rounded-xl text-sm bg-background outline-none focus:ring-2 focus:ring-primary/30" /></div>
      </div>
      {q.error && <p className="text-destructive mb-3">{(q.error as Error).message}</p>}
      <div className="rounded-2xl border border-border bg-card shadow-sm overflow-x-auto">
        <table className="w-full text-sm">
          <thead><tr className="bg-secondary/50 text-left text-muted-foreground"><th className="px-4 py-3 font-medium">Përdoruesi</th><th className="px-4 py-3 font-medium">Biznesi</th><th className="px-4 py-3 font-medium">Rolet</th><th className="px-4 py-3 font-medium">Krijuar</th><th className="px-4 py-3 font-medium text-right">Veprime</th></tr></thead>
          <tbody>
            {rows.map((u) => {
              const isHost = u.roles.includes("host"), isAdm = u.roles.includes("admin"), self = u.id === me?.id;
              return (
                <tr key={u.id} className="border-t border-border align-middle">
                  <td className="px-4 py-3"><p className="font-medium">{u.full_name || "—"}</p><p className="text-xs text-muted-foreground">{u.email}</p></td>
                  <td className="px-4 py-3">{u.business_name || "—"}</td>
                  <td className="px-4 py-3"><div className="flex gap-1.5 flex-wrap">{u.roles.map((r) => <span key={r} className={`rounded-full px-2.5 py-0.5 text-xs font-semibold ${ROLE_CLS[r] ?? "bg-secondary"}`}>{r}</span>)}</div></td>
                  <td className="px-4 py-3 whitespace-nowrap text-muted-foreground">{new Date(u.created_at).toLocaleDateString("sq-AL")}</td>
                  <td className="px-4 py-3">
                    <div className="flex justify-end gap-2">
                      <button disabled={setRole.isPending} onClick={() => setRole.mutate({ user: u.id, role: "host", grant: !isHost })} className="rounded-lg border border-border px-3 py-1.5 text-xs font-semibold hover:bg-secondary disabled:opacity-50">{isHost ? "Hiq host" : "Bëj host"}</button>
                      <button disabled={setRole.isPending || (self && isAdm)} onClick={() => { if (confirm(isAdm ? "Të hiqet roli admin?" : "Ky përdorues do të marrë qasje të plotë admin. Vazhdon?")) setRole.mutate({ user: u.id, role: "admin", grant: !isAdm }); }} className="rounded-lg border border-border px-3 py-1.5 text-xs font-semibold hover:bg-secondary disabled:opacity-40">{isAdm ? "Hiq admin" : "Bëj admin"}</button>
                    </div>
                  </td>
                </tr>
              );
            })}
            {rows.length === 0 && !q.isLoading && <tr><td colSpan={5} className="px-4 py-10 text-center text-muted-foreground">Asnjë përdorues.</td></tr>}
          </tbody>
        </table>
      </div>
    </div>
  );
};
