import { useRoute } from '@hamur/adapter-react'
import { match } from './params/locale.ts'

export function useLocale() {
  const { lang } = useRoute().params
  return typeof lang === 'string' && match(lang) ? lang : 'en'
}
