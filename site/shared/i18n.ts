export const locales = ['en', 'tr', 'de'] as const
export type Locale = (typeof locales)[number]

export const localeNames: Record<Locale, string> = {
  en: 'English',
  tr: 'Türkçe',
  de: 'Deutsch',
}

export function localePath(locale: Locale, hash = '') {
  return (locale === 'en' ? '/' : `/${locale}/`) + hash
}

const en = {
  meta: {
    title: 'iPhone Audio: Hear your iPhone on your Mac',
    description:
      'A free menu bar app that plays your iPhone’s sound over USB through your headphones or another Mac audio output. Signed with Developer ID and notarized by Apple.',
  },
  notFound: { title: 'Page not found', text: 'This page does not exist.' },
  nav: { setup: 'Setup', troubleshooting: 'Troubleshooting', support: 'Support', faq: 'FAQ', download: 'Download' },
  hero: {
    name: 'iPhone Audio',
    title: 'Hear it on your Mac.',
    cta: 'Download free',
    meta: 'macOS 13 or later. Mac with Apple silicon.',
    version: 'Version',
  },
  menu: {
    date: 'Fri 9:41 AM',
    status: 'iPhone → MacBook Pro Speakers',
    note1: 'No microphone is used. The orange mic icon',
    note2: 'appears because macOS treats iPhone audio as input.',
    play: 'Play iPhone Audio',
    volume: 'iPhone Volume',
    percent: '75%',
    level: 'Input Level',
    output: 'Output',
    setup: 'Open Audio MIDI Setup on Connection',
    login: 'Open at Login',
    quit: 'Quit',
  },
  intro:
    'Your iPhone is in your hand. Your headphones are on your Mac. <strong>Plug in one cable</strong> and everything the iPhone plays comes out of the Mac. <strong>Music, videos, games.</strong> No Bluetooth pairing. <strong>Nothing to install on the phone.</strong>',
  specs: {
    title: 'Small app.<br />Big difference.',
    items: [
      { big: '1', unit: 'cable', text: 'Just charging? Uncheck “Play iPhone Audio” in the menu bar.' },
      { big: '0', unit: 'apps on iPhone', text: 'Your iPhone already sends audio over USB. The Mac just listens.' },
      { big: '0', unit: 'network requests', text: 'No accounts, no analytics. Your sound never leaves your desk.' },
      { big: '1', unit: 'slider', text: 'Adjust the iPhone volume without changing your Mac’s. The meter shows incoming sound even at zero volume.' },
    ],
    follow: {
      title: 'Choose where you listen.',
      text: 'By default, the sound follows your Mac’s output. Choose your headphones in Output and playback stops if they disconnect.',
      default: 'Follow Mac Output',
    },
    trust: { title: 'Signed. Notarized. Open.', text: 'Built with a Developer ID and checked by Apple. Every line of code is on GitHub.' },
  },
  setup: {
    title: 'Set up in a minute.',
    steps: [
      { title: 'Connect.', text: 'Plug your iPhone into your Mac with a USB cable. Unlock it and trust this Mac if asked.' },
      { title: 'Open.', text: 'Open iPhone Audio. It appears in the menu bar.' },
      { title: 'Enable.', text: 'If Audio MIDI Setup opens, click Enable under your iPhone. Allow microphone access when asked.' },
      { title: 'Listen.', text: 'Play anything on your iPhone. Hear it on your Mac.' },
    ],
  },
  mic: {
    title: 'That orange dot is not a microphone.',
    text: 'macOS counts your iPhone’s sound as an input, and it shows the orange indicator for every input. iPhone Audio uses no microphone. That is also the only reason it asks for microphone access.',
    tip: 'Tip: keep Mic Mode on Standard. Voice Isolation makes music sound flat.',
  },
  troubleshooting: {
    title: 'Troubleshooting.',
    items: [
      { q: 'My Mac loses its internet connection.', a: 'Your iPhone can’t use USB for both internet sharing and audio. Connect your Mac to the iPhone’s Personal Hotspot over Wi-Fi before enabling audio.' },
      { q: 'My iPhone doesn’t show up.', a: 'Use a USB cable that carries data. Unlock your iPhone and trust this Mac if asked. In Audio MIDI Setup, click Enable under your iPhone.' },
      { q: 'I can’t hear anything.', a: 'Check Output. If your chosen headphones are missing, reconnect them or choose another output. Turn up iPhone Volume and make sure iPhone Audio has microphone access.' },
      { q: 'Music sounds flat.', a: 'In Control Center on your Mac, set Mic Mode to Standard. Voice Isolation can filter out parts of the music.' },
    ],
  },
  support: {
    title: 'Free for everyone.',
    text: 'Support is optional. If you chip in, you get a download link for the same app through Polar.',
    price: '$4.99 suggested. Give any amount from $2.99.',
    cta: 'Support the project',
  },
  faq: {
    title: 'Questions? Answers.',
    items: [
      { q: 'Which Macs does it run on?', a: 'Macs with Apple silicon (M1 or later) running macOS 13 Ventura or newer.' },
      { q: 'Do I need an app on my iPhone?', a: 'No. Your iPhone already sends audio over USB. The Mac app only needs to pick it up.' },
      { q: 'Why does it ask for microphone access?', a: 'macOS treats the iPhone’s sound as an audio input, and every input needs this permission. No microphone is used.' },
      { q: 'Is it really free?', a: 'Yes. Open source under the MIT license, with no ads, accounts or tracking.' },
    ],
  },
  cta: { title: 'Hear your iPhone on your Mac.', text: 'Free and open source.' },
  thanks: {
    title: 'Thank you.',
    text: 'Your support helps keep iPhone Audio going. Your download is ready.',
    cta: 'Download iPhone Audio',
    later: 'The link is also in the email from Polar and in your Polar account.',
    back: 'Back to iPhone Audio',
  },
  footer: {
    made: 'Made by',
    license: 'MIT License',
    releases: 'Releases',
    language: 'Language',
    note: 'iPhone and Mac are trademarks of Apple Inc. iPhone Audio is an independent project and is not affiliated with Apple.',
  },
}

export type Dict = typeof en

const tr: Dict = {
  meta: {
    title: 'iPhone Audio: iPhone’unuzu Mac’inizde dinleyin',
    description:
      'iPhone’unuzun sesini USB üzerinden Mac’inize bağlı kulaklığa veya seçtiğiniz başka bir ses çıkışına aktaran ücretsiz menü çubuğu uygulaması. Developer ID ile imzalanmış ve Apple tarafından onaylanmıştır.',
  },
  notFound: { title: 'Sayfa bulunamadı', text: 'Böyle bir sayfa yok.' },
  nav: { setup: 'Kurulum', troubleshooting: 'Sorun giderme', support: 'Destek ol', faq: 'SSS', download: 'İndir' },
  hero: {
    name: 'iPhone Audio',
    title: 'Mac’inizde dinleyin.',
    cta: 'Ücretsiz indir',
    meta: 'macOS 13 veya üstü. Apple silicon’lı Mac.',
    version: 'Sürüm',
  },
  menu: {
    date: 'Cum 09:41',
    status: 'iPhone → MacBook Pro Hoparlörleri',
    note1: 'Mikrofon kullanılmaz. Turuncu mikrofon simgesi,',
    note2: 'macOS iPhone sesini giriş saydığı için görünür.',
    play: 'iPhone Sesini Çal',
    volume: 'iPhone Ses Düzeyi',
    percent: '%75',
    level: 'Giriş Düzeyi',
    output: 'Çıkış',
    setup: 'Bağlanınca Audio MIDI Ayarları’nı Aç',
    login: 'Oturum Açıldığında Aç',
    quit: 'Çık',
  },
  intro:
    'iPhone elinizde. Kulaklık Mac’inizde. <strong>Tek bir kablo takın.</strong> iPhone’da çalan her şey Mac’ten gelsin. <strong>Müzik, video, oyun.</strong> Bluetooth eşleştirmesi yok. <strong>Telefona hiçbir şey kurulmaz.</strong>',
  specs: {
    title: 'Küçük uygulama.<br />Büyük fark.',
    items: [
      { big: '1', unit: 'kablo', text: 'Sadece şarj mı edeceksiniz? Menüde “iPhone Sesini Çal” seçeneğini kapatın.' },
      { big: '0', unit: 'iPhone uygulaması', text: 'iPhone sesi zaten USB’den gönderir. Mac sadece dinler.' },
      { big: '0', unit: 'ağ isteği', text: 'Hesap yok, analitik yok. Sesiniz masanızdan çıkmaz.' },
      { big: '1', unit: 'sürgü', text: 'Mac’in sesini değiştirmeden iPhone’un sesini ayarlayın. Sesi kıssanız bile giriş düzeyini görebilirsiniz.' },
    ],
    follow: {
      title: 'Ses çıkışını seçin.',
      text: 'Ses varsayılan olarak Mac’inizin çıkışını izler. Çıkış menüsünden kulaklığınızı seçerseniz bağlantısı kesildiğinde ses durur.',
      default: 'Mac’in Çıkışını Kullan',
    },
    trust: { title: 'İmzalı. Onaylı. Açık.', text: 'Developer ID ile imzalanır, Apple tarafından denetlenir. Kodun her satırı GitHub’da.' },
  },
  setup: {
    title: 'Bir dakikada kurulur.',
    steps: [
      { title: 'Bağlayın.', text: 'iPhone’unuzu USB kablosuyla Mac’e bağlayıp kilidini açın. Sorulursa Güven’e dokunun.' },
      { title: 'Açın.', text: 'iPhone Audio’yu açın. Menü çubuğunda belirir.' },
      { title: 'Etkinleştirin.', text: 'Audio MIDI Ayarları açılırsa iPhone’unuzun altındaki Etkinleştir’e tıklayın. Sorulursa mikrofon erişimine izin verin.' },
      { title: 'Dinleyin.', text: 'iPhone’da ne çalarsanız Mac’te duyun.' },
    ],
  },
  mic: {
    title: 'O turuncu nokta mikrofon değil.',
    text: 'macOS iPhone’unuzun sesini bir giriş sayar ve her giriş için turuncu göstergeyi yakar. iPhone Audio hiçbir mikrofonu kullanmaz. Mikrofon izni istemesinin tek nedeni de budur.',
    tip: 'İpucu: Mikrofon Modu’nu Standart’ta bırakın. Ses Yalıtımı müziği düzleştirir.',
  },
  troubleshooting: {
    title: 'Sorun giderme.',
    items: [
      { q: 'Mac’in internet bağlantısı kesiliyor.', a: 'iPhone aynı anda USB üzerinden hem internet paylaşamaz hem de ses gönderemez. Sesi etkinleştirmeden önce Mac’inizi Wi-Fi üzerinden iPhone’un Kişisel Erişim Noktası’na bağlayın.' },
      { q: 'iPhone’um görünmüyor.', a: 'Veri aktarabilen bir USB kablosu kullanın. iPhone’un kilidini açın. Bu Mac’e güvenmeniz istendiğinde Güven’e dokunun. Audio MIDI Ayarları’nda iPhone’unuzun altındaki Etkinleştir’e tıklayın.' },
      { q: 'Ses gelmiyor.', a: 'Çıkış menüsünü kontrol edin. Seçtiğiniz kulaklık bağlı değilse yeniden bağlayın veya başka bir çıkış seçin. iPhone ses düzeyini artırın ve iPhone Audio’nun mikrofon iznini kontrol edin.' },
      { q: 'Müzik boğuk geliyor.', a: 'Mac’inizde Denetim Merkezi’ni açıp Mikrofon Modu’nu Standart olarak ayarlayın. Ses Yalıtımı müziğin bazı kısımlarını filtreleyebilir.' },
    ],
  },
  support: {
    title: 'Herkese ücretsiz.',
    text: 'Destek olmak isteğe bağlı. Destek olursanız aynı uygulamanın indirme bağlantısını Polar üzerinden alırsınız.',
    price: 'Önerilen tutar 4,99 $. En az 2,99 $ ile destek olabilirsiniz.',
    cta: 'Projeyi destekle',
  },
  faq: {
    title: 'Sorular? Cevaplar.',
    items: [
      { q: 'Hangi Mac’lerde çalışır?', a: 'macOS 13 Ventura veya üstü yüklü, Apple silicon (M1 ve sonrası) Mac’lerde.' },
      { q: 'iPhone’a uygulama kurmam gerekir mi?', a: 'Hayır. iPhone sesi zaten USB üzerinden gönderir. Mac uygulaması yalnızca onu alır.' },
      { q: 'Neden mikrofon izni istiyor?', a: 'macOS iPhone’un sesini bir ses girişi sayar ve her giriş bu izni ister. Hiçbir mikrofon kullanılmaz.' },
      { q: 'Gerçekten ücretsiz mi?', a: 'Evet. MIT lisanslı ve açık kaynaklıdır. Reklam, hesap ya da izleme yoktur.' },
    ],
  },
  cta: { title: 'iPhone’unuzu Mac’inizde dinleyin.', text: 'Ücretsiz ve açık kaynak.' },
  thanks: {
    title: 'Teşekkürler.',
    text: 'Desteğiniz iPhone Audio’nun devam etmesine yardım ediyor. İndirmeniz hazır.',
    cta: 'iPhone Audio’yu indir',
    later: 'Bağlantı Polar’dan gelen e-postada ve Polar hesabınızda da var.',
    back: 'iPhone Audio’ya dön',
  },
  footer: {
    made: 'Yapan',
    license: 'MIT Lisansı',
    releases: 'Sürümler',
    language: 'Dil',
    note: 'iPhone ve Mac, Apple Inc.’in ticari markalarıdır. iPhone Audio bağımsız bir projedir ve Apple ile bağlantılı değildir.',
  },
}

const de: Dict = {
  meta: {
    title: 'iPhone Audio: Dein iPhone auf deinem Mac hören',
    description:
      'Eine kostenlose Menüleisten-App, die den Ton deines iPhone per USB über deine Kopfhörer oder einen anderen Audioausgang am Mac wiedergibt. Mit einer Developer ID signiert und von Apple notarisiert.',
  },
  notFound: { title: 'Seite nicht gefunden', text: 'Diese Seite existiert nicht.' },
  nav: { setup: 'Einrichtung', troubleshooting: 'Fehlerbehebung', support: 'Unterstützen', faq: 'FAQ', download: 'Laden' },
  hero: {
    name: 'iPhone Audio',
    title: 'Hör es auf deinem Mac.',
    cta: 'Kostenlos laden',
    meta: 'macOS 13 oder neuer. Mac mit Apple Chip.',
    version: 'Version',
  },
  menu: {
    date: 'Fr. 09:41',
    status: 'iPhone → MacBook Pro-Lautsprecher',
    note1: 'Das Mikrofon bleibt aus. Das orange Mikrofonsymbol',
    note2: 'erscheint, weil macOS den iPhone-Ton als Eingabe erkennt.',
    play: 'iPhone-Ton wiedergeben',
    volume: 'iPhone-Lautstärke',
    percent: '75 %',
    level: 'Eingangspegel',
    output: 'Ausgabe',
    setup: 'Audio-MIDI-Setup beim Verbinden öffnen',
    login: 'Bei der Anmeldung öffnen',
    quit: 'Beenden',
  },
  intro:
    'Dein iPhone ist in deiner Hand. Deine Kopfhörer hängen am Mac. <strong>Ein Kabel anstecken</strong>, und alles, was das iPhone spielt, kommt aus dem Mac. <strong>Musik, Videos, Spiele.</strong> Kein Bluetooth-Koppeln. <strong>Nichts auf dem iPhone zu installieren.</strong>',
  specs: {
    title: 'Kleine App.<br />Großer Unterschied.',
    items: [
      { big: '1', unit: 'Kabel', text: 'Nur aufladen? Entferne im Menü den Haken bei „iPhone-Ton wiedergeben“.' },
      { big: '0', unit: 'Apps auf dem iPhone', text: 'Dein iPhone sendet Ton schon über USB. Der Mac hört nur zu.' },
      { big: '0', unit: 'Netzwerkanfragen', text: 'Keine Konten, keine Analyse. Dein Ton bleibt auf deinem Schreibtisch.' },
      { big: '1', unit: 'Regler', text: 'Regle den iPhone-Ton unabhängig von der Lautstärke deines Mac. Die Pegelanzeige zeigt das Eingangssignal auch bei 0 %.' },
    ],
    follow: {
      title: 'Du wählst die Ausgabe.',
      text: 'Standardmäßig folgt der Ton der Mac-Ausgabe. Wählst du unter „Ausgabe“ deine Kopfhörer aus, stoppt die Wiedergabe, sobald die Verbindung abbricht.',
      default: 'Mac-Ausgabe verwenden',
    },
    trust: { title: 'Signiert. Notarisiert. Offen.', text: 'Mit Developer ID signiert und von Apple geprüft. Jede Zeile Code liegt auf GitHub.' },
  },
  setup: {
    title: 'In einer Minute eingerichtet.',
    steps: [
      { title: 'Verbinden.', text: 'Verbinde dein iPhone per USB mit dem Mac. Entsperre es und tippe bei Nachfrage auf „Vertrauen“.' },
      { title: 'Öffnen.', text: 'Öffne iPhone Audio. Es erscheint in der Menüleiste.' },
      { title: 'Aktivieren.', text: 'Wenn sich das Audio-MIDI-Setup öffnet, klicke unter deinem iPhone auf „Aktivieren“. Erlaube auf Nachfrage den Mikrofonzugriff.' },
      { title: 'Hören.', text: 'Spiel etwas auf dem iPhone ab. Hör es auf dem Mac.' },
    ],
  },
  mic: {
    title: 'Der orange Punkt ist kein Mikrofon.',
    text: 'macOS zählt den Ton deines iPhone als Eingang und zeigt für jeden Eingang die orange Anzeige. iPhone Audio nutzt kein Mikrofon. Nur deshalb fragt es nach Mikrofonzugriff.',
    tip: 'Tipp: Lass den Mikrofonmodus auf Standard. Sprachisolierung lässt Musik flach klingen.',
  },
  troubleshooting: {
    title: 'Fehlerbehebung.',
    items: [
      { q: 'Mein Mac verliert die Internetverbindung.', a: 'Dein iPhone kann über USB nicht gleichzeitig die Internetverbindung teilen und Ton übertragen. Verbinde deinen Mac zuerst per WLAN mit dem persönlichen Hotspot deines iPhone. Aktiviere dann den Ton.' },
      { q: 'Mein iPhone wird nicht angezeigt.', a: 'Verwende ein USB-Kabel, das Daten überträgt. Entsperre dein iPhone und vertraue diesem Mac, wenn du gefragt wirst. Klicke im Audio-MIDI-Setup unter deinem iPhone auf „Aktivieren“.' },
      { q: 'Ich höre nichts.', a: 'Prüfe die „Ausgabe“. Fehlen die gewählten Kopfhörer, verbinde sie erneut oder wähle eine andere Ausgabe. Erhöhe die iPhone-Lautstärke und prüfe, ob iPhone Audio Mikrofonzugriff hat.' },
      { q: 'Die Musik klingt dumpf.', a: 'Stelle im Kontrollzentrum deines Mac den Mikrofonmodus auf „Standard“. Die Sprachisolierung kann Teile der Musik herausfiltern.' },
    ],
  },
  support: {
    title: 'Kostenlos für alle.',
    text: 'Du kannst das Projekt freiwillig unterstützen. Über Polar bekommst du dann einen Downloadlink für dieselbe App.',
    price: 'Wir empfehlen 4,99 $. Beiträge sind ab 2,99 $ möglich.',
    cta: 'Projekt unterstützen',
  },
  faq: {
    title: 'Fragen? Antworten.',
    items: [
      { q: 'Auf welchen Macs läuft es?', a: 'Auf Macs mit Apple Chip (M1 oder neuer) ab macOS 13 Ventura.' },
      { q: 'Brauche ich eine App auf dem iPhone?', a: 'Nein. Dein iPhone sendet den Ton bereits über USB. Die Mac-App gibt ihn wieder.' },
      { q: 'Warum fragt sie nach Mikrofonzugriff?', a: 'macOS behandelt den Ton des iPhone als Audioeingang, und jeder Eingang braucht diese Erlaubnis. Es wird kein Mikrofon benutzt.' },
      { q: 'Ist es wirklich kostenlos?', a: 'Ja. Open Source unter MIT-Lizenz, ohne Werbung, Konten oder Tracking.' },
    ],
  },
  cta: { title: 'Hör dein iPhone auf deinem Mac.', text: 'Kostenlos und Open Source.' },
  thanks: {
    title: 'Danke.',
    text: 'Deine Unterstützung hält iPhone Audio am Laufen. Dein Download ist bereit.',
    cta: 'iPhone Audio laden',
    later: 'Der Link steht auch in der E-Mail von Polar und in deinem Polar-Konto.',
    back: 'Zurück zu iPhone Audio',
  },
  footer: {
    made: 'Gemacht von',
    license: 'MIT-Lizenz',
    releases: 'Versionen',
    language: 'Sprache',
    note: 'iPhone und Mac sind Marken der Apple Inc. iPhone Audio ist ein unabhängiges Projekt und steht in keiner Verbindung zu Apple.',
  },
}

export const dicts: Record<Locale, Dict> = { en, tr, de }
