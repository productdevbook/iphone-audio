import { dicts, locales, localeNames, localePath, type Locale } from '#shared/i18n.ts'
import { repoUrl } from '#shared/links.ts'

export default function Footer({ locale, path }: { locale: Locale; path: string }) {
  const t = dicts[locale]
  return (
    <footer className="bg-mist px-6 pt-4 pb-8 text-[12px] leading-[1.33] text-gray-mist">
      <div className="mx-auto max-w-[980px]">
        <p className="border-b border-black/10 py-4">{t.footer.note}</p>
        <div className="flex flex-col gap-3 pt-4 sm:flex-row sm:items-center sm:justify-between">
          <p>
            {`${t.footer.made} `}<a href="https://productdevbook.com" className="text-ink/80 hover:underline">productdevbook</a>
            <span className="mx-2 text-black/55">|</span><a href={`${repoUrl}/blob/main/LICENSE`} className="text-ink/80 hover:underline">{t.footer.license}</a>
            <span className="mx-2 text-black/55">|</span><a href={repoUrl} className="text-ink/80 hover:underline">GitHub</a>
            <span className="mx-2 text-black/55">|</span><a href={`${repoUrl}/releases`} className="text-ink/80 hover:underline">{t.footer.releases}</a>
          </p>
          <nav aria-label={t.footer.language} className="flex gap-4">
            {locales.map((l) => (
              <a key={l} href={localePath(l) + path} hrefLang={l} lang={l} aria-current={l === locale ? 'page' : undefined} className={`hover:underline ${l === locale ? 'text-ink' : 'text-ink/62'}`}>
                {localeNames[l]}
              </a>
            ))}
          </nav>
        </div>
      </div>
    </footer>
  )
}
