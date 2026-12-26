import { locales, type Locale } from '#shared/i18n.ts'

export function match(lang: string): lang is Locale {
  return lang !== 'en' && locales.some((locale) => locale === lang)
}
