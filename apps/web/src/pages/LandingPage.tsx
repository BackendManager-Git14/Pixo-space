export function LandingPage() {
  return (
    <section className="flex flex-1 flex-col items-start justify-center gap-4">
      <p className="text-xs font-medium uppercase tracking-wider text-muted-foreground">
        PIXO Platform
      </p>
      <h1 className="text-3xl font-semibold tracking-tight">PIXO</h1>
      <p className="max-w-xl text-sm leading-relaxed text-muted-foreground">
        This is the initial placeholder frontend shell for the new PIXO platform. Application
        features, authentication, and final visual design tokens will be implemented in subsequent
        approved tasks.
      </p>
    </section>
  );
}
