import { Link, Outlet } from 'react-router-dom';

export function AppShell() {
  return (
    <div className="min-h-screen flex flex-col bg-background text-foreground">
      <header className="border-b border-border">
        <div className="mx-auto flex h-14 max-w-5xl items-center justify-between px-4">
          <Link to="/" className="text-base font-semibold tracking-tight">
            PIXO
          </Link>
          <span className="text-xs text-muted-foreground">Foundation Setup</span>
        </div>
      </header>

      <main className="mx-auto flex w-full max-w-5xl flex-1 flex-col px-4 py-12">
        <Outlet />
      </main>

      <footer className="border-t border-border">
        <div className="mx-auto flex max-w-5xl items-center justify-between px-4 py-4 text-xs text-muted-foreground">
          <span>PIXO Platform</span>
          <span>Placeholder shell — design review pending</span>
        </div>
      </footer>
    </div>
  );
}
