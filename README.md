# Taskflow

A ClickUp-style personal task manager: lists → tasks → sub-tasks, Eisenhower
priority matrix, comments with attachments, a live dashboard, and reports —
with a real login and real cross-device sync (changes on one device appear on
your others automatically, no refresh needed).

## 1. Create your free database (Supabase) — ~5 minutes

1. Go to https://supabase.com → sign up (free) → **New project**.
2. Once it's created, open **SQL Editor** (left sidebar) → **New query**.
3. Paste the entire contents of `supabase.sql` (in this folder) → **Run**.
   This creates your tables, security rules, and the file-attachment storage
   bucket, and turns on realtime sync.
4. Go to **Project Settings → API**. Copy the **Project URL** and the
   **anon public** key — you'll need both in step 3 below.
5. Go to **Authentication → Providers** and make sure **Email** is enabled
   (it is by default). You can turn off "Confirm email" under
   **Authentication → Settings** if you'd rather skip the confirmation email
   for a personal app.

## 2. Run it locally to test (optional but recommended)

You'll need [Node.js](https://nodejs.org) installed.

```bash
cd taskflow
cp .env.example .env
# open .env and paste your Project URL and anon key from step 1.4
npm install
npm run dev
```

Open the URL it prints (usually `http://localhost:5173`), sign up with your
email, and try it out.

## 3. Host it so you can reach it from any device

**Easiest: Vercel**

1. Push this folder to a new GitHub repo (or use `npx vercel` from inside the
   folder, which skips GitHub entirely).
2. Go to https://vercel.com → **Add New Project** → import your repo.
3. In the project's **Environment Variables**, add:
   - `VITE_SUPABASE_URL` = your Project URL
   - `VITE_SUPABASE_ANON_KEY` = your anon key
4. Deploy. You'll get a URL like `https://taskflow-yourname.vercel.app` —
   that's your app, reachable from your phone, tablet, or any computer.

**On your phone:** open that URL in Chrome/Safari, then use
"Add to Home Screen" (share menu) so it opens full-screen like a native app.

Netlify works the same way if you'd rather use that (drag-and-drop the
`npm run build` output, or connect the GitHub repo — same environment
variables apply).

## How data & sync work

- Every list, task, comment, and file belongs to your logged-in account only
  (enforced by database rules, not just the app) — nobody else can see it,
  and you can log in from as many devices as you like.
- Changes sync live: add a task on your phone, it appears on your laptop
  within a second or two, no refresh needed.
- Attachments (images, docs up to 2MB, 5 per comment) are stored in Supabase
  Storage, not stuffed into the database — much more headroom than the
  free-tier database limit alone.

## Notes

- Free tiers: Supabase (500MB database, 1GB file storage, no time limit) and
  Vercel (generous free hosting for personal projects) comfortably cover a
  personal task manager. You won't need to pay unless usage grows a lot.
- Want a second person to use it? Sign-up is open by default — anyone with
  the URL can create an account. If this should stay private to you, turn off
  **Authentication → Providers → Email → Allow new users to sign up** in
  Supabase once your own account exists.
