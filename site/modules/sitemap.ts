import { defineModule, emitPublicAsset } from 'hamur/kit'
import { localePath, locales } from '../shared/i18n.ts'
import { site } from '../shared/links.ts'

// Keep the two existing sitemap URLs and list only the localized home pages.
export default defineModule({
  meta: { name: 'sitemap' },
  setup() {
    const xml = '<?xml version="1.0" encoding="UTF-8"?>'
    const xmlns = 'http://www.sitemaps.org/schemas/sitemap/0.9'
    const homes = locales.map((locale) => ({ locale, href: site + localePath(locale) }))
    const alternates = homes.map(({ locale, href }) =>
      `<xhtml:link rel="alternate" hreflang="${locale}" href="${href}"/>`
    ).join('')
    const pages = homes.map(({ href }) => `<url><loc>${href}</loc>${alternates}</url>`).join('')

    emitPublicAsset('/sitemap-0.xml',
      `${xml}<urlset xmlns="${xmlns}" xmlns:xhtml="http://www.w3.org/1999/xhtml">${pages}</urlset>`)
    emitPublicAsset('/sitemap-index.xml',
      `${xml}<sitemapindex xmlns="${xmlns}"><sitemap><loc>${site}/sitemap-0.xml</loc></sitemap></sitemapindex>`)
  },
})
