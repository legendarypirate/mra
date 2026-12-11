// Loading and error boxes in the reference HTML's .empty style
export function Loading() {
  return <div className="empty" role="status">Ачаалж байна…</div>;
}

export function ErrorBox({ message, retry }: { message: string; retry?: () => void }) {
  return (
    <div className="empty" role="alert" style={{ color: "#c04e59" }}>
      {message}
      {retry && (
        <div style={{ marginTop: 12 }}>
          <button className="btn soft small" type="button" onClick={retry}>Дахин оролдох</button>
        </div>
      )}
    </div>
  );
}

// Shows loading or error for one or more loads; renders children only when all are ready
export function Loaded({ states, children }: {
  states: { loading: boolean; error?: string; reload: () => void }[];
  children: () => React.ReactNode;
}) {
  const failed = states.find((s) => s.error);
  if (failed) return <ErrorBox message={failed.error!} retry={() => states.forEach((s) => s.error && s.reload())} />;
  if (states.some((s) => s.loading)) return <Loading />;
  return <>{children()}</>;
}
