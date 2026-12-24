# Hosting Lens by N

Two services, about twenty minutes total. Nothing to install on your computer.

| Service | Does what | Cost |
|---|---|---|
| **Supabase** | database, file storage, her login | free tier is plenty |
| **Netlify** | serves the website files | free tier is plenty |

---

## Part 1 — Supabase (15 minutes)

### 1. Create the project

Go to **[supabase.com](https://supabase.com)** → sign up → **New project**.

- **Name:** `lens-by-n`
- **Database password:** let it generate one, then **copy it somewhere safe**. You will not need it again, but it cannot be retrieved later.
- **Region:** pick **West EU (London)** — closest to Nigeria.
- **Plan:** Free.

Wait about two minutes while it provisions.

### 2. Create the tables

Left sidebar → **SQL Editor** → **New query**.

Open `supabase/schema.sql` from this folder, copy everything, paste it in, press **Run**.

You should see *"Success. No rows returned"*. That created:

- the `media` table (every photo and video)
- the `settings` table (the hero before/after pair)
- a public `work` storage bucket
- the security rules that let anyone *see* her work but only *her* upload it

### 3. Create her login

Left sidebar → **Authentication** → **Users** → **Add user** → **Create new user**.

- **Email:** her address
- **Password:** something she will remember
- **Tick "Auto Confirm User"** ← do not skip this

This is the only account that can upload. Public sign-up stays off, so nobody else can create one.

### 4. Copy two values

Left sidebar → **Project Settings** (the gear) → **API**.

Copy these into `config.js`:

| Supabase label | Goes into |
|---|---|
| **Project URL** | `supabaseUrl` |
| **Project API keys → `anon` `public`** | `supabaseAnonKey` |

```js
supabaseUrl: 'https://abcdefghij.supabase.co',
supabaseAnonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...',
```

> The `anon` key is **safe to publish** — it is in the page source by design. The security comes from the row-level policies in `schema.sql`, not from hiding the key. Never paste the `service_role` key here; that one bypasses every rule.

Save `config.js`. The site will not work until this is done.

---

## Part 2 — Netlify (5 minutes)

### Option A — drag and drop (fastest)

1. Go to **[app.netlify.com/drop](https://app.netlify.com/drop)**
2. Sign up with GitHub, GitLab, Bitbucket, or just an email
3. **Drag the whole project folder** onto the page — the folder itself, not the files inside it
4. Wait about thirty seconds. You get a live URL like `random-name-1234.netlify.app`

That is the site. It is live and it has HTTPS automatically.

### Option B — from Git (better if you will update often)

1. Create a repository on GitHub and push this folder to it
2. Netlify → **Add new site** → **Import an existing project**
3. Pick the repository → **Deploy**
4. From then on, every push updates the site automatically

Choose this if you are comfortable with Git. Otherwise Option A is fine — you can drag again later.

---

## Part 3 — Test it (2 minutes)

1. Open your Netlify URL. You should see the site with her ten photographs.
2. Add `/admin.html` to the URL — or just `/admin`, which the `netlify.toml` redirect handles.
3. Sign in with the email and password from step 3.
4. **Upload** tab → drag in one photo → wait for it to say **Live**.
5. Go back to the site and reload. The photo is there.

If all five work, you are done.

---

## Updating the site later

**Text, prices, links** — edit `config.js` or the HTML, then drag the folder onto Netlify again. There is a **Deploys** tab in your site dashboard with a drop zone at the top.

**Her photographs and videos** — she does this herself through `/admin.html`. No deploy needed; changes appear instantly.

---

## Custom domain (optional)

In Netlify: **Site configuration** → **Domain management** → **Add a domain**.

Buy the domain wherever you like (Namecheap, GoDaddy, Cloudflare, a Nigerian registrar). Netlify will show you which DNS records to add. Once they propagate — usually under an hour — HTTPS is issued automatically.

Something like `lensbyn.com` or `lensbyn.ng`.

---

## If something breaks

| Symptom | Cause | Fix |
|---|---|---|
| Site shows the ten bundled photos, but her uploads never appear | `config.js` still empty | paste the Supabase URL and anon key, redeploy |
| "Supabase is not configured" on the admin page | same as above | same fix |
| "That email and password do not match" | user not created, or not auto-confirmed | Authentication → Users → check the user exists and shows **Confirmed** |
| Login works, but upload fails | `schema.sql` did not run fully | re-run it in the SQL Editor |
| Photos upload but show broken on the site | storage policies missing | re-run `schema.sql` |
| TikTok videos do not play | embeds need the live internet | normal in a sandboxed preview; works on the deployed site |
| Fonts look wrong | Google Fonts blocked | check the browser console; usually a network issue, not the site |

**The one mistake that costs the most time:** uploading the *contents* of the folder instead of the folder itself. The paths in the site are relative, so `config.js`, `assets/` and `photos/` must sit next to `index.html`. If the site loads but every image is broken, that is almost certainly it.

---

## What is already configured for you

`netlify.toml` sets:

- `/admin` as a shortcut to `/admin.html`
- `X-Content-Type-Options`, `X-Frame-Options`, `Referrer-Policy`, `Permissions-Policy`
- long cache lifetimes for `assets/` (the logo and icons never change)
- short cache for `photos/` (they change when she uploads)

`robots.txt` keeps the admin page out of search results.

Both are picked up automatically by Netlify. You do not need to do anything with them.
