import type { Dict } from '#shared/i18n.ts'

export default function MacScreen({ menu }: { menu: Dict['menu'] }) {
  return (
    <div className="wallpaper w-full pb-[8%] lg:aspect-[16/9] rounded-[18px] sm:rounded-[28px]" aria-hidden="true">
      <div className="vibrant flex h-[clamp(24px,2.4vw,32px)] items-center justify-end rounded-t-[18px] px-[4%] text-[clamp(11px,1.1vw,14px)] sm:rounded-t-[28px] sm:px-[1.6%] font-medium text-black/85">
        <div className="flex items-center gap-[1.3em]">
          <span className="rounded-[0.35em] bg-black/12 px-[0.4em] py-[0.15em]">
            <svg viewBox="0 0 24 24" className="h-[1.25em]" fill="none" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round"><rect x="8" y="3" width="8" height="18" rx="2.2" /><path d="M4.5 9.5a6 6 0 0 0 0 5M19.5 9.5a6 6 0 0 1 0 5" /></svg>
          </span>
          <span className="size-[0.6em] rounded-full bg-[#ff9f0a]"></span>
          <span className="hidden sm:inline">{menu.date}</span>
        </div>
      </div>

      <div className="vibrant mt-1 mr-[3%] ml-auto w-[30em] max-w-[94%] rounded-[0.8em] p-[0.45em] text-left text-[clamp(12px,1.25vw,15px)] leading-snug text-black/90 shadow-[0_1.5em_4em_rgba(0,0,0,0.35)] ring-1 ring-black/10 sm:mr-[min(12%,8em)]">
        <div className="px-[2em] py-[0.35em] text-black/75">
          <p>{menu.status}</p>
          <p className="mt-[0.3em] text-[0.9em]">{menu.note1}<br />{menu.note2}</p>
        </div>
        <div className="mx-[0.6em] my-[0.35em] h-px bg-black/15"></div>
        <div className="menu-row rounded-[0.35em] bg-[#0a68dd] text-white"><span className="check">✓</span>{menu.play}</div>
        <div className="space-y-[0.7em] px-[2em] py-[0.6em]">
          <div className="flex justify-between">
            <span>{menu.volume}</span>
            <span className="text-black/75 tabular-nums">{menu.percent}</span>
          </div>
          <div className="relative h-[0.4em] rounded-full bg-white/80">
            <div className="h-full w-3/4 rounded-full bg-link"></div>
            <span className="absolute top-1/2 left-3/4 size-[1.15em] -translate-x-1/2 -translate-y-1/2 rounded-full bg-white shadow-sm ring-1 ring-black/20"></span>
          </div>
          <div className="flex items-center gap-[1em]">
            <span>{menu.level}</span>
            <div className="h-[0.7em] flex-1 rounded-[0.2em] bg-white/80">
              <div className="h-full w-3/5 rounded-[0.2em] bg-[#117040]"></div>
            </div>
          </div>
        </div>
        <div className="menu-row">
          {menu.output}
          <svg className="ml-auto size-[1em]" viewBox="0 0 16 16" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round"><path d="m6 3 5 5-5 5" /></svg>
        </div>
        <div className="mx-[0.6em] my-[0.35em] h-px bg-black/15"></div>
        <div className="menu-row"><span className="check">✓</span>{menu.setup}</div>
        <div className="menu-row"><span className="check">✓</span>{menu.login}</div>
        <div className="menu-row">
          {menu.quit}
          <span className="ml-auto flex items-center text-black/75">
            <svg className="size-[1em]" viewBox="0 0 20 20" fill="none" stroke="currentColor" strokeWidth="1.6">
              <title>⌘</title>
              <path d="M8 5a3 3 0 1 0-3 3h10a3 3 0 1 0-3-3v10a3 3 0 1 0 3-3H5a3 3 0 1 0 3 3Z" />
            </svg>Q
          </span>
        </div>
      </div>
    </div>
  )
}
