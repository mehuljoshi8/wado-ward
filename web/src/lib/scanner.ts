import { averageHex } from './color'

export const MAX_SIDE = 1024

export interface ScanResult {
  cutout: Blob
  previewUrl: string
  colorHex: string
  /** False when background removal failed and the whole photo is used. */
  backgroundRemoved: boolean
}

/** Smallest box holding every pixel with alpha above `threshold`, or null if none. */
export function alphaBounds(
  data: Uint8ClampedArray,
  width: number,
  height: number,
  threshold = 10,
): { x: number; y: number; width: number; height: number } | null {
  let minX = width, minY = height, maxX = -1, maxY = -1
  for (let y = 0; y < height; y++) {
    for (let x = 0; x < width; x++) {
      if (data[(y * width + x) * 4 + 3] > threshold) {
        if (x < minX) minX = x
        if (x > maxX) maxX = x
        if (y < minY) minY = y
        if (y > maxY) maxY = y
      }
    }
  }
  return maxX < 0 ? null : { x: minX, y: minY, width: maxX - minX + 1, height: maxY - minY + 1 }
}

/** Target size that fits within maxSide on the longest edge. Never upscales. */
export function fitSize(w: number, h: number, maxSide: number): { width: number; height: number } {
  const factor = Math.max(w, h) > maxSide ? maxSide / Math.max(w, h) : 1
  return { width: Math.round(w * factor), height: Math.round(h * factor) }
}

function canvas(w: number, h: number) {
  const c = document.createElement('canvas')
  c.width = w
  c.height = h
  const ctx = c.getContext('2d', { willReadFrequently: true })
  if (!ctx) throw new Error('Canvas is not supported in this browser.')
  return { c, ctx }
}

const toPng = (c: HTMLCanvasElement) =>
  new Promise<Blob>((resolve, reject) =>
    c.toBlob((b) => (b ? resolve(b) : reject(new Error('Could not encode image.'))), 'image/png'),
  )

/** Upright (EXIF applied), at most MAX_SIDE on the longest edge. */
async function normalize(file: Blob): Promise<HTMLCanvasElement> {
  const bitmap = await createImageBitmap(file, { imageOrientation: 'from-image' })
  const { width, height } = fitSize(bitmap.width, bitmap.height, MAX_SIDE)
  const { c, ctx } = canvas(width, height)
  ctx.drawImage(bitmap, 0, 0, width, height)
  bitmap.close()
  return c
}

/** Lifts the garment out of the photo in the browser. Returns null if it cannot. */
async function removeBackground(photo: Blob): Promise<HTMLCanvasElement | null> {
  try {
    // Loaded on first scan only; the model (~40 MB) is fetched from IMG.LY's CDN and then cached.
    const { removeBackground } = await import('@imgly/background-removal')
    const masked = await removeBackground(photo, { output: { format: 'image/png' } })
    const bitmap = await createImageBitmap(masked)
    const { c, ctx } = canvas(bitmap.width, bitmap.height)
    ctx.drawImage(bitmap, 0, 0)
    bitmap.close()
    const box = alphaBounds(ctx.getImageData(0, 0, c.width, c.height).data, c.width, c.height)
    if (!box) return null
    const cropped = canvas(box.width, box.height)
    cropped.ctx.drawImage(c, box.x, box.y, box.width, box.height, 0, 0, box.width, box.height)
    return cropped.c
  } catch (err) {
    console.warn('Background removal failed; using the whole photo.', err)
    return null
  }
}

function colorOf(source: HTMLCanvasElement, requireAlpha: boolean): string {
  const side = 32
  const { ctx } = canvas(side, side)
  ctx.imageSmoothingQuality = 'medium'
  ctx.drawImage(source, 0, 0, side, side)
  return averageHex(ctx.getImageData(0, 0, side, side).data, side, side, requireAlpha)
}

export async function scan(file: Blob): Promise<ScanResult> {
  const photo = await normalize(file)
  const masked = await removeBackground(await toPng(photo))
  const cutoutCanvas = masked ?? photo
  const cutout = await toPng(cutoutCanvas)
  return {
    cutout,
    previewUrl: URL.createObjectURL(cutout),
    colorHex: colorOf(cutoutCanvas, masked !== null),
    backgroundRemoved: masked !== null,
  }
}
