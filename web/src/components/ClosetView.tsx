import { useRef, useState, type ChangeEvent } from 'react'
import { SLOTS, SLOT_ACCENT, SLOT_TITLE, slotOf, type Garment, type Kind } from '../lib/garment'
import { scan, type ScanResult } from '../lib/scanner'
import { ScanReview } from './ScanReview'

interface Props {
  title: string
  garments: Garment[]
  loading: boolean
  onAdd: (cutout: Blob, fields: { name: string; kind: Kind; colorHex: string }) => Promise<void>
  onDelete: (g: Garment) => void
  onWear: (g: Garment) => void
  onSignOut: () => void
}

export function ClosetView({ title, garments, loading, onAdd, onDelete, onWear, onSignOut }: Props) {
  const cameraInput = useRef<HTMLInputElement>(null)
  const libraryInput = useRef<HTMLInputElement>(null)
  const [scanning, setScanning] = useState(false)
  const [pending, setPending] = useState<ScanResult | null>(null)
  const [error, setError] = useState<string | null>(null)

  async function onFile(e: ChangeEvent<HTMLInputElement>) {
    const file = e.target.files?.[0]
    e.target.value = ''
    if (!file) return
    setScanning(true)
    setError(null)
    try {
      setPending(await scan(file))
    } catch (err) {
      setError(`That photo could not be opened. ${(err as Error).message}`)
    } finally {
      setScanning(false)
    }
  }

  return (
    <>
      <header className="topbar">
        <button className="link" onClick={onSignOut}>Sign out</button>
        <div className="actions">
          <button className="block small" onClick={() => cameraInput.current?.click()}>Take photo</button>
          <button className="block small brown" onClick={() => libraryInput.current?.click()}>Choose photo</button>
        </div>
        <input ref={cameraInput} type="file" accept="image/*" capture="environment" hidden onChange={onFile} />
        <input ref={libraryInput} type="file" accept="image/*" hidden onChange={onFile} />
      </header>
      <h1 className="page-title">{title}</h1>
      {error && <p className="error">{error}</p>}

      {loading ? (
        <p className="muted pad">Loading your closet…</p>
      ) : garments.length === 0 ? (
        <div className="empty">
          <h2>Your closet is empty</h2>
          <p className="muted">Scan a garment with the camera or choose a photo.</p>
        </div>
      ) : (
        SLOTS.map((slot) => {
          const items = garments.filter((g) => slotOf(g.kind) === slot)
          if (items.length === 0) return null
          return (
            <section key={slot} className="slot-section">
              <h2 className="slot-heading">
                <span className="marker" style={{ background: SLOT_ACCENT[slot] }} />
                {SLOT_TITLE[slot]}
              </h2>
              <div className="grid">
                {items.map((g) => (
                  <div key={g.id} className="tile">
                    <button className="tile-image" onClick={() => onWear(g)} title="Wear on mannequin">
                      {g.imageUrl && <img src={g.imageUrl} alt={g.name} loading="lazy" />}
                    </button>
                    <div className="tile-label">
                      <span className="dot" style={{ background: g.colorHex }} />
                      <span className="tile-name">{g.name}</span>
                      <button
                        className="icon-button"
                        aria-label={`Delete ${g.name}`}
                        onClick={() => confirm(`Delete “${g.name}”?`) && onDelete(g)}
                      >
                        ×
                      </button>
                    </div>
                  </div>
                ))}
              </div>
            </section>
          )
        })
      )}

      {scanning && (
        <div className="overlay">
          <div className="sheet small-sheet">
            <p>Scanning…</p>
            <p className="muted tiny">The first scan downloads the background-removal model, which can take a moment.</p>
          </div>
        </div>
      )}
      {pending && (
        <ScanReview
          scan={pending}
          onCancel={() => {
            URL.revokeObjectURL(pending.previewUrl)
            setPending(null)
          }}
          onSave={async (fields) => {
            await onAdd(pending.cutout, fields)
            setPending(null)
          }}
        />
      )}
    </>
  )
}
