# Lens by N — website + studio

A portfolio site for Nonyelum, plus an admin page where she can upload her own
photographs and videos. No code editing after setup.

```
index.html      the public site
admin.html      the studio — upload, edit, reorder, hide
config.js       the only file you edit (two Supabase values)
supabase/
  schema.sql    run once in the Supabase SQL editor
photos/         her 10 real TikTok photographs, bundled as a fallback
```

---

## Why there is no Render backend

Supabase already provides the database, the file storage and the login. The
admin page talks to it directly from the browser using Nonyelum's logged-in
session, and row-level security makes sure only she can write. A second service
on Render would have nothing to do — it would be one more thing to deploy,
monitor and pay for.

**Where Render would earn its place:** if you later want server-side image
processing — WebP conversion, multiple responsive sizes, video transcoding —
that is real work a browser should not do. At that point a small Render service
sits between the admin page and Supabase Storage. The upload path in
`admin.html` is isolated in one function (`handleFiles`), so it is a clean swap.

For now: **Netlify + Supabase.** Two services, no server to keep alive.

---

## One-time setup

### 1. Create the Supabase project

Go to [supabase.com](https://supabase.com) → **New project**. Pick a strong
database password and save it somewhere — you will not need it again, but you
cannot retrieve it.

### 2. Create the tables

In your project: **SQL Editor** → **New query** → paste everything in
`supabase/schema.sql` → **Run**.

This creates the `media` table, the `settings` table, a public `work` storage
bucket, and the security policies.

### 3. Create Nonyelum's login

**Authentication** → **Users** → **Add user** → **Create new user**.

- Email: her address
- Password: something she will remember
- Tick **Auto Confirm User**

This is the only account that can upload. Anyone else who signs up cannot write
anything — the policies only allow `authenticated` users, and you will not be
enabling public sign-up.

### 4. Connect the site

**Project Settings** → **API**. Copy two values into `config.js`:

```js
supabaseUrl: 'https://abcdefgh.supabase.co',
supabaseAnonKey: 'eyJhbGciOiJIUzI1NiIs...',
```

That is the whole setup. Leave both empty and the site still works — it shows
the ten bundled photographs and the admin page tells you to fill them in.

### 5. Deploy to Netlify

1. [app.netlify.com/drop](https://app.netlify.com/drop)
2. Drag the whole folder onto the page
3. You get a live URL in seconds

Keep the folder structure intact — `config.js` and `photos/` must sit next to
`index.html`.

To update the site later, drag the folder again, or connect the folder to a Git
repository for automatic deploys.

---

## How she uses the studio

Go to `yoursite.netlify.app/admin.html` and sign in.

**Upload** — drag files onto the box, or tap it. Photographs are resized to
2000px and re-compressed in the browser before upload, so a 6 MB phone photo
becomes about 400 KB with no visible loss. Videos get an automatic poster frame
so the site shows a still until someone taps play.

**Library** — every item on the site. Rename it, add a caption, paste a TikTok
or Instagram link, move it up or down, switch it off without deleting it, or
delete it for good.

**Hero pair** — the big picture at the top with the drag-to-compare slider.
Upload the raw shot and the finished edit. Until she does, the site shows a
bundled photograph with a filter applied to the left half, which demonstrates
the effect but is not a genuine before/after.

Changes appear on the live site immediately — there is no publish step.

---

## Things worth knowing

**Video size.** Supabase's free tier allows uploads up to 50 MB per file. The
studio caps it at 40 MB to leave headroom. Phone clips over that should be
trimmed first — anything under 20 seconds is usually fine.

**Storage.** The free tier includes 1 GB. At roughly 400 KB per photograph that
is about 2,500 images, or a few dozen short videos. Watch the usage bar in
Supabase → Storage.

**The TikTok players need the internet.** Her posted videos stream from
TikTok's servers, so they work on the live site but not inside a sandboxed
preview pane. Videos she uploads directly are served from Supabase and play
anywhere.

**Client permission.** She owns the photographs she shoots, so her own portfolio
images are hers to publish. For a client's portrait, a quick word before it goes
on a public site is worth it — most people are delighted, and it avoids an
awkward conversation later.

---

## The logo

Her logo arrived as a single square image — a brand board: a circular emblem,
the wordmark, a rule and tagline, with a photographic texture filling the lower
right. Because it is a composite rather than a clean mark, it was taken apart:

```
assets/mark.png            the emblem, background removed  (nav + footer)
assets/mark-on-white.png   the emblem as cropped          (master, for regenerating)
assets/favicon-32.png      browser tab icon
assets/apple-touch-icon.png  phone home-screen icon
assets/brand-board.png     the whole board, as supplied    (footer)
```

The emblem is black line art, so the white was turned into transparency by
inverting the luminance into an alpha channel. That is why it sits cleanly on
the cream nav and, inverted to white, on the burgundy footer — contrast is
12.7:1 and 13.5:1 respectively.

If she supplies a proper vector or transparent PNG later, replace
`assets/mark.png` and the two favicons and nothing else changes.

The brand board is shown framed in the footer. If it does not suit, delete the
`<figure class="foot-board">` block from `index.html` — the emblem carries the
brand on its own.

---

## Design notes

The site is built as a fixed art-directed palette rather than a theme, so the
photographs always sit in the same context: warm cream paper, deep burgundy,
a brass hairline, and a film-grain overlay.

- **Marcellus** for display type, **Figtree** for body, **JetBrains Mono** for labels
- A vertical rail on wide screens with a scroll-progress line
- Numbered frames (`01`, `02`…) like a magazine contents page
- A horizontal snap-scroll film strip for video, on a near-black ground
- Everything animates on scroll, and all motion respects
  `prefers-reduced-motion`

To change the palette, edit the `:root` variables at the top of `index.html`.
Nothing else needs touching.
