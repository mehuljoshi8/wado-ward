import { useState, type FormEvent } from 'react'
import { supabase } from '../lib/supabase'
import { SwatchStrip } from './SwatchStrip'

export function SignIn() {
  const [email, setEmail] = useState('')
  const [name, setName] = useState('')
  const [sent, setSent] = useState(false)
  const [busy, setBusy] = useState(false)
  const [error, setError] = useState<string | null>(null)

  async function submit(e: FormEvent) {
    e.preventDefault()
    const cleanName = name.split(/\s+/).filter(Boolean).join(' ')
    if (cleanName.length > 40) return setError('Use 40 characters or fewer for your name.')
    setBusy(true)
    setError(null)
    const { error } = await supabase.auth.signInWithOtp({
      email: email.trim(),
      options: {
        emailRedirectTo: window.location.origin,
        data: cleanName ? { name: cleanName } : undefined,
      },
    })
    setBusy(false)
    if (error) setError(error.message)
    else setSent(true)
  }

  return (
    <div className="signin">
      <SwatchStrip height={22} />
      <form className="signin-body" onSubmit={submit}>
        <h1>Wado Ward</h1>
        {sent ? (
          <>
            <p className="muted">Check your email. Open the link we sent to {email} to open your closet.</p>
            <button type="button" className="link" onClick={() => setSent(false)}>
              Use a different email
            </button>
          </>
        ) : (
          <>
            <p className="muted">Sign in with your email to open your closet.</p>
            <input
              className="field"
              type="email"
              required
              autoComplete="email"
              placeholder="you@example.com"
              value={email}
              onChange={(e) => setEmail(e.target.value)}
              autoFocus
            />
            <input
              className="field"
              type="text"
              autoComplete="given-name"
              placeholder="Your name (optional, first time only)"
              value={name}
              onChange={(e) => setName(e.target.value)}
            />
            {error && <p className="error">{error}</p>}
            <button className="block" disabled={busy}>
              {busy ? 'Sending…' : 'Email me a sign-in link'}
            </button>
          </>
        )}
      </form>
    </div>
  )
}
