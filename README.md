# Wado Ward

Scan your clothes, keep them in an online closet, and dress a mannequin, from any browser.

- `web/` is the web app (Vite, React, TypeScript). It deploys to Vercel.
- `supabase/` holds the database schema. Sign-in, garment data and garment images live in Supabase.
- `ios/` is the original on-device iPhone prototype, kept for reference.

## How it works
- **Sign in:** Supabase email magic link. Each user sees only their own closet (row-level security).
- **Scan:** "Take photo" opens the phone camera. "Choose photo" opens the photo library.
  The browser removes the background with `@imgly/background-removal`, crops to the garment and
  guesses its color. The model downloads on the first scan and is then cached.
- **Save:** the cut-out PNG goes to the private `garments` storage bucket at `<user id>/<garment id>.png`.
  Its details go in the `garments` table.
- **Mannequin:** the outfit you put together is remembered in this browser.

## 1. Set up Supabase
1. Create a project at https://supabase.com/dashboard.
2. Open **SQL Editor**, paste in `supabase/migrations/0001_init.sql` and click **Run**.
   This creates the table, the storage bucket and the access policies.
3. Open **Project Settings → API** and copy the **Project URL** and the **anon / publishable key**.
4. Open **Authentication → URL Configuration**:
   - **Site URL:** your Vercel URL (use `http://localhost:5173` until you deploy).
   - **Redirect URLs:** add `http://localhost:5173/**` and `https://<your-app>.vercel.app/**`.

Supabase's built-in email sender is rate limited (a few emails per hour). That is fine for
personal use. For more users, add your own SMTP provider under Authentication → Emails.

## 2. Run it locally
```sh
cd web
cp .env.example .env.local   # paste in the URL and key
npm install
npm run dev                  # http://localhost:5173
npm test                     # unit tests
```

## 3. Deploy to Vercel
1. Push this repo to GitHub.
2. At https://vercel.com/new, import the repo.
3. Set **Root Directory** to `web`. Vercel detects Vite (build command `npm run build`, output folder `dist`).
4. Add the environment variables `VITE_SUPABASE_URL` and `VITE_SUPABASE_ANON_KEY`.
5. Deploy. Then add the production URL to Supabase's Site URL and Redirect URLs (step 1.4).

Every push to `main` redeploys automatically.

## Known limits
- You pick the garment kind yourself. The iPhone app guessed it with Apple's Vision labels,
  and the browser has nothing built in to replace that.
- `@imgly/background-removal` is AGPL-3.0 licensed. That is fine for a personal or open-source
  project. A closed-source commercial product would need IMG.LY's commercial license or
  another way to remove backgrounds.
- The mannequin is a flat 2D dress-up, not a 3D body fit.

## Current deployment
- **Hosting:** Vercel project `wado-ward` (root directory `web`). Every push to `main` redeploys.
- **Database and sign-in:** Supabase project `wado-ward` (`sxbqhhxmetrwhsndrxuj`). The schema in `supabase/migrations` is applied.
- **Vercel env vars:** `VITE_SUPABASE_URL` and `VITE_SUPABASE_ANON_KEY` (Production and Preview). Both are safe in a browser.
- **After each new Vercel URL:** add it to Supabase under Authentication, then URL Configuration (Site URL and Redirect URLs).
