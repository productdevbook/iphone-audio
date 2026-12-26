import { defineConfig } from 'hamur'
import image from '@hamur/image'
import tailwind from '@hamur/tailwind'
import sitemap from './modules/sitemap.ts'
import { locales, localePath } from './shared/i18n.ts'
import { site } from './shared/links.ts'

export default defineConfig(() => ({
  framework: 'react',
  preset: 'static',
  site: { url: site, indexable: true, headDefaults: false },
  app: { hydrate: 'islands', trailingSlash: 'always' },
  prerender: {
    format: 'preserve',
    crawl: false,
    errorPages: [],
    failOnError: true,
    routes: locales.flatMap((locale) => {
      const home = localePath(locale)
      return [home, home + 'thanks/', home + '404/']
    }),
  },
  hooks: {
    // Hamur drops all language alternates if it sees noindex while merging the head.
    'prerender:page'(page) {
      if (page.path.endsWith('/thanks/') && typeof page.body === 'string') {
        page.body = page.body.replace('</head>', '<meta name="robots" content="noindex"></head>')
      }
    },
  },
  use: [
    tailwind(),
    sitemap(),
    image({ dir: '../assets', widths: [128, 200, 256, 400], quality: 80 }),
  ],
}))
