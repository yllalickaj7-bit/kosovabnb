import { useRoles } from "@/hooks/useRoles";

/** True nëse përdoruesi i kyçur ka rolin host ose admin (për mjetet vetëm për pronarë). */
export const useIsHost = (): boolean => useRoles().isHost;
