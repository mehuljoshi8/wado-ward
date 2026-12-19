import type { Slot } from './garment'

/** Back to front. */
export const DRAW_ORDER: Slot[] = ['bottom', 'top', 'outerwear', 'footwear']

export interface Frame {
  x: number
  y: number
  width: number
  height: number
}

const FRACTIONS: Record<Slot, [cx: number, cy: number, fw: number, fh: number]> = {
  top: [0.5, 0.32, 0.7, 0.34],
  outerwear: [0.5, 0.33, 0.82, 0.38],
  bottom: [0.5, 0.68, 0.5, 0.46],
  footwear: [0.5, 0.945, 0.6, 0.1],
}

/** Where each garment cut-out sits on the mannequin, in the figure's own units. */
export function garmentFrame(slot: Slot, width: number, height: number): Frame {
  const [cx, cy, fw, fh] = FRACTIONS[slot]
  const w = width * fw, h = height * fh
  return { x: width * cx - w / 2, y: height * cy - h / 2, width: w, height: h }
}
