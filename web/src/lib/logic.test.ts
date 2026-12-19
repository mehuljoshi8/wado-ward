import { describe, expect, it } from 'vitest'
import { averageHex, contrastRatio, FALLBACK_HEX, luminance } from './color'
import { finalName, KINDS, PALETTE, slotOf } from './garment'
import { DRAW_ORDER, garmentFrame } from './mannequinLayout'
import { alphaBounds, fitSize } from './scanner'

function solid(w: number, h: number, rgba: [number, number, number, number]) {
  const d = new Uint8ClampedArray(w * h * 4)
  for (let i = 0; i < w * h; i++) d.set(rgba, i * 4)
  return d
}

describe('garment', () => {
  it('maps every kind to its slot', () => {
    expect(KINDS.map(slotOf)).toEqual(['top', 'top', 'top', 'bottom', 'outerwear', 'footwear'])
  })
  it('falls back to the kind label when the name is blank', () => {
    expect(finalName('   ', 'hoodie')).toBe('Hoodie')
    expect(finalName('  Blue tee ', 'tShirt')).toBe('Blue tee')
  })
  it('truncates long names to 60 characters', () => {
    expect(finalName('x'.repeat(80), 'pants')).toHaveLength(60)
  })
})

describe('color', () => {
  it('averages opaque pixels of a cut-out', () => {
    const d = solid(4, 4, [255, 0, 0, 255])
    d.set([0, 0, 255, 0], 0) // transparent pixel ignored
    expect(averageHex(d, 4, 4, true)).toBe('#FF0000')
  })
  it('ignores semi-transparent pixels when alpha is required', () => {
    expect(averageHex(solid(4, 4, [10, 20, 30, 150]), 4, 4, true)).toBe(FALLBACK_HEX)
  })
  it('uses only the center of an unmasked photo', () => {
    const d = solid(32, 32, [0, 0, 0, 255])
    for (let y = 10; y < 22; y++) for (let x = 10; x < 22; x++) d.set([0, 255, 0, 255], (y * 32 + x) * 4)
    expect(averageHex(d, 32, 32, false)).toBe('#00FF00')
  })
  it('computes WCAG contrast', () => {
    expect(contrastRatio('#000000', '#FFFFFF')).toBeCloseTo(21, 5)
    expect(luminance('nope')).toBeNull()
  })
  it('keeps white button labels readable on the button fills', () => {
    for (const fill of [PALETTE.green, PALETTE.brown, PALETTE.red]) {
      expect(contrastRatio(fill, '#FFFFFF')!).toBeGreaterThanOrEqual(4.5)
    }
  })
})

describe('mannequin layout', () => {
  it('draws bottoms first and shoes last', () => {
    expect(DRAW_ORDER[0]).toBe('bottom')
    expect(DRAW_ORDER[DRAW_ORDER.length - 1]).toBe('footwear')
  })
  it('keeps every frame inside the figure', () => {
    for (const slot of DRAW_ORDER) {
      const f = garmentFrame(slot, 200, 400)
      expect(f.x).toBeGreaterThanOrEqual(0)
      expect(f.y).toBeGreaterThanOrEqual(0)
      expect(f.x + f.width).toBeLessThanOrEqual(200)
      expect(f.y + f.height).toBeLessThanOrEqual(400.0001)
    }
  })
})

describe('scanner helpers', () => {
  it('finds the bounding box of visible pixels', () => {
    const d = solid(5, 5, [0, 0, 0, 0])
    d.set([1, 1, 1, 255], (1 * 5 + 2) * 4)
    d.set([1, 1, 1, 255], (3 * 5 + 3) * 4)
    expect(alphaBounds(d, 5, 5)).toEqual({ x: 2, y: 1, width: 2, height: 3 })
    expect(alphaBounds(solid(2, 2, [0, 0, 0, 0]), 2, 2)).toBeNull()
  })
  it('shrinks to the max side and never upscales', () => {
    expect(fitSize(4032, 3024, 1024)).toEqual({ width: 1024, height: 768 })
    expect(fitSize(500, 300, 1024)).toEqual({ width: 500, height: 300 })
  })
})
