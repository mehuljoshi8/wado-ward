export const FALLBACK_HEX = '#808080'

function hex2(n: number): string {
  return Math.min(255, Math.max(0, Math.round(n))).toString(16).padStart(2, '0').toUpperCase()
}

export function toHex(r: number, g: number, b: number): string {
  return `#${hex2(r)}${hex2(g)}${hex2(b)}`
}

/**
 * Average color of an RGBA pixel buffer (non-premultiplied, as canvas returns it) as "#RRGGBB".
 * - requireAlpha: true  — for a cut-out: only pixels with alpha >= 200 count.
 * - requireAlpha: false — for an unmasked photo: only the middle 12/32 of each side counts,
 *   because the garment is usually centered and the edges are background.
 */
export function averageHex(
  data: Uint8ClampedArray,
  width: number,
  height: number,
  requireAlpha: boolean,
): string {
  const x0 = requireAlpha ? 0 : Math.floor((width * 10) / 32)
  const x1 = requireAlpha ? width : Math.ceil((width * 22) / 32)
  const y0 = requireAlpha ? 0 : Math.floor((height * 10) / 32)
  const y1 = requireAlpha ? height : Math.ceil((height * 22) / 32)
  let r = 0, g = 0, b = 0, count = 0
  for (let y = y0; y < y1; y++) {
    for (let x = x0; x < x1; x++) {
      const i = (y * width + x) * 4
      const a = data[i + 3]
      if (a === 0 || (requireAlpha && a < 200)) continue
      r += data[i]
      g += data[i + 1]
      b += data[i + 2]
      count++
    }
  }
  return count === 0 ? FALLBACK_HEX : toHex(r / count, g / count, b / count)
}

/** WCAG 2 relative luminance of "#RRGGBB", or null if invalid. */
export function luminance(hex: string): number | null {
  const s = hex.replace(/^#/, '')
  if (!/^[0-9a-fA-F]{6}$/.test(s)) return null
  const v = parseInt(s, 16)
  const channel = (shift: number) => {
    const c = ((v >> shift) & 0xff) / 255
    return c <= 0.03928 ? c / 12.92 : ((c + 0.055) / 1.055) ** 2.4
  }
  return 0.2126 * channel(16) + 0.7152 * channel(8) + 0.0722 * channel(0)
}

/** WCAG 2 contrast ratio (1 to 21), or null if either color is invalid. */
export function contrastRatio(a: string, b: string): number | null {
  const la = luminance(a), lb = luminance(b)
  if (la === null || lb === null) return null
  const [hi, lo] = la >= lb ? [la, lb] : [lb, la]
  return (hi + 0.05) / (lo + 0.05)
}
