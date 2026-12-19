import { BUCKET, supabase } from './supabase'
import type { Garment, Kind } from './garment'

interface Row {
  id: string
  name: string
  kind: Kind
  color_hex: string
  image_path: string
  created_at: string
}

const fromRow = (r: Row): Garment => ({
  id: r.id,
  name: r.name,
  kind: r.kind,
  colorHex: r.color_hex,
  imagePath: r.image_path,
  createdAt: r.created_at,
})

const URL_TTL_SECONDS = 60 * 60 * 6

/** All of the signed-in user's garments, newest first, with signed image URLs. */
export async function listGarments(): Promise<Garment[]> {
  const { data, error } = await supabase
    .from('garments')
    .select('id, name, kind, color_hex, image_path, created_at')
    .order('created_at', { ascending: false })
  if (error) throw error
  const garments = (data as Row[]).map(fromRow)
  if (garments.length === 0) return garments

  const { data: signed, error: signError } = await supabase.storage
    .from(BUCKET)
    .createSignedUrls(garments.map((g) => g.imagePath), URL_TTL_SECONDS)
  if (signError) throw signError
  const byPath = new Map(signed.map((s) => [s.path, s.signedUrl]))
  return garments.map((g) => ({ ...g, imageUrl: byPath.get(g.imagePath) ?? undefined }))
}

export async function addGarment(
  userId: string,
  cutout: Blob,
  fields: { name: string; kind: Kind; colorHex: string },
): Promise<Garment> {
  const id = crypto.randomUUID()
  const path = `${userId}/${id}.png`
  const { error: upError } = await supabase.storage
    .from(BUCKET)
    .upload(path, cutout, { contentType: 'image/png', upsert: false })
  if (upError) throw upError

  const { data, error } = await supabase
    .from('garments')
    .insert({ id, name: fields.name, kind: fields.kind, color_hex: fields.colorHex, image_path: path })
    .select('id, name, kind, color_hex, image_path, created_at')
    .single()
  if (error) {
    await supabase.storage.from(BUCKET).remove([path])
    throw error
  }
  return { ...fromRow(data as Row), imageUrl: URL.createObjectURL(cutout) }
}

export async function deleteGarment(g: Garment): Promise<void> {
  const { error } = await supabase.from('garments').delete().eq('id', g.id)
  if (error) throw error
  await supabase.storage.from(BUCKET).remove([g.imagePath])
}
