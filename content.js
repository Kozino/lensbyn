/* ============================================================================
   LENS BY N — DEFAULT CONTENT (shared by index.html and admin.html)
   ----------------------------------------------------------------------------
   These are the words the site starts with. Nonyelum changes them from the
   studio (admin.html) and her version is stored in Supabase, so there is no
   need to edit this file by hand.
   ============================================================================ */
(function () {
  const CFG = window.LENS || {};
  const TT = 'https://www.tiktok.com/@lens.by.n/video/';

  const DEFAULTS = {
    hero: {
      eyebrow: 'Photographer, videographer & editor · Awka',
      title: 'Light, held\nstill.',
      lede: 'Nonyelum photographs and films your moment, then finishes it by hand — the person who saw it is the one who perfects it.',
      stats: [
        { k: 'Based in', v: 'Awka' },
        { k: 'Shoots', v: 'Photo & video' },
        { k: 'Booking', v: 'Open' }
      ]
    },
    marquee: { words: ['Portraits', 'Weddings', 'Videography', 'Fashion', 'Events', 'Photo editing', 'Awka, Anambra'] },
    work: { eyebrow: 'Selected work', title: 'Recent frames' },
    film: {
      eyebrow: 'Videography',
      title: 'Moments that move',
      text: 'Not everything fits in one frame. Nonyelum films events, reels and behind-the-scenes clips too.'
    },
    services: {
      eyebrow: 'Services',
      title: 'Three ways to work together',
      items: [
        { title: 'Photography', image: 'site:photos/work-05.jpg',
          text: 'A session planned around you — the outfit, the light, the final pose.',
          points: ['Portraits & birthdays', 'Weddings & events', 'Fashion & products'] },
        { title: 'Videography', image: 'site:photos/work-07.jpg',
          text: 'Your day or your brand on film, shot and cut so it is ready to post.',
          points: ['Event & wedding films', 'Reels & TikTok clips', 'Behind-the-scenes videos'] },
        { title: 'Photo editing', image: 'site:photos/work-02.jpg',
          text: 'Already have the pictures? Send them over and have them properly finished.',
          points: ['Skin & portrait retouching', 'Colour & light correction', 'Background clean-up'] }
      ]
    },
    /* Hidden on the site until some text is written in the studio */
    about: { eyebrow: 'About', title: 'Meet Nonyelum', text: '', image: '' },
    booking: {
      eyebrow: 'Booking',
      title: 'Tell Nonyelum\nwhat you have\nin mind',
      text: 'Send a message here and it goes straight to her inbox. If you prefer to chat, WhatsApp works too.'
    },
    footer: { line: 'Photography, videography and editing in Awka, Anambra.' },
    contact: { whatsapp: CFG.whatsapp || '2349120779585', phone: '', email: '', location: 'Awka, Anambra, Nigeria' },
    socials: (CFG.socials || []).map(s => ({ label: s.label || '', handle: s.handle || '', url: s.url || '' }))
  };

  /* The work that ships with the site. "site:" means a file in this folder. */
  const STARTER = [
    ['7721208643466693908', '05', 'Na beg I dey beg una, abeg book me for your shoots'],
    ['7720186375210929428', '02', 'Active for bookings my loves'],
    ['7711266972968684801', '08', 'Main character energy'],
    ['7711261678352190740', '07', 'To book your shoot'],
    ['7710895837848620308', '04', 'My client are the prettiest fr'],
    ['7710893865900789012', '01', 'Everybody say yellow'],
    ['7704951990450736390', '09', 'Life is too short for blurry memories'],
    ['7703480845025217812', '06', "We're just a DM away"],
    ['7701501907042356500', '10', 'My first voice over'],
    ['7698300508242513173', '03', 'A little BTS at LENS BY']
  ].map(([id, n, title]) => ({ title, post: TT + id, image: 'site:photos/work-' + n + '.jpg' }));

  const clone = v => JSON.parse(JSON.stringify(v));

  /* Her saved text over the defaults, one section at a time */
  function merge(saved) {
    const out = clone(DEFAULTS);
    Object.keys(out).forEach(k => {
      const s = saved && saved[k];
      if (s == null) return;
      if (Array.isArray(out[k])) { if (Array.isArray(s)) out[k] = clone(s); }
      else if (typeof s === 'object') Object.assign(out[k], clone(s));
    });
    return out;
  }

  /* 0912 077 9585, +234 912 077 9585 and 234912... all become 234912... */
  function phoneDigits(raw) {
    let d = String(raw || '').replace(/\D/g, '');
    if (/^\s*\+/.test(String(raw || ''))) return d;
    if (d.startsWith('00')) return d.slice(2);
    if (d.length === 11 && d[0] === '0') return '234' + d.slice(1);
    return d;
  }

  /* Only http(s) links are ever put on the page */
  function safeUrl(u) {
    u = String(u || '').trim();
    if (!u) return '';
    if (!/^[a-z][a-z0-9+.-]*:/i.test(u)) u = 'https://' + u.replace(/^\/+/, '');
    try { const x = new URL(u); return /^https?:$/.test(x.protocol) ? x.href : ''; } catch { return ''; }
  }

  function tiktokId(u) {
    const m = String(u || '').match(/tiktok\.com\/(?:.*\/)?(?:video|photo|v1|v|embed|v2)\/(\d{8,})/i);
    return m ? m[1] : '';
  }

  window.LENS_CONTENT = { DEFAULTS, STARTER, merge, clone, phoneDigits, safeUrl, tiktokId };
})();
