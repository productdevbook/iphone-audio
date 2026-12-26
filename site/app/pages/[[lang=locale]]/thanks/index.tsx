import { read, useData } from '@hamur/adapter-react'
import { getRelease } from '#server'
import Base from '#app/components/Base.tsx'
import { useLocale } from '#app/useLocale.ts'
import { Img } from '@hamur/image/react'
import { dicts, localePath } from '#shared/i18n.ts'

export const reads = { release: read(getRelease) }

export default function Thanks() {
  const { release } = useData(reads)
  const locale = useLocale()
  const t = dicts[locale]

  return (
    <Base locale={locale} download={release.download} title={`${t.thanks.title} | iPhone Audio`} description={t.thanks.text} path="thanks/">
      <main className="flex min-h-[78dvh] items-center justify-center px-6 py-28 text-center">
        <div className="max-w-2xl">
          <Img src="/icon-1024.png" alt="" width={128} height={128} format="webp" loading="eager" className="mx-auto size-28 rounded-[22.5%] shadow-[0_24px_48px_-16px_rgba(0,0,0,0.35)]" />
          <h1 className="display mt-10 text-[48px] sm:text-[80px]">{t.thanks.title}</h1>
          <p className="mt-4 text-[19px] text-gray sm:text-[21px]">{t.thanks.text}</p>
          <a href={release.download} className="mt-10 inline-block rounded-full bg-blue px-[22px] py-[11px] text-[17px] text-white transition hover:bg-[#0074e8]">
            {release.version ? `${t.thanks.cta} ${release.version}` : t.thanks.cta}
          </a>
          <p className="mt-6 text-[14px] text-gray">{t.thanks.later}</p>
          <a href={localePath(locale)} className="mt-8 inline-block text-[17px] text-link hover:underline">{`${t.thanks.back} ›`}</a>
        </div>
      </main>
    </Base>
  )
}
