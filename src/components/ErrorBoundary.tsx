import { Component, ReactNode } from "react";

/** Kap gabimet e papritura të ndërfaqes dhe tregon një faqe miqësore në vend të ekranit të bardhë. */
export class ErrorBoundary extends Component<{ children: ReactNode }, { failed: boolean }> {
  state = { failed: false };
  static getDerivedStateFromError() { return { failed: true }; }
  componentDidCatch(error: unknown) { console.error("UI error:", error); }
  render() {
    if (!this.state.failed) return this.props.children;
    return (
      <div className="min-h-screen flex items-center justify-center px-4 bg-background">
        <div className="max-w-md text-center">
          <div className="text-5xl mb-4" aria-hidden="true">🛠️</div>
          <h1 className="text-2xl font-extrabold mb-2">Diçka nuk shkoi mirë</h1>
          <p className="text-muted-foreground mb-6">Ndodhi një gabim i papritur. Rifresko faqen ose kthehu te kryefaqja.</p>
          <div className="flex justify-center gap-2">
            <button onClick={() => window.location.reload()} className="rounded-xl gradient-brand text-white px-5 py-2.5 text-sm font-semibold">Rifresko</button>
            <a href="/" className="rounded-xl border border-border px-5 py-2.5 text-sm font-semibold hover:bg-secondary">Kryefaqja</a>
          </div>
        </div>
      </div>
    );
  }
}
