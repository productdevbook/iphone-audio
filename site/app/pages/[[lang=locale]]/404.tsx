import { read, useData } from '@hamur/adapter-react'
import { getRelease } from '#server'
import Base from '#app/components/Base.tsx'
import { useLocale } from '#app/useLocale.ts'
import { dicts, localePath } from '#shared/i18n.ts'

export const reads = { release: read(getRelease) }

export default function NotFound() {
  const { release } = useData(reads)
  const locale = useLocale()
  const t = dicts[locale].notFound

  return (
    <Base locale={locale} download={release.download} title={`${t.title} | iPhone Audio`} description={t.text} notFound>
      <main className="flex min-h-[70dvh] flex-col items-center justify-center px-6 py-28 text-center">
        <h1 className="display text-[48px] sm:text-[80px]">{`${t.title}.`}</h1>
        <a href={localePath(locale)} className="mt-8 text-[17px] text-link hover:underline">iPhone Audio ›</a>
      </main>
    </Base>
  )
}
