import { useQuery } from "@tanstack/react-query";
import { supabase } from "@/integrations/supabase/client";
import { useAuth } from "@/contexts/AuthContext";

/** Rolet e përdoruesit të kyçur, lexuar nga tabela user_roles (RLS: çdokush sheh vetëm të vetat). */
export const useRoles = () => {
  const { user, loading: authLoading } = useAuth();
  const q = useQuery({
    queryKey: ["my-roles-v2", user?.id],
    enabled: !!user,
    staleTime: 2 * 60 * 1000,
    queryFn: async (): Promise<string[]> => {
      const { data, error } = await supabase.from("user_roles").select("role").eq("user_id", user!.id);
      if (error) return [];
      return (data ?? []).map((r) => r.role as string);
    },
  });
  const roles = q.data ?? [];
  return {
    roles,
    isAdmin: roles.includes("admin"),
    isHost: roles.includes("host") || roles.includes("admin"),
    loading: authLoading || (!!user && q.isLoading),
    user,
  };
};
