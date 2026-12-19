export type Slot = 'top' | 'bottom' | 'outerwear' | 'footwear'
export type Kind = 'tShirt' | 'dressShirt' | 'hoodie' | 'pants' | 'jacket' | 'shoes'

export const SLOTS: Slot[] = ['top', 'bottom', 'outerwear', 'footwear']
export const KINDS: Kind[] = ['tShirt', 'dressShirt', 'hoodie', 'pants', 'jacket', 'shoes']

export const SLOT_TITLE: Record<Slot, string> = {
  top: 'Tops',
  bottom: 'Bottoms',
  outerwear: 'Jackets',
  footwear: 'Shoes',
}

export const KIND_LABEL: Record<Kind, string> = {
  tShirt: 'T-shirt',
  dressShirt: 'Dress shirt',
  hoodie: 'Hoodie',
  pants: 'Pants',
  jacket: 'Jacket',
  shoes: 'Shoes',
}

export function slotOf(kind: Kind): Slot {
  switch (kind) {
    case 'tShirt':
    case 'dressShirt':
    case 'hoodie':
      return 'top'
    case 'pants':
      return 'bottom'
    case 'jacket':
      return 'outerwear'
    case 'shoes':
      return 'footwear'
  }
}

export interface Garment {
  id: string
  name: string
  kind: Kind
  colorHex: string
  imagePath: string
  createdAt: string
  /** Short-lived signed URL for the cut-out image. */
  imageUrl?: string
}

export const MAX_NAME_LENGTH = 60

/** The name to save: the typed name trimmed, or the kind's label when left empty. */
export function finalName(typed: string, kind: Kind): string {
  const trimmed = typed.trim()
  return trimmed === '' ? KIND_LABEL[kind] : [...trimmed].slice(0, MAX_NAME_LENGTH).join('')
}

/** Slot accent colors, matching the iOS app. */
export const PALETTE = {
  brown: '#5A3F3A',
  green: '#2F6B33',
  red: '#A8341F',
  mustard: '#E0A030',
} as const

export const SLOT_ACCENT: Record<Slot, string> = {
  top: PALETTE.green,
  bottom: PALETTE.brown,
  outerwear: PALETTE.red,
  footwear: PALETTE.mustard,
}
