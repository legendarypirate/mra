import { SPRITE, type IconName } from "./icon-sprite";

// icon() from the reference HTML
export function Icon({ name, size = 18 }: { name: IconName; size?: number }) {
  return (
    <svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
      <use href={`#i-${name}`} />
    </svg>
  );
}

export function IconSprite() {
  return <svg style={{ display: "none" }} xmlns="http://www.w3.org/2000/svg" dangerouslySetInnerHTML={{ __html: SPRITE }} />;
}
