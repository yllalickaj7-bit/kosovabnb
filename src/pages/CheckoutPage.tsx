import { SITE } from "@/lib/site";
import { useState } from "react";
import { Link, Navigate, useParams } from "react-router-dom";
import { useQuery, useQueryClient } from "@tanstack/react-query";
import { format, parseISO } from "date-fns";
import { Banknote, CheckCircle2, Loader2, XCircle } from "lucide-react";
import { Header } from "@/components/Header";
import { MobileNav } from "@/components/MobileNav";
import { SEOHead } from "@/components/SEOHead";
import { useAuth } from "@/contexts/AuthContext";
import { supabase } from "@/integrations/supabase/client";

const CheckoutPage = () => {
  const { id } = useParams<{ id: string }>();
  const queryClient = useQueryClient();
  const { user, loading: authLoading } = useAuth();
  const [paying, setPaying] = useState(false);
  const [result, setResult] = useState<{ ok: boolean; message: string } | null>(null);

  const { data: booking, isLoading } = useQuery({
    queryKey: ["booking", id],
    enabled: !!id && !!user,
    queryFn: async () => {
      const { data, error } = await supabase
        .from("bookings")
        .select("*, listings(title, location, images_url)")
        .eq("id", id!)
        .single();
      if (error) throw error;
      return data;
    },
  });

  const handleConfirm = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!id) return;
    setPaying(true);
    setResult(null);
    const { error } = await supabase.rpc("confirm_pay_on_arrival", { _booking_id: id });
    setPaying(false);
    if (error) {
      setResult({ ok: false, message: error.message });
      return;
    }
    setResult({ ok: true, message: "Rezervimi u konfirmua. Pagesa bëhet në mbërritje." });
    queryClient.invalidateQueries({ queryKey: ["booking", id] });
    queryClient.invalidateQueries({ queryKey: ["my-bookings"] });
    // Email konfirmimi (dështimi i tij nuk e prish rezervimin)
    const { data: sess } = await supabase.auth.getSession();
    if (sess.session?.access_token) {
      fetch("/api/booking-email", {
        method: "POST",
        headers: { "content-type": "application/json", Authorization: `Bearer ${sess.session.access_token}` },
        body: JSON.stringify({ booking_id: id }),
      }).catch(() => undefined);
    }
  };

  if (!authLoading && !user) {
    return <Navigate to={`/auth?redirect=${encodeURIComponent(`/checkout/${id}`)}`} replace />;
  }

  const listing = booking?.listings as { title: string; location: string; images_url: string[] } | null | undefined;
  const confirmed = booking?.status === "confirmed" || result?.ok;

  return (
    <div className="min-h-screen bg-background">
      <SEOHead title="Pagesa | KosovaBnB" description="Përfundoni rezervimin tuaj." canonical={`${SITE}/checkout`} noindex />
      <Header />
      <main className="max-w-4xl mx-auto px-6 pt-28 pb-28">
        <h1 className="text-2xl md:text-3xl font-bold mb-6">{confirmed ? "Rezervimi u konfirmua" : "Konfirmo rezervimin"}</h1>

        {isLoading && <Loader2 className="h-6 w-6 animate-spin text-muted-foreground" />}

        {booking && (
          <div className="grid md:grid-cols-[1fr_340px] gap-8">
            <section>
              {confirmed ? (
                <div className="border border-border rounded-2xl p-6 space-y-3">
                  <CheckCircle2 className="h-10 w-10 text-green-600" aria-hidden="true" />
                  <p className="font-semibold">Rezervimi u konfirmua. Pagesa bëhet në mbërritje.</p>
                  <p className="text-sm text-muted-foreground">
                    Rezervimi juaj te <strong>{listing?.title}</strong> është konfirmuar.
                  </p>
                  <Link to="/bookings" className="inline-block mt-2 gradient-brand text-white font-semibold px-6 py-3 rounded-xl text-sm">
                    Shiko rezervimet e mia
                  </Link>
                </div>
              ) : booking.status !== "pending" ? (
                <div className="border border-border rounded-2xl p-6">
                  <p className="text-sm">Ky rezervim është <strong>{booking.status}</strong> dhe nuk pranon pagesë.</p>
                  <Link to="/bookings" className="underline text-sm">Rezervimet e mia</Link>
                </div>
              ) : (
                <form onSubmit={handleConfirm} className="border border-border rounded-2xl p-6 space-y-4">
                  <div className="flex items-start gap-3 rounded-xl bg-secondary p-4 text-sm">
                    <Banknote className="h-5 w-5 mt-0.5 flex-shrink-0" aria-hidden="true" />
                    <span>
                      <strong>Paguaj në mbërritje.</strong> Nuk paguani asgjë tani. Totali prej{" "}
                      <strong>€{Number(booking.total_price).toFixed(2)}</strong> i paguhet pronarit kur mbërrini. Mund ta anuloni rezervimin te "Rezervimet e mia".
                    </span>
                  </div>

                  {result && !result.ok && (
                    <p className="flex items-center gap-2 text-sm text-destructive" role="alert">
                      <XCircle className="h-4 w-4" aria-hidden="true" /> {result.message}
                    </p>
                  )}

                  <button
                    type="submit"
                    disabled={paying}
                    className="w-full py-4 rounded-xl gradient-brand text-white font-semibold flex items-center justify-center gap-2 disabled:opacity-50"
                  >
                    {paying && <Loader2 className="h-4 w-4 animate-spin" />}
                    Konfirmo rezervimin
                  </button>
                  <p className="text-xs text-muted-foreground text-center">
                    Rezervimi mbahet 30 minuta. Pas kësaj dhoma lirohet automatikisht.
                  </p>
                </form>
              )}
            </section>

            <aside className="border border-border rounded-2xl p-5 h-fit space-y-3">
              {listing?.images_url?.[0] && (
                <img src={listing.images_url[0]} alt={listing.title} className="w-full h-32 object-cover rounded-xl" />
              )}
              <div>
                <h2 className="font-semibold">{listing?.title}</h2>
                <p className="text-sm text-muted-foreground">{listing?.location}</p>
              </div>
              <div className="text-sm space-y-1 border-t border-border pt-3">
                <div className="flex justify-between"><span>Check-in</span><span>{format(parseISO(booking.check_in), "dd/MM/yyyy")}</span></div>
                <div className="flex justify-between"><span>Check-out</span><span>{format(parseISO(booking.check_out), "dd/MM/yyyy")}</span></div>
                <div className="flex justify-between"><span>Mysafirë</span><span>{booking.guests}</span></div>
              </div>
              <div className="text-sm space-y-1 border-t border-border pt-3">
                <div className="flex justify-between"><span>€{Number(booking.price_per_night).toFixed(0)} × {booking.nights} net</span><span>€{Number(booking.subtotal).toFixed(2)}</span></div>
                <div className="flex justify-between"><span>Tarifa e shërbimit</span><span>€{Number(booking.service_fee).toFixed(2)}</span></div>
                <div className="flex justify-between font-semibold pt-2 border-t border-border"><span>Totali</span><span>€{Number(booking.total_price).toFixed(2)}</span></div>
              </div>
            </aside>
          </div>
        )}
      </main>
      <MobileNav />
    </div>
  );
};

export default CheckoutPage;
