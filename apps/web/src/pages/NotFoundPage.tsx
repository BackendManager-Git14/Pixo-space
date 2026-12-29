import { Link } from 'react-router-dom';

export function NotFoundPage() {
  return (
    <section className="flex flex-1 flex-col items-start justify-center gap-4">
      <p className="text-xs font-medium uppercase tracking-wider text-muted-foreground">404</p>
      <h1 className="text-2xl font-semibold tracking-tight">Page not found</h1>
      <p className="text-sm text-muted-foreground">The requested page does not exist.</p>
      <Link
        to="/"
        className="inline-flex items-center rounded-md border border-border px-3 py-1.5 text-sm font-medium hover:bg-muted"
      >
        Return home
      </Link>
    </section>
  );
}
