# Lens by N — how to update the site

Everything you change lives in one block near the bottom of `index.html`,
between the lines that say `EDIT HERE` and `END OF EDITS`.
You do not need to touch anything else.

---

## What is already in there

The site is running on **her real work, pulled from her TikTok** (`@lens.by.n`):

- **10 photographs** in the gallery — the cover frame of each of her posts,
  saved in the `photos/` folder as `work-01.jpg` … `work-10.jpg`
- **10 videos** — her actual TikTok posts, playing through TikTok's own player
- **The big picture at the top** — `work-02.jpg`, with a filter applied to the
  left half to show what editing does

Her WhatsApp number `09120779585` matches what is in her TikTok bio, and her
Instagram `@nonyes_magiclensandco` is linked alongside TikTok.

---

## 1. Swapping a photograph

Drop a new JPG into `photos/` and point the gallery at it:

```js
{ src: 'photos/work-01.jpg', title: 'Everybody say yellow',
  post: 'https://www.tiktok.com/@lens.by.n/video/7710893865900789012' },
```

- `src` — the image file
- `title` — the caption under it
- `post` — where "Watch on TikTok" sends people

Keep images near 1600px on the long edge and under 500 KB each, or the page
gets slow on mobile data.

---

## 2. Adding a video

```js
{ id: '7721208643466693908', poster: 'photos/work-05.jpg',
  title: 'Na beg I dey beg una, abeg book me for your shoots eeh' },
```

- `id` — the number at the end of the TikTok post link
- `poster` — the still shown before she taps play
- `title` — the caption under it

To find the `id`: open the post in the app → **Share** → **Copy link**. The
long number at the end is it.

The video itself stays on TikTok and streams from there, so it always shows
the current version and needs no file hosting.

### Hosting a video yourself instead

If you would rather not depend on TikTok, save the clip and put it in the
folder, then use:

```js
{ src: 'videos/01.mp4', poster: 'photos/work-01.jpg', title: 'Behind the scenes' }
```

MP4 (H.264) plays everywhere. Keep each clip under about 15 MB.

---

## 3. A real before / after pair

Right now the left half of the top picture is the same file with a filter
applied — it demonstrates the effect but is not a genuine raw shot.

When she has a matching pair, point both at real files:

```js
hero: { before: 'photos/before-01.jpg', after: 'photos/after-01.jpg', src: '' },
```

The raw shot should look noticeably flatter and duller. A portrait where the
skin, the background and the colour all change is ideal. This is the most
convincing thing on the page, so it is worth getting right.

---

## 4. Her social links

```js
socials: [
  { label: 'TikTok @lens.by.n', url: 'https://www.tiktok.com/@lens.by.n' },
  { label: 'Instagram @nonyes_magiclensandco', url: 'https://www.instagram.com/nonyes_magiclensandco/' },
  { label: 'Facebook', url: '' },
],
```

Clear a `url` and that link disappears from the site. Add the Facebook link
when you have it.

---

## 5. Two things worth knowing

**The TikTok players need the internet.** They are loaded from TikTok's
servers. They work when the site is live. Inside this chat's preview pane they
will not appear, because that pane is cut off from the network. Open the
downloaded file in a normal browser, or publish the site, and they play.

**Client permission.** She owns the photographs she shoots, so her own
portfolio images are hers to publish. For a client's portrait, a quick word
before it goes on a public site is worth it — most people are delighted, and
it avoids an awkward conversation later.

---

## 6. Putting it online

The site is one HTML file plus the `photos/` folder. Any of these work:

- **Netlify Drop** — drag the folder onto app.netlify.com/drop, get a link in seconds
- **GitHub Pages** — free, needs a GitHub account
- **Any web host** — upload `index.html` and `photos/`

Keep the folder structure as it is. The paths in the file are relative, so
`photos/work-01.jpg` only works if the `photos` folder sits next to
`index.html`.
