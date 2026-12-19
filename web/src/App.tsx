import { useCallback, useEffect, useState } from 'react'
import type { Session } from '@supabase/supabase-js'
import { configError, supabase } from './lib/supabase'
import { addGarment, deleteGarment, listGarments } from './lib/closet'
import { slotOf, type Garment, type Kind, type Slot } from './lib/garment'
import { SignIn } from './components/SignIn'
import { ClosetView } from './components/ClosetView'
import { MannequinView } from './components/MannequinView'

type Outfit = Partial<Record<Slot, string>>
type Tab = 'closet' | 'mannequin'

const outfitKey = (userId: string) => `wado-outfit:${userId}`

function loadOutfit(userId: string): Outfit {
  try {
    return JSON.parse(localStorage.getItem(outfitKey(userId)) ?? '{}') as Outfit
  } catch {
    return {}
  }
}

export default function App() {
  const [session, setSession] = useState<Session | null>(null)
  const [ready, setReady] = useState(false)

  useEffect(() => {
    supabase.auth.getSession().then(({ data }) => {
      setSession(data.session)
      setReady(true)
    })
    const { data } = supabase.auth.onAuthStateChange((_event, s) => setSession(s))
    return () => data.subscription.unsubscribe()
  }, [])

  if (configError) return <div className="center-message">{configError}</div>
  if (!ready) return <div className="center-message">Loading…</div>
  if (!session) return <SignIn />
  return <Closet key={session.user.id} session={session} />
}

function Closet({ session }: { session: Session }) {
  const userId = session.user.id
  const displayName =
    (session.user.user_metadata?.name as string | undefined)?.trim() ||
    session.user.email?.split('@')[0] ||
    'My'

  const [tab, setTab] = useState<Tab>('closet')
  const [garments, setGarments] = useState<Garment[]>([])
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState<string | null>(null)
  const [outfit, setOutfit] = useState<Outfit>(() => loadOutfit(userId))

  useEffect(() => {
    listGarments()
      .then(setGarments)
      .catch((e: Error) => setError(`Could not load your closet: ${e.message}`))
      .finally(() => setLoading(false))
  }, [])

  useEffect(() => {
    try {
      localStorage.setItem(outfitKey(userId), JSON.stringify(outfit))
    } catch {
      /* storage unavailable; outfit just won't persist */
    }
  }, [outfit, userId])

  const add = useCallback(
    async (cutout: Blob, fields: { name: string; kind: Kind; colorHex: string }) => {
      const g = await addGarment(userId, cutout, fields)
      setGarments((gs) => [g, ...gs])
    },
    [userId],
  )

  const remove = useCallback(async (g: Garment) => {
    try {
      await deleteGarment(g)
      setGarments((gs) => gs.filter((x) => x.id !== g.id))
      setOutfit((o) => {
        const slot = slotOf(g.kind)
        if (o[slot] !== g.id) return o
        const next = { ...o }
        delete next[slot]
        return next
      })
    } catch (e) {
      setError(`Could not delete: ${(e as Error).message}`)
    }
  }, [])

  const wear = useCallback((g: Garment) => setOutfit((o) => ({ ...o, [slotOf(g.kind)]: g.id })), [])
  const unwear = useCallback(
    (slot: Slot) =>
      setOutfit((o) => {
        const next = { ...o }
        delete next[slot]
        return next
      }),
    [],
  )

  const worn = (slot: Slot) => garments.find((g) => g.id === outfit[slot])

  return (
    <div className="app">
      <main className="content">
        {error && (
          <div className="banner" role="alert">
            {error} <button className="link" onClick={() => setError(null)}>Dismiss</button>
          </div>
        )}
        {tab === 'closet' ? (
          <ClosetView
            title={`${displayName}'s closet`}
            garments={garments}
            loading={loading}
            onAdd={add}
            onDelete={remove}
            onWear={(g) => {
              wear(g)
              setTab('mannequin')
            }}
            onSignOut={() => supabase.auth.signOut()}
          />
        ) : (
          <MannequinView garments={garments} worn={worn} onWear={wear} onRemove={unwear} />
        )}
      </main>
      <nav className="tabbar" aria-label="Sections">
        <button aria-current={tab === 'closet'} onClick={() => setTab('closet')}>
          Closet
        </button>
        <button aria-current={tab === 'mannequin'} onClick={() => setTab('mannequin')}>
          Mannequin
        </button>
      </nav>
    </div>
  )
}
