import { Link, useParams } from "react-router-dom";
import { useQuery } from "@tanstack/react-query";
import { Header } from "@/components/Header";
import { MobileNav } from "@/components/MobileNav";
import { SiteFooter } from "@/components/SiteFooter";
import { SEOHead } from "@/components/SEOHead";
import { ListingCard } from "@/components/ListingCard";
import { supabase } from "@/integrations/supabase/client";
import { CITIES } from "@/lib/cities";
import { SITE } from "@/lib/site";
import NotFound from "./NotFound";

const CityPage = () => {
  const { slug } = useParams<{ slug: string }>();
  const city = CITIES.find((c) => c.slug === slug);

  const { data: listings = [], isLoading } = useQuery({
    queryKey: ["city-listings", slug],
    enabled: !!city,
    queryFn: async () => {
      const { data, error } = await supabase
        .from("listings")
        .select("id,title,location,distance,dates,price,rating,images_url,is_demo")
        .ilike("location", `${city!.name}%`)
        .order("rating", { ascending: false })
        .limit(60);
      if (error) throw error;
      return data ?? [];
    },
  });

  if (!city) return <NotFound />;

  return (
    <div className="min-h-screen bg-background">
      <SEOHead
        title={`Akomodim në ${city.name} | KosovaBnB`}
        description={`Gjeni apartamente, vila, hotele dhe qëndrime në ${city.name}, Kosovë. ${city.blurb}`}
        canonical={`${SITE}/qyteti/${city.slug}`}
      />
      <Header />
      <main className="max-w-7xl mx-auto px-6 pt-28 pb-28">
        <h1 className="text-3xl font-bold mb-2">Akomodim në {city.name}</h1>
        <p className="text-muted-foreground mb-8 max-w-2xl">{city.blurb}</p>

        {isLoading ? (
          <p className="text-muted-foreground">Duke ngarkuar...</p>
        ) : listings.length === 0 ? (
          <p className="text-muted-foreground">
            Ende nuk ka listime në {city.name}. <Link to="/" className="underline">Shikoni të gjitha destinacionet</Link>.
          </p>
        ) : (
          <div className="grid grid-cols-2 md:grid-cols-3 lg:grid-cols-4 gap-6">
            {listings.map((l) => (
              <ListingCard
                key={l.id}
                id={l.id}
                title={l.title}
                location={l.location}
                distance={l.distance}
                dates={l.dates}
                price={l.price}
                rating={Number(l.rating)}
                images={l.images_url || []}
                isDemo={(l as { is_demo?: boolean }).is_demo}
              />
            ))}
          </div>
        )}

        <nav className="mt-14" aria-label="Qytete të tjera">
          <h2 className="font-semibold mb-3">Qytete të tjera</h2>
          <div className="flex flex-wrap gap-2">
            {CITIES.filter((c) => c.slug !== city.slug).map((c) => (
              <Link key={c.slug} to={`/qyteti/${c.slug}`} className="text-sm border border-border rounded-full px-3 py-1.5 hover:bg-secondary">
                {c.name}
              </Link>
            ))}
          </div>
        </nav>
      </main>
      <SiteFooter />
      <MobileNav />
    </div>
  );
};

export default CityPage;
