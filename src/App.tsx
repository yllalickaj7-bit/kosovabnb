import { Toaster } from "@/components/ui/toaster";
import { Toaster as Sonner } from "@/components/ui/sonner";
import { TooltipProvider } from "@/components/ui/tooltip";
import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { RequireRole } from "@/components/RequireRole";
import { Suspense, lazy } from "react";
import { BrowserRouter, Routes, Route } from "react-router-dom";
import { ErrorBoundary } from "@/components/ErrorBoundary";
import { LanguageProvider } from "@/contexts/LanguageContext";
import { ThemeProvider } from "@/contexts/ThemeContext";
import { AuthProvider } from "@/contexts/AuthContext";
import Index from "./pages/Index";
import ListingPage from "./pages/ListingPage";
const AdminPage = lazy(() => import("./pages/AdminPage"));
const CityPage = lazy(() => import("./pages/CityPage"));
import AuthPage from "./pages/AuthPage";
import ExperiencesPage from "./pages/ExperiencesPage";
import ServicesPage from "./pages/ServicesPage";
import BecomeHostPage from "./pages/BecomeHostPage";
import CheckoutPage from "./pages/CheckoutPage";
import MyBookingsPage from "./pages/MyBookingsPage";
const HostDashboardPage = lazy(() => import("./pages/HostDashboardPage"));
const SimulatorPage = lazy(() => import("./pages/SimulatorPage"));
const RevenueManagerPage = lazy(() => import("./pages/RevenueManagerPage"));
const PlannerPage = lazy(() => import("./pages/PlannerPage"));
import { ChatWidget } from "@/components/ChatWidget";
import NotFound from "./pages/NotFound";
import LegalPage from "./pages/LegalPage";

// Kursim i trafikut (egress): të dhënat mbahen 5 minuta, pa rikërkim kur kthehesh te dritarja
const queryClient = new QueryClient({
  defaultOptions: { queries: { staleTime: 5 * 60 * 1000, gcTime: 30 * 60 * 1000, refetchOnWindowFocus: false, retry: 1 } },
});

const App = () => (
  <QueryClientProvider client={queryClient}>
    <ThemeProvider>
      <LanguageProvider>
        <TooltipProvider>
          <Toaster />
          <Sonner />
          <BrowserRouter>
            <AuthProvider>
              <ErrorBoundary>
              <Suspense fallback={<div className="min-h-screen flex items-center justify-center text-muted-foreground">Duke ngarkuar…</div>}>
              <Routes>
                <Route path="/" element={<Index />} />
                <Route path="/qyteti/:slug" element={<CityPage />} />
                <Route path="/listing/:id" element={<ListingPage />} />
                <Route path="/admin" element={<RequireRole role="admin"><AdminPage /></RequireRole>} />
                <Route path="/auth" element={<AuthPage />} />
                <Route path="/experiences" element={<ExperiencesPage />} />
                <Route path="/services" element={<ServicesPage />} />
                <Route path="/become-host" element={<BecomeHostPage />} />
                <Route path="/checkout/:id" element={<CheckoutPage />} />
                <Route path="/bookings" element={<MyBookingsPage />} />
                <Route path="/host" element={<HostDashboardPage />} />
                <Route path="/host/revenue" element={<RequireRole role="host"><RevenueManagerPage /></RequireRole>} />
                <Route path="/simulator" element={<RequireRole role="host"><SimulatorPage /></RequireRole>} />
                <Route path="/planner" element={<PlannerPage />} />
                <Route path="/terms" element={<LegalPage doc="terms" />} />
                <Route path="/privacy" element={<LegalPage doc="privacy" />} />
                <Route path="/cancellation" element={<LegalPage doc="cancellation" />} />
                {/* ADD ALL CUSTOM ROUTES ABOVE THE CATCH-ALL "*" ROUTE */}
                <Route path="*" element={<NotFound />} />
              </Routes>
              </Suspense>
              </ErrorBoundary>
              <ChatWidget />
            </AuthProvider>
          </BrowserRouter>
        </TooltipProvider>
      </LanguageProvider>
    </ThemeProvider>
  </QueryClientProvider>
);

export default App;
