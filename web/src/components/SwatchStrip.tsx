import { PALETTE } from '../lib/garment'

export function SwatchStrip({ height = 14 }: { height?: number }) {
  return (
    <div className="swatch-strip" style={{ height }} aria-hidden="true">
      {[PALETTE.brown, PALETTE.green, PALETTE.red, PALETTE.mustard].map((c) => (
        <span key={c} style={{ background: c }} />
      ))}
    </div>
  )
}
