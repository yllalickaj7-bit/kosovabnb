import { SITE } from "@/lib/site";
import { useState } from "react";
import { useNavigate } from "react-router-dom";
import { useLanguage } from "@/contexts/LanguageContext";
import { useQueryClient } from "@tanstack/react-query";
import { useAuth } from "@/contexts/AuthContext";
import { supabase } from "@/integrations/supabase/client";
import { useToast } from "@/hooks/use-toast";
import { ArrowLeft, Home, Building2, Castle, Tent } from "lucide-react";
import { SEOHead, createBreadcrumbSchema } from "@/components/SEOHead";

const propertyTypes = [
  { value: "Apartamente", icon: Building2, label: "Apartament" },
  { value: "Vila", icon: Castle, label: "Vilë" },
  { value: "Hotele", icon: Home, label: "Hotel" },
  { value: "Kamping", icon: Tent, label: "Kamping" },
];

const BecomeHostPage = () => {
  const { t } = useLanguage();
  const { user } = useAuth();
  const navigate = useNavigate();
  const { toast } = useToast();
  const queryClient = useQueryClient();
  const [name, setName] = useState("");
  const [phone, setPhone] = useState("");
  const [city, setCity] = useState("");
  const [type, setType] = useState("");
  const [desc, setDesc] = useState("");
  const [loading, setLoading] = useState(false);

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!user) {
      navigate("/auth?mode=business&signup=1&redirect=/become-host");
      return;
    }
    setLoading(true);
    const { error } = await supabase.rpc("register_business", {
      _name: name, _phone: phone || null, _city: city || null, _property_type: type || null, _description: desc || null,
    });
    setLoading(false);
    if (error) {
      toast({ title: "Nuk u regjistrua", description: error.message, variant: "destructive" });
      return;
    }
    queryClient.invalidateQueries({ queryKey: ["my-roles-v2"] });
    queryClient.invalidateQueries({ queryKey: ["my-roles"] });
    toast({ title: "Biznesi u regjistrua", description: "Tani ke qasje te paneli i biznesit." });
    navigate("/host");
  };

  const breadcrumbs = [
    { name: "KosovaBnB", url: `${SITE}/` },
    { name: "Bëhu Host", url: `${SITE}/become-host` },
  ];

  return (
    <div className="min-h-screen bg-background">
      <SEOHead
        title="Bëhu Host – Listo Pronën Tënde | KosovaBnB"
        description="Bëhu host në KosovaBnB dhe ndaj hapësirën tënde me udhëtarë nga e gjithë bota. Fito para shtesë duke listuar pronën tënde në Kosovë."
        canonical={`${SITE}/become-host`}
        jsonLd={createBreadcrumbSchema(breadcrumbs)}
      />
      <main className="max-w-2xl mx-auto px-4 py-8">
        <a
          href="/"
          className="flex items-center gap-2 text-muted-foreground hover:text-foreground mb-8 transition-colors"
        >
          <ArrowLeft className="h-4 w-4" aria-hidden="true" />
          KosovaBnB
        </a>

        <div className="text-center mb-8">
          <h1 className="text-3xl font-bold text-foreground mb-2">{t("becomeHostTitle")}</h1>
          <p className="text-muted-foreground">{t("becomeHostDesc")}</p>
        </div>

        <form onSubmit={handleSubmit} className="bg-card border border-border rounded-2xl p-6 sm:p-8 space-y-6 shadow-lg">
          <div>
            <label htmlFor="host-name" className="block text-sm font-medium text-card-foreground mb-2">{t("hostName")}</label>
            <input
              id="host-name"
              required
              value={name}
              onChange={(e) => setName(e.target.value)}
              autoComplete="name"
              className="w-full px-4 py-3 border border-input rounded-xl bg-background text-foreground text-sm outline-none focus:ring-2 focus:ring-primary/30 focus:border-primary transition-all"
            />
          </div>

          <div className="grid grid-cols-1 sm:grid-cols-2 gap-4">
            <div>
              <label htmlFor="host-phone" className="block text-sm font-medium text-card-foreground mb-2">{t("hostPhone")}</label>
              <input
                id="host-phone"
                required
                type="tel"
                value={phone}
                onChange={(e) => setPhone(e.target.value)}
                autoComplete="tel"
                className="w-full px-4 py-3 border border-input rounded-xl bg-background text-foreground text-sm outline-none focus:ring-2 focus:ring-primary/30 focus:border-primary transition-all"
              />
            </div>
            <div>
              <label htmlFor="host-city" className="block text-sm font-medium text-card-foreground mb-2">{t("hostCity")}</label>
              <input
                id="host-city"
                required
                value={city}
                onChange={(e) => setCity(e.target.value)}
                className="w-full px-4 py-3 border border-input rounded-xl bg-background text-foreground text-sm outline-none focus:ring-2 focus:ring-primary/30 focus:border-primary transition-all"
              />
            </div>
          </div>

          <fieldset>
            <legend className="block text-sm font-medium text-card-foreground mb-3">{t("propertyType")}</legend>
            <div className="grid grid-cols-2 sm:grid-cols-4 gap-3">
              {propertyTypes.map((pt) => (
                <button
                  key={pt.value}
                  type="button"
                  onClick={() => setType(pt.value)}
                  className={`flex flex-col items-center gap-2 p-4 rounded-xl border transition-all ${
                    type === pt.value
                      ? "border-primary bg-primary/5 text-primary"
                      : "border-border hover:border-primary/50 text-card-foreground"
                  }`}
                  aria-pressed={type === pt.value}
                >
                  <pt.icon className="h-6 w-6" aria-hidden="true" />
                  <span className="text-xs font-medium">{pt.label}</span>
                </button>
              ))}
            </div>
          </fieldset>

          <div>
            <label htmlFor="host-desc" className="block text-sm font-medium text-card-foreground mb-2">{t("propertyDesc")}</label>
            <textarea
              id="host-desc"
              required
              rows={4}
              value={desc}
              onChange={(e) => setDesc(e.target.value)}
              className="w-full px-4 py-3 border border-input rounded-xl bg-background text-foreground text-sm outline-none focus:ring-2 focus:ring-primary/30 focus:border-primary transition-all resize-none"
            />
          </div>

          <button
            type="submit"
            disabled={loading || !type}
            className="w-full py-3 rounded-xl gradient-brand text-white font-semibold text-sm transition-all hover:opacity-90 disabled:opacity-50"
          >
            {loading ? "..." : t("submit")}
          </button>
        </form>
      </main>
    </div>
  );
};

export default BecomeHostPage;
