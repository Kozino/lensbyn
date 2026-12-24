/* ============================================================================
   LENS BY N — SITE CONFIGURATION
   ----------------------------------------------------------------------------
   This is the only file you need to edit to connect the site to Supabase.
   Everything else is handled by the admin page.

   Get these two values from your Supabase project:
     supabase.com → your project → Project Settings → API
       • Project URL          → paste into supabaseUrl
       • anon / public key    → paste into supabaseAnonKey

   Leave them empty and the site still works — it just shows the photographs
   that ship with it, and the admin page will tell you to fill them in.
   ============================================================================ */
window.LENS = {
  supabaseUrl: 'https://pucbmaatcvqrgzmtvswl.supabase.co',
  supabaseAnonKey: 'sb_publishable_cOGGG7Dk37CF8sxWmF3Zyw_MK4vkxAf',
  bucket: 'work',

  /* Contact — used by the booking form and every "Book" button */
  whatsapp: '2349120779585',

  /* Social — set a label and url; leave url empty to hide it */
  socials: [
    { label: 'TikTok', handle: '@lens.by.n', url: 'https://www.tiktok.com/@lens.by.n' },
    { label: 'Instagram', handle: '@nonyes_magiclensandco', url: 'https://www.instagram.com/nonyes_magiclensandco/' }
  ]
};
