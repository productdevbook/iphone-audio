import { defineConfig } from 'astro/config'
import sitemap from '@astrojs/sitemap'
import tailwindcss from '@tailwindcss/vite'

export default defineConfig({
  site: 'https://iphone-audio.productdevbook.com',
  build: { format: 'preserve' },
  trailingSlash: 'always',
  i18n: {
    defaultLocale: 'en',
    locales: ['en', 'tr', 'de'],
    routing: { prefixDefaultLocale: false },
  },
  integrations: [
    sitemap({
      filter: (page) => !/\/thanks\/?$/.test(page),
      i18n: { defaultLocale: 'en', locales: { en: 'en', tr: 'tr', de: 'de' } },
    }),
  ],
  vite: { plugins: [tailwindcss()] },
})
