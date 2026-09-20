# Migo

A new Migo application built from zero: a social and discovery platform for dog owners.

## Run locally

```bash
cp .env.example .env
npm install
npm run dev
```

Create a **new Supabase project**, run `supabase/schema.sql` in its SQL Editor, and add its URL and anon key to `.env`. The app intentionally does not contain fallback users, fake messages, fake places, purchases, or subscriptions.

### Required environment variables

- `VITE_SUPABASE_URL`
- `VITE_SUPABASE_ANON_KEY`

Places use the public OpenStreetMap Nominatim service. Location is optional; Abuja, Nigeria is the safe fallback. Map results are not exhaustive.

## Production setup

Deploy as a Vite site to a new Netlify site. Configure the same two environment variables in Netlify. Add an Edge/Server Function before enabling account deletion; authenticated account deletion must use a server-side Supabase admin client and must never expose the service-role key in the browser.

Payments are deliberately not connected. Restore Purchases and Manage Subscription are transparent preparation UI only. Instagram is intentionally unconfigured; the X link is the requested `https://x.com/migoofficals?s=11`.
