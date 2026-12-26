import { useHead } from '@hamur/adapter-react'
import type { ReactNode } from 'react'
import { locales, localePath, type Locale } from '#shared/i18n.ts'
import { site } from '#shared/links.ts'
import Nav from './Nav.tsx'
import Footer from './Footer.tsx'
import '../styles/global.css'

interface Props {
  locale: Locale
  title: string
  description: string
  download: string
  path?: string
  notFound?: boolean
  children: ReactNode
}

const ogLocale = { en: 'en_US', tr: 'tr_TR', de: 'de_DE' }
const ogImage = site + '/og.jpg'

export default function Base({ locale, title, description, download, path = '', notFound, children }: Props) {
  const home = site + localePath(locale)
  const canonical = home + path
  useHead({
    title,
    htmlAttrs: { lang: locale },
    bodyAttrs: { class: 'min-h-dvh' },
    meta: [
      { name: 'viewport', content: 'width=device-width, initial-scale=1' },
      { name: 'description', content: description },
      { name: 'theme-color', content: '#ffffff' },
      { name: 'apple-mobile-web-app-title', content: 'iPhone Audio' },
      ...(notFound ? [{ name: 'robots', content: 'noindex' }] : [
        { property: 'og:type', content: 'website' },
        { property: 'og:title', content: title },
        { property: 'og:description', content: description },
        { property: 'og:url', content: canonical },
        { property: 'og:site_name', content: 'iPhone Audio' },
        { property: 'og:locale', content: ogLocale[locale] },
        ...locales.filter((l) => l !== locale).map((l) => ({
          key: 'og:locale:' + l, property: 'og:locale:alternate', content: ogLocale[l],
        })),
        { property: 'og:image', content: ogImage },
        { property: 'og:image:width', content: '1280' },
        { property: 'og:image:height', content: '640' },
        { property: 'og:image:alt', content: 'iPhone Audio' },
        { name: 'twitter:card', content: 'summary_large_image' },
        { name: 'twitter:title', content: title },
        { name: 'twitter:description', content: description },
        { name: 'twitter:image', content: ogImage },
      ]),
    ],
    link: [
      { rel: 'icon', href: '/favicon.png', type: 'image/png' },
      { rel: 'apple-touch-icon', href: '/apple-touch-icon.png' },
      ...(notFound ? [] : [
        { rel: 'canonical', href: canonical },
        ...locales.map((l) => ({ rel: 'alternate', hreflang: l, href: site + localePath(l) + path })),
        { rel: 'alternate', hreflang: 'x-default', href: site + '/' + path },
      ]),
    ],
    jsonLd: notFound ? undefined : {
      '@context': 'https://schema.org',
      '@type': 'SoftwareApplication',
      name: 'iPhone Audio',
      description,
      url: home,
      image: ogImage,
      applicationCategory: 'UtilitiesApplication',
      operatingSystem: 'macOS 13 or later',
      processorRequirements: 'Apple silicon',
      inLanguage: locale,
      license: 'https://opensource.org/licenses/MIT',
      isAccessibleForFree: true,
      author: { '@type': 'Organization', name: 'productdevbook', url: 'https://productdevbook.com' },
      offers: { '@type': 'Offer', price: '0', priceCurrency: 'USD' },
    },
  })

  return (
    <>
      <Nav locale={locale} download={download} />
      {children}
      <Footer locale={locale} path={path} />
    </>
  )
}
