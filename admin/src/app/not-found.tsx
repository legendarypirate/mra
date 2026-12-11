import Link from "next/link";

export default function NotFound() {
  return (
    <div className="mra-auth-backdrop">
      <div className="mra-auth-card">
        <h1>Ийм хуудас олдсонгүй</h1>
        <Link className="btn gold" href="/dashboard">Ерөнхий самбар</Link>
      </div>
    </div>
  );
}
