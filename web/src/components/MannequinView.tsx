import { SLOTS, SLOT_ACCENT, SLOT_TITLE, slotOf, type Garment, type Slot } from '../lib/garment'
import { DRAW_ORDER, garmentFrame } from '../lib/mannequinLayout'

interface Props {
  garments: Garment[]
  worn: (slot: Slot) => Garment | undefined
  onWear: (g: Garment) => void
  onRemove: (slot: Slot) => void
}

// Figure units: 200 wide by 400 tall (aspect 0.5, as on iOS).
const W = 200
const H = 400
const SKIN = '#C9A683'

function Capsule({ cx, cy, w, h, rotate = 0 }: { cx: number; cy: number; w: number; h: number; rotate?: number }) {
  return (
    <rect
      x={cx - w / 2}
      y={cy - h / 2}
      width={w}
      height={h}
      rx={Math.min(w, h) / 2}
      fill={SKIN}
      transform={rotate ? `rotate(${rotate} ${cx} ${cy})` : undefined}
    />
  )
}

function Figure({ worn }: { worn: Props['worn'] }) {
  return (
    <svg className="mannequin" viewBox={`0 0 ${W} ${H}`} role="img" aria-label="Mannequin wearing the chosen outfit">
      <circle cx={0.5 * W} cy={0.075 * H} r={0.11 * W} fill={SKIN} />
      <Capsule cx={0.5 * W} cy={0.145 * H} w={0.08 * W} h={0.05 * H} />
      <rect x={0.27 * W} y={0.155 * H} width={0.46 * W} height={0.31 * H} rx={0.08 * W} fill={SKIN} />
      <Capsule cx={0.2 * W} cy={0.32 * H} w={0.1 * W} h={0.3 * H} rotate={4} />
      <Capsule cx={0.8 * W} cy={0.32 * H} w={0.1 * W} h={0.3 * H} rotate={-4} />
      <Capsule cx={0.39 * W} cy={0.69 * H} w={0.19 * W} h={0.43 * H} />
      <Capsule cx={0.61 * W} cy={0.69 * H} w={0.19 * W} h={0.43 * H} />
      {DRAW_ORDER.map((slot) => {
        const g = worn(slot)
        if (!g?.imageUrl) return null
        const f = garmentFrame(slot, W, H)
        return (
          <image
            key={slot}
            href={g.imageUrl}
            x={f.x}
            y={f.y}
            width={f.width}
            height={f.height}
            preserveAspectRatio="xMidYMid meet"
          />
        )
      })}
    </svg>
  )
}

export function MannequinView({ garments, worn, onWear, onRemove }: Props) {
  return (
    <>
      <h1 className="page-title">Mannequin</h1>
      <div className="mannequin-layout">
        <Figure worn={worn} />
        <div className="pickers">
          {SLOTS.map((slot) => {
            const items = garments.filter((g) => slotOf(g.kind) === slot)
            const current = worn(slot)
            return (
              <section key={slot} className="slot-section">
                <h2 className="slot-heading">
                  <span className="marker" style={{ background: SLOT_ACCENT[slot] }} />
                  {SLOT_TITLE[slot]}
                </h2>
                {items.length === 0 ? (
                  <p className="muted tiny">Nothing here yet. Scan one in the Closet tab.</p>
                ) : (
                  <div className="picker-row">
                    <button className="block small brown" onClick={() => onRemove(slot)}>None</button>
                    {items.map((g) => (
                      <button
                        key={g.id}
                        className="thumb"
                        aria-pressed={current?.id === g.id}
                        aria-label={g.name}
                        title={g.name}
                        onClick={() => onWear(g)}
                      >
                        {g.imageUrl && <img src={g.imageUrl} alt="" />}
                      </button>
                    ))}
                  </div>
                )}
              </section>
            )
          })}
        </div>
      </div>
    </>
  )
}
