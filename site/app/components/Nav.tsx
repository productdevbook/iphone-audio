import { dicts, localePath, type Locale } from '#shared/i18n.ts'

export default function Nav({ locale, download }: { locale: Locale; download: string }) {
  const t = dicts[locale]
  const home = localePath(locale)
  return (
    <header className="vibrant sticky top-0 z-50 border-b border-black/10">
      <nav className="mx-auto flex h-[52px] max-w-[1080px] items-center justify-between px-6">
        <a href={home} className="text-[21px] font-semibold tracking-[-0.01em]">iPhone Audio</a>
        <div className="flex items-center gap-4 text-[12px] md:gap-6">
          <a href={`${home}#setup`} className="hidden text-ink/80 hover:text-[#004386] sm:inline">{t.nav.setup}</a>
          <a href={`${home}#troubleshooting`} className="hidden text-ink/80 hover:text-[#004386] sm:inline">{t.nav.troubleshooting}</a>
          <a href={`${home}#support`} className="hidden text-ink/80 hover:text-[#004386] sm:inline">{t.nav.support}</a>
          <a href={`${home}#faq`} className="hidden text-ink/80 hover:text-[#004386] sm:inline">{t.nav.faq}</a>
          <a href={download} className="rounded-full bg-blue px-[11px] py-[4px] text-white hover:bg-[#0074e8]">{t.nav.download}</a>
        </div>
      </nav>
    </header>
  )
}
