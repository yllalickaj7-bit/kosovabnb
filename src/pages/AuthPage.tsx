import { SITE } from "@/lib/site";
import { useState } from "react";
import { Link, useNavigate, useSearchParams } from "react-router-dom";
import { useAuth } from "@/contexts/AuthContext";
import { useToast } from "@/hooks/use-toast";
import { supabase } from "@/integrations/supabase/client";
import { Mail, Lock, User, Building2, Phone, MapPin, ShieldCheck, Plane, ArrowLeft, Sparkles, Eye, EyeOff } from "lucide-react";
import { SEOHead } from "@/components/SEOHead";

type Mode = "guest" | "business" | "admin";

const MODES: { id: Mode; label: string; icon: typeof User; hint: string }[] = [
  { id: "guest", label: "Udhëtar", icon: Plane, hint: "Kërko, rezervo dhe paguaj vendbanime në Kosovë." },
  { id: "business", label: "Biznes", icon: Building2, hint: "Listo hotelin, vilën ose apartamentin dhe menaxho rezervimet dhe çmimet." },
  { id: "admin", label: "Admin", icon: ShieldCheck, hint: "Qasje vetëm për administratorët e platformës." },
];
const TYPES = ["Apartamente", "Vila", "Hotele", "Motele", "Kamping", "Dizajn"];

const input = "w-full pl-11 pr-4 py-3 border border-input rounded-xl bg-background text-foreground text-sm outline-none focus:ring-2 focus:ring-primary/30 focus:border-primary transition-all";

const Field = ({ icon: Icon, children }: { icon: typeof Mail; children: React.ReactNode }) => (
  <div className="relative"><Icon className="absolute left-3.5 top-1/2 -translate-y-1/2 h-[18px] w-[18px] text-muted-foreground" aria-hidden="true" />{children}</div>
);

const AuthPage = () => {
  const [searchParams] = useSearchParams();
  const initial = (["guest", "business", "admin"].includes(searchParams.get("mode") ?? "") ? searchParams.get("mode") : "guest") as Mode;
  const [mode, setMode] = useState<Mode>(initial);
  const [isLogin, setIsLogin] = useState(searchParams.get("signup") !== "1");
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [showPw, setShowPw] = useState(false);
  const [fullName, setFullName] = useState("");
  const [bizName, setBizName] = useState("");
  const [bizPhone, setBizPhone] = useState("");
  const [bizCity, setBizCity] = useState("");
  const [bizType, setBizType] = useState("Apartamente");
  const [loading, setLoading] = useState(false);
  const { signIn, signUp, signOut } = useAuth();
  const navigate = useNavigate();
  const { toast } = useToast();

  const canSignUp = mode !== "admin";
  const signingUp = canSignUp && !isLogin;
  const safeRedirect = () => {
    const r = searchParams.get("redirect");
    return r && r.startsWith("/") && !r.startsWith("//") ? r : null;
  };

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setLoading(true);
    try {
      if (signingUp) {
        const meta: Record<string, string> = { full_name: fullName.trim() };
        if (mode === "business") Object.assign(meta, { account_type: "business", business_name: bizName.trim(), business_phone: bizPhone.trim(), business_city: bizCity.trim(), business_type: bizType });
        const { error } = await signUp(email, password, meta);
        if (error) throw error;
        toast({ title: "Llogaria u krijua", description: "Kontrollo email-in për ta konfirmuar. Pas konfirmimit, hyr këtu." });
        setIsLogin(true);
        return;
      }
      const { error } = await signIn(email, password);
      if (error) throw error;
      // Hyrja e adminit: verifikohet roli në bazë; pa rol admin dilet menjëherë
      const { data: sess } = await supabase.auth.getSession();
      const uid = sess.session?.user.id;
      const { data: roles } = uid ? await supabase.from("user_roles").select("role").eq("user_id", uid) : { data: [] };
      const names = (roles ?? []).map((r) => r.role as string);
      if (mode === "admin" && !names.includes("admin")) {
        await signOut();
        throw new Error("Kjo llogari nuk ka të drejta administratori.");
      }
      const to = safeRedirect() ?? (mode === "admin" ? "/admin" : mode === "business" ? (names.includes("host") || names.includes("admin") ? "/host" : "/become-host") : "/");
      navigate(to);
    } catch (err) {
      const m = (err as Error).message;
      toast({ title: "Nuk u krye", description: /Invalid login/i.test(m) ? "Email ose fjalëkalim i gabuar." : m, variant: "destructive" });
    } finally {
      setLoading(false);
    }
  };

  const active = MODES.find((m) => m.id === mode)!;

  return (
    <div className="min-h-screen bg-background grid lg:grid-cols-[1.05fr_1fr]">
      <SEOHead title="Hyr ose krijo llogari | KosovaBnB" description="Hyr në KosovaBnB si udhëtar, biznes ose administrator." canonical={`${SITE}/auth`} noindex />

      {/* Paneli i markës */}
      <aside className="relative hidden lg:flex flex-col justify-between overflow-hidden text-white p-12"
        style={{ background: "radial-gradient(900px 500px at 90% -10%, rgba(232,167,0,.35), transparent 60%), radial-gradient(800px 500px at 0% 110%, rgba(45,91,227,.6), transparent 60%), linear-gradient(140deg,#0F1F5C,#12297A 55%,#1B3FB5)" }}>
        <Link to="/" className="inline-flex items-center gap-2 text-lg font-extrabold"><span className="flex h-9 w-9 items-center justify-center rounded-xl bg-white/15 backdrop-blur">K</span> KosovaBnB</Link>
        <div>
          <span className="inline-flex items-center gap-2 rounded-full bg-white/15 backdrop-blur px-3 py-1 text-xs font-semibold mb-4"><Sparkles className="h-3.5 w-3.5" /> Me asistent AI</span>
          <h2 className="text-5xl font-extrabold tracking-tight leading-[1.05] mb-4">Akomodohu <span className="text-accent">në pak sekonda!</span></h2>
          <p className="text-white/80 text-lg max-w-md">{active.hint}</p>
          <ul className="mt-8 space-y-3 text-white/85">
            {["Disponueshmëri dhe çmim real, jo hamendje", "Rezervim pa mbivendosje, i garantuar nga baza e të dhënave", "Pagesë provë, pa rrezik"].map((x) => (
              <li key={x} className="flex items-center gap-3"><span className="h-6 w-6 rounded-full bg-white/15 flex items-center justify-center text-xs">✓</span>{x}</li>
            ))}
          </ul>
        </div>
        <p className="text-xs text-white/60">© {new Date().getFullYear()} KosovaBnB · Pagesat janë simulim</p>
      </aside>

      {/* Forma */}
      <main className="flex items-center justify-center px-4 py-10">
        <div className="w-full max-w-md">
          <Link to="/" className="flex items-center gap-2 text-muted-foreground hover:text-foreground mb-6 transition-colors text-sm"><ArrowLeft className="h-4 w-4" aria-hidden="true" />Kthehu te kryefaqja</Link>

          <div role="tablist" aria-label="Lloji i llogarisë" className="grid grid-cols-3 gap-1 rounded-2xl bg-secondary p-1 mb-6">
            {MODES.map((m) => (
              <button key={m.id} role="tab" aria-selected={mode === m.id} onClick={() => { setMode(m.id); if (m.id === "admin") setIsLogin(true); }}
                className={`flex items-center justify-center gap-1.5 rounded-xl py-2.5 text-sm font-semibold transition ${mode === m.id ? "bg-card text-foreground shadow" : "text-muted-foreground hover:text-foreground"}`}>
                <m.icon className="h-4 w-4" aria-hidden="true" />{m.label}
              </button>
            ))}
          </div>

          <div className="bg-card border border-border rounded-3xl p-7 shadow-xl">
            <h1 className="text-2xl font-extrabold mb-1">
              {mode === "admin" ? "Hyrje administratori" : signingUp ? (mode === "business" ? "Regjistro biznesin" : "Krijo llogari") : "Mirë se u ktheve"}
            </h1>
            <p className="text-muted-foreground text-sm mb-5">
              {canSignUp ? (<>{isLogin ? "Nuk ke llogari?" : "Ke tashmë llogari?"}{" "}
                <button type="button" onClick={() => setIsLogin(!isLogin)} className="text-primary font-semibold hover:underline">{isLogin ? "Regjistrohu" : "Hyr"}</button></>) : "Llogaritë e administratorëve krijohen vetëm nga platforma."}
            </p>

            <form onSubmit={handleSubmit} className="space-y-3.5">
              {signingUp && <Field icon={User}><input className={input} required value={fullName} onChange={(e) => setFullName(e.target.value)} placeholder={mode === "business" ? "Emri i përgjegjësit" : "Emri dhe mbiemri"} autoComplete="name" maxLength={80} /></Field>}
              {signingUp && mode === "business" && (<>
                <Field icon={Building2}><input className={input} required minLength={2} value={bizName} onChange={(e) => setBizName(e.target.value)} placeholder="Emri i biznesit (p.sh. Hotel Dukagjini)" maxLength={120} /></Field>
                <div className="grid grid-cols-2 gap-3">
                  <Field icon={MapPin}><input className={input} value={bizCity} onChange={(e) => setBizCity(e.target.value)} placeholder="Qyteti" maxLength={80} /></Field>
                  <Field icon={Phone}><input className={input} value={bizPhone} onChange={(e) => setBizPhone(e.target.value)} placeholder="Telefoni" inputMode="tel" maxLength={40} /></Field>
                </div>
                <select value={bizType} onChange={(e) => setBizType(e.target.value)} aria-label="Lloji i pronës" className="w-full px-4 py-3 border border-input rounded-xl bg-background text-sm">
                  {TYPES.map((t) => <option key={t}>{t}</option>)}
                </select>
              </>)}
              <Field icon={Mail}><input className={input} type="email" required value={email} onChange={(e) => setEmail(e.target.value)} placeholder="Email" autoComplete="email" /></Field>
              <div className="relative">
                <Lock className="absolute left-3.5 top-1/2 -translate-y-1/2 h-[18px] w-[18px] text-muted-foreground" aria-hidden="true" />
                <input className={`${input} pr-11`} type={showPw ? "text" : "password"} required minLength={6} value={password} onChange={(e) => setPassword(e.target.value)} placeholder="Fjalëkalimi (min. 6 shkronja)" autoComplete={signingUp ? "new-password" : "current-password"} />
                <button type="button" onClick={() => setShowPw(!showPw)} aria-label={showPw ? "Fshih fjalëkalimin" : "Shfaq fjalëkalimin"} className="absolute right-3 top-1/2 -translate-y-1/2 text-muted-foreground hover:text-foreground">
                  {showPw ? <EyeOff className="h-[18px] w-[18px]" /> : <Eye className="h-[18px] w-[18px]" />}
                </button>
              </div>
              <button type="submit" disabled={loading} className="w-full py-3 rounded-xl gradient-brand text-white font-bold text-sm transition hover:opacity-90 disabled:opacity-50">
                {loading ? "Një moment…" : mode === "admin" ? "Hyr si administrator" : signingUp ? (mode === "business" ? "Krijo llogarinë e biznesit" : "Krijo llogarinë") : "Hyr"}
              </button>
            </form>
            {mode === "business" && signingUp && <p className="text-xs text-muted-foreground mt-4">Pas konfirmimit të email-it dhe hyrjes së parë, llogaria jote merr automatikisht qasje te paneli i biznesit.</p>}
          </div>
        </div>
      </main>
    </div>
  );
};

export default AuthPage;
