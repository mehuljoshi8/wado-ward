import { useState, type FormEvent } from 'react'
import { KINDS, KIND_LABEL, MAX_NAME_LENGTH, finalName, type Kind } from '../lib/garment'
import type { ScanResult } from '../lib/scanner'

interface Props {
  scan: ScanResult
  onCancel: () => void
  onSave: (fields: { name: string; kind: Kind; colorHex: string }) => Promise<void>
}

export function ScanReview({ scan, onCancel, onSave }: Props) {
  const [name, setName] = useState('')
  const [kind, setKind] = useState<Kind>('tShirt')
  const [color, setColor] = useState(scan.colorHex.toLowerCase())
  const [saving, setSaving] = useState(false)
  const [error, setError] = useState<string | null>(null)

  async function submit(e: FormEvent) {
    e.preventDefault()
    setSaving(true)
    setError(null)
    try {
      await onSave({ name: finalName(name, kind), kind, colorHex: color.toUpperCase() })
    } catch (err) {
      setError(`Could not save: ${(err as Error).message}`)
      setSaving(false)
    }
  }

  return (
    <div className="overlay" role="dialog" aria-modal="true" aria-label="New garment">
      <form className="sheet" onSubmit={submit}>
        <div className="sheet-header">
          <button type="button" className="link" onClick={onCancel} disabled={saving}>Cancel</button>
          <strong>New garment</strong>
          <button className="link strong" disabled={saving}>{saving ? 'Saving…' : 'Save'}</button>
        </div>
        <div className="preview">
          <img src={scan.previewUrl} alt="Scanned garment" />
        </div>
        {!scan.backgroundRemoved && (
          <p className="muted tiny">Background removal was not available, so the whole photo is used.</p>
        )}
        <label className="row">
          <span>Name</span>
          <input
            className="field"
            placeholder="Optional"
            maxLength={MAX_NAME_LENGTH}
            value={name}
            onChange={(e) => setName(e.target.value)}
          />
        </label>
        <label className="row">
          <span>Kind</span>
          <select className="field" value={kind} onChange={(e) => setKind(e.target.value as Kind)}>
            {KINDS.map((k) => (
              <option key={k} value={k}>{KIND_LABEL[k]}</option>
            ))}
          </select>
        </label>
        <label className="row">
          <span>Color</span>
          <input type="color" value={color} onChange={(e) => setColor(e.target.value)} />
        </label>
        <p className="muted tiny">The color is a guess from the photo. Pick the kind and fix the color if it is off.</p>
        {error && <p className="error">{error}</p>}
      </form>
    </div>
  )
}
