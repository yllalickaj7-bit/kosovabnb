import { Link } from "react-router-dom";
import { Header } from "@/components/Header";
import { SiteFooter } from "@/components/SiteFooter";
import { SEOHead } from "@/components/SEOHead";
import { SITE } from "@/lib/site";

type Doc = { path: string; title: string; intro: string; sections: [string, string][] };

// Të dhënat e kompanisë plotësohen para nisjes reale (shih [ … ]). Këto janë tekste themelore, jo këshillë ligjore.
const OPERATOR = "[Emri i kompanisë / personit juridik], NUI [numri], adresa [adresa], Kosovë";
const CONTACT = "[email@kontakt]";

export const LEGAL: Record<string, Doc> = {
  terms: {
    path: "/terms", title: "Kushtet e përdorimit",
    intro: "Këto kushte rregullojnë përdorimin e KosovaBnB, platformës që lidh udhëtarët me pronarët e vendbanimeve në Kosovë.",
    sections: [
      ["1. Kush jemi", `Platforma operohet nga ${OPERATOR}. Kontakt: ${CONTACT}.`],
      ["2. Roli ynë", "KosovaBnB është ndërmjetësues: tregon disponueshmërinë dhe çmimin dhe regjistron rezervimin. Kontrata e qëndrimit lidhet midis udhëtarit dhe pronarit. Pronari është përgjegjës për saktësinë e listimit, gjendjen e pronës dhe respektimin e ligjit."],
      ["3. Llogaria", "Duhet të jesh të paktën 18 vjeç. Je përgjegjës për fjalëkalimin dhe për veprimet nën llogarinë tënde. Bizneset japin të dhëna të sakta për veten dhe pronën dhe mund të verifikohen para aktivizimit."],
      ["4. Rezervimet dhe çmimet", "Çmimi final llogaritet nga sistemi në momentin e rezervimit dhe përfshin tarifën e shërbimit. Një rezervim konsiderohet i konfirmuar pasi përfundon pagesa ose pas miratimit sipas mënyrës së zgjedhur. Rezervimet e papaguara mund të lirohen automatikisht pas 30 minutash."],
      ["5. Pagesat", "Gjatë fazës aktuale të platformës pagesat online janë simulim dhe nuk tërhiqen para reale. Kur aktivizohen pagesat reale, ky seksion përditësohet para se të përdoren."],
      ["6. Sjellja e ndaluar", "Ndalohen listime të rreme, mashtrimi, përdorimi i platformës për qëllime të paligjshme, përpjekjet për të anashkaluar sigurinë dhe mbledhja e të dhënave të përdoruesve të tjerë."],
      ["7. Përgjegjësia", "Platforma ofrohet ashtu siç është. Nuk jemi përgjegjës për qëndrimin vetë, për dëmet e shkaktuara nga pronari ose udhëtari, as për ndërprerje të përkohshme të shërbimit, brenda kufijve që lejon ligji."],
      ["8. Ndryshimet", "Mund t'i përditësojmë këto kushte. Ndryshimet e rëndësishme shpallen në faqe. Vazhdimi i përdorimit nënkupton pranim."],
      ["9. E drejta e zbatueshme", "Zbatohet ligji i Republikës së Kosovës. Mosmarrëveshjet zgjidhen së pari me bisedë, pastaj para gjykatave kompetente."],
    ],
  },
  privacy: {
    path: "/privacy", title: "Politika e privatësisë",
    intro: "Shpjegojmë cilat të dhëna mbledhim, pse i mbledhim dhe çfarë të drejtash ke.",
    sections: [
      ["1. Kontrolluesi i të dhënave", `${OPERATOR}. Kontakt për privatësinë: ${CONTACT}.`],
      ["2. Çfarë mbledhim", "Të dhënat e llogarisë (emri, email-i), të dhënat e rezervimit (datat, numri i mysafirëve, telefoni), të dhënat e biznesit (emri, qyteti, telefoni, lloji i pronës) dhe mesazhet me asistentin AI. Pagesat janë simulim dhe nuk ruajmë numra kartash; ruhen vetëm katër shifrat e fundit të kartës provë."],
      ["3. Pse i përdorim", "Për të krijuar dhe menaxhuar llogarinë, për të kryer dhe konfirmuar rezervimin, për të dërguar njoftime lidhur me rezervimin, për sigurinë dhe parandalimin e mashtrimit dhe për ta përmirësuar shërbimin."],
      ["4. Asistenti AI", "Mesazhet që i shkruan asistentit dërgohen te një ofrues i jashtëm i modeleve gjuhësore për të gjeneruar përgjigjen. Mos shkruaj të dhëna të ndjeshme (fjalëkalime, numra kartash)."],
      ["5. Me kë i ndajmë", "Me pronarin e rezervimit (emri, kontakti, datat), me ofruesit teknikë që e bëjnë të mundur platformën (hosting, baza e të dhënave, ofruesi i AI-së, dhe më vonë ofruesi i pagesave dhe email-it) dhe me autoritetet kur e kërkon ligji. Nuk i shesim të dhënat."],
      ["6. Sa i ruajmë", "Sa ka llogarinë aktive dhe aq sa kërkon ligji për evidencat e rezervimeve."],
      ["7. Të drejtat e tua", `Mund të kërkosh qasje, korrigjim ose fshirje të të dhënave dhe të kundërshtosh përpunimin duke na shkruar te ${CONTACT}.`],
      ["8. Cookie dhe ruajtje lokale", "Përdorim ruajtje lokale të shfletuesit për të mbajtur sesionin e kyçjes dhe preferencat (gjuha, tema). Nuk përdorim cookie reklamuese."],
    ],
  },
  cancellation: {
    path: "/cancellation", title: "Politika e anulimit",
    intro: "Si funksionon anulimi i një rezervimi në KosovaBnB.",
    sections: [
      ["1. Rezervim i papaguar", "Nëse pagesa nuk kryhet brenda 30 minutave, rezervimi lirohet automatikisht dhe dhoma bëhet sërish e disponueshme."],
      ["2. Anulim nga udhëtari", "Udhëtari mund ta anulojë rezervimin nga faqja 'Rezervimet e mia'. Rimbursimi varet nga rregulla e pronës: [përcakto: p.sh. falas deri 48 orë para mbërritjes, pas kësaj 50%]."],
      ["3. Anulim nga pronari", "Nëse pronari e anulon rezervimin, udhëtari njoftohet dhe merr rimbursim të plotë."],
      ["4. Rimbursimet", "Rimbursimet bëhen me të njëjtën mënyrë pagese. Gjatë fazës së pagesave të simuluara nuk ka lëvizje parash."],
      ["5. Mosmarrëveshje", `Shkruaj te ${CONTACT} dhe do të ndërmjetësojmë mes udhëtarit dhe pronarit.`],
    ],
  },
};

const LegalPage = ({ doc }: { doc: keyof typeof LEGAL }) => {
  const d = LEGAL[doc];
  return (
    <div className="min-h-screen bg-background">
      <SEOHead title={`${d.title} | KosovaBnB`} description={d.intro} canonical={`${SITE}${d.path}`} />
      <Header />
      <main className="max-w-3xl mx-auto px-6 pt-32 pb-28">
        <nav className="flex gap-4 text-sm mb-6 text-muted-foreground" aria-label="Dokumentet ligjore">
          {Object.values(LEGAL).map((x) => <Link key={x.path} to={x.path} className={x.path === d.path ? "text-foreground font-semibold" : "hover:text-foreground"}>{x.title}</Link>)}
        </nav>
        <h1 className="text-3xl sm:text-4xl font-extrabold tracking-tight mb-3">{d.title}</h1>
        <p className="text-muted-foreground mb-8">{d.intro}</p>
        <div className="space-y-6">
          {d.sections.map(([h, t]) => (<section key={h}><h2 className="text-lg font-bold mb-1.5">{h}</h2><p className="text-foreground/85 leading-relaxed">{t}</p></section>))}
        </div>
        <p className="mt-10 text-xs text-muted-foreground">Përditësuar: Dhjetor 2026. Ky tekst është model themelor dhe duhet rishikuar nga një jurist para nisjes komerciale.</p>
      </main>
      <SiteFooter />
    </div>
  );
};
export default LegalPage;
