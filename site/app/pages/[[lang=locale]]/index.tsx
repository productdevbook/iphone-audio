import { read, useData } from '@hamur/adapter-react'
import { getRelease } from '#server'
import Base from '#app/components/Base.tsx'
import { useLocale } from '#app/useLocale.ts'
import { Img } from '@hamur/image/react'
import MacScreen from '#app/components/MacScreen.tsx'
import { dicts } from '#shared/i18n.ts'
import { checkoutUrl as checkout, repoUrl } from '#shared/links.ts'

export const reads = { release: read(getRelease) }

export default function Home() {
  const { release } = useData(reads)
  const locale = useLocale()
  const t = dicts[locale]
  const checkoutUrl = `${checkout}?locale=${locale}`

  return (
    <Base locale={locale} download={release.download} title={t.meta.title} description={t.meta.description}>
      <main id="overview">
        <section className="bg-black px-4 pt-20 pb-16 text-center text-white sm:pt-28 sm:pb-24">
          <div>
            <h1 className="text-[21px] font-semibold tracking-[-0.01em] text-white/90 sm:text-[28px]">{t.hero.name}</h1>
            <p className="display mx-auto mt-2 max-w-4xl text-[48px] sm:text-[80px] md:text-[96px]">{t.hero.title}</p>
            <a href={release.download} className="mt-9 inline-block rounded-full bg-blue px-[22px] py-[11px] text-[17px] text-white transition hover:bg-[#0074e8]">{t.hero.cta}</a>
            <p className="mt-6 text-[14px] text-white/55">
              {release.version ? `${t.hero.version} ${release.version}. ${t.hero.meta}` : t.hero.meta}
            </p>
          </div>
          <div className="mx-auto mt-14 max-w-[1200px] sm:mt-20">
            <MacScreen menu={t.menu} />
          </div>
        </section>

        <section className="px-6 py-28 sm:py-40">
          <p className="mx-auto max-w-[980px] text-[28px] leading-[1.14] font-semibold tracking-[-0.015em] text-gray sm:text-[40px] md:text-[48px] [&_strong]:font-semibold [&_strong]:text-ink" dangerouslySetInnerHTML={{ __html: t.intro }} />
        </section>

        <section className="bg-mist px-4 py-28 sm:py-36">
          <div className="mx-auto max-w-[1080px]">
            <h2 className="display px-2 text-[40px] sm:text-[64px]" dangerouslySetInnerHTML={{ __html: t.specs.title }} />
            <div className="mt-14 grid gap-5 sm:grid-cols-2">
              {t.specs.items.map((s) => (
                <div key={s.unit} className="rounded-[28px] bg-white p-8 md:p-12">
                  <p className="display text-[96px] leading-none sm:text-[128px]">{s.big}</p>
                  <p className="mt-2 text-[24px] font-semibold tracking-[-0.01em]">{s.unit}</p>
                  <p className="mt-4 max-w-sm text-[17px] text-gray">{s.text}</p>
                </div>
              ))}
              <div className="flex flex-col justify-between gap-10 rounded-[28px] bg-white p-8 sm:col-span-2 md:flex-row md:items-center md:p-12">
                <div className="max-w-md">
                  <h3 className="display text-[32px] sm:text-[40px]">{t.specs.follow.title}</h3>
                  <p className="mt-4 text-[17px] text-gray">{t.specs.follow.text}</p>
                </div>
                <div className="w-full max-w-[340px] rounded-[18px] bg-mist p-3 text-[15px]" aria-hidden="true">
                  <div className="flex items-center gap-3 rounded-[12px] px-3 py-2.5 text-gray-mist"><span className="w-4"></span>{t.specs.follow.default}</div>
                  <div className="flex items-center gap-3 rounded-[12px] bg-white px-3 py-2.5 shadow-sm"><span className="w-4 text-blue">✓</span><span className="font-medium">AirPods Pro</span></div>
                  <div className="flex items-center gap-3 rounded-[12px] px-3 py-2.5 text-gray-mist"><span className="w-4"></span>Studio Display</div>
                </div>
              </div>
              <div className="flex flex-col justify-between gap-10 rounded-[28px] bg-black p-8 text-white sm:col-span-2 md:flex-row md:items-center md:p-12">
                <div className="max-w-md">
                  <h3 className="display text-[32px] sm:text-[40px]">{t.specs.trust.title}</h3>
                  <p className="mt-4 text-[17px] text-white/60">{t.specs.trust.text}</p>
                  <a href={repoUrl} className="mt-6 inline-block text-[17px] text-link-dark hover:underline">GitHub ›</a>
                </div>
                <Img src="/icon-1024.png" alt="" width={200} height={200} format="webp" className="size-36 rounded-[22.5%] sm:size-48" />
              </div>
            </div>
          </div>
        </section>

        <section className="bg-black px-6 py-32 text-center text-white sm:py-44">
          <div className="mx-auto max-w-3xl">
            <span className="mx-auto block size-10 rounded-full bg-[#ff9f0a] shadow-[0_0_80px_20px_rgba(255,159,10,0.35)]"></span>
            <h2 className="display mt-14 text-[40px] sm:text-[64px]">{t.mic.title}</h2>
            <p className="mx-auto mt-6 max-w-2xl text-[19px] leading-[1.42] text-white/60 sm:text-[21px]">{t.mic.text}</p>
            <p className="mt-8 text-[14px] text-white/50">{t.mic.tip}</p>
          </div>
        </section>

        <section id="setup" className="scroll-mt-14 px-6 pt-28 sm:pt-40">
          <div className="mx-auto max-w-[1080px]">
            <h2 className="display text-[40px] sm:text-[64px]">{t.setup.title}</h2>
            <ol className="mt-16 grid gap-x-10 gap-y-12 sm:grid-cols-2 lg:grid-cols-4">
              {t.setup.steps.map((s, i) => (
                <li key={s.title} className="border-t border-black/15 pt-6">
                  <span className="text-[14px] font-semibold text-gray">{`0${i + 1}`}</span>
                  <p className="mt-3 text-[19px] leading-[1.4] text-gray"><strong className="font-semibold text-ink">{s.title}</strong>{` ${s.text}`}</p>
                </li>
              ))}
            </ol>
          </div>
        </section>

        <section id="troubleshooting" className="scroll-mt-14 px-6 py-28 sm:py-40">
          <div className="mx-auto max-w-[1080px]">
            <h2 className="display text-[clamp(30px,8.5vw,64px)]">{t.troubleshooting.title}</h2>
            <dl className="mt-14 grid gap-x-10 gap-y-12 sm:grid-cols-2">
              {t.troubleshooting.items.map(({ q, a }) => (
                <div key={q} className="border-t border-black/15 pt-6">
                  <dt className="text-[21px] font-semibold tracking-[-0.01em] sm:text-[24px]">{q}</dt>
                  <dd className="mt-3 text-[17px] text-gray sm:text-[19px]">{a}</dd>
                </div>
              ))}
            </dl>
          </div>
        </section>

        <section id="support" className="relative scroll-mt-14 bg-mist px-6 py-28 text-center sm:py-36">
          <span id="pricing" className="absolute top-0 scroll-mt-14"></span>
          <h2 className="display text-[40px] sm:text-[64px]">{t.support.title}</h2>
          <p className="mx-auto mt-6 max-w-xl text-[19px] text-gray-mist sm:text-[21px]">{t.support.text}</p>
          <p className="mt-6 text-[17px]">{t.support.price}</p>
          <a href={checkoutUrl} className="mt-6 inline-block rounded-full px-[22px] py-[11px] text-[17px] text-link ring-1 ring-link transition hover:bg-white">{t.support.cta}</a>
        </section>

        <section id="faq" className="scroll-mt-12 px-6 py-28 sm:py-40">
          <div className="mx-auto max-w-[980px]">
            <h2 className="display text-[40px] sm:text-[64px]">{t.faq.title}</h2>
            <div className="mt-14 border-b border-black/15">
              {t.faq.items.map((f) => (
                <details key={f.q} className="border-t border-black/15">
                  <summary className="flex cursor-pointer list-none items-center justify-between gap-6 py-6 text-[21px] font-semibold tracking-[-0.01em] sm:text-[24px]">
                    {f.q}
                    <svg className="chev size-5 shrink-0 text-gray transition-transform duration-300" viewBox="0 0 20 20" fill="none" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true"><path d="m5 8 5 5 5-5" /></svg>
                  </summary>
                  <p className="max-w-3xl pb-7 text-[17px] text-gray sm:text-[19px]">{f.a}</p>
                </details>
              ))}
            </div>
          </div>
        </section>

        <section id="download" className="scroll-mt-12 bg-mist px-6 py-28 text-center sm:py-36">
          <div>
            <Img src="/icon-1024.png" alt="" width={128} height={128} format="webp" className="mx-auto size-28 rounded-[22.5%] shadow-[0_24px_48px_-16px_rgba(0,0,0,0.35)]" />
            <h2 className="display mt-10 text-[40px] sm:text-[56px]">{t.cta.title}</h2>
            <p className="mt-3 text-[19px] text-gray-mist sm:text-[21px]">{t.cta.text}</p>
            <a href={release.download} className="mt-9 inline-block rounded-full bg-blue px-[22px] py-[11px] text-[17px] text-white transition hover:bg-[#0074e8]">{t.hero.cta}</a>
          </div>
        </section>
      </main>
    </Base>
  )
}
