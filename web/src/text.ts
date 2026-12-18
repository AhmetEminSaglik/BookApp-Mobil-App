export type Lang = "tr" | "en";

const en = {
  title: "Find your next book through the people you follow",
  intro:
    "Keep a list of what you read, rate it, and follow other readers. BookApp looks at their shelves and suggests what is missing from yours.",
  play: "Get it on Google Play",
  source: "View source on GitHub",
  screenAlt: "BookApp login screen",
  howTitle: "Follow someone and watch the suggestion change",
  howIntro:
    "This is the rule the app runs on its Neo4j graph. Books your friends have read move up. Books you have read stay out.",
  follow: "Follow",
  following: "Following",
  yours: "You have read it",
  readers: (n: number) => (n === 1 ? "1 friend read it" : `${n} friends read it`),
  noReaders: "No friend has read it",
  suggestion: "Read this next:",
  noSuggestion: "Follow at least one reader to get a suggestion.",
  booksTitle: "In the library now",
  topRated: "Highest rated",
  mostRead: "Most read",
  readCount: (n: number) => (n === 1 ? "1 reader" : `${n} readers`),
  rating: (p: number) => `Rated ${p} out of 5`,
  loading: "Loading books",
  booksError: "The book list could not be loaded. Check your connection and try again.",
  booksEmpty: "There are no books in the library yet.",
  retry: "Try again",
  screensTitle: "Inside the app",
  screens: ["Your reading list, newest first", "Readers you may want to follow", "Books picked for you", "Who follows you, and who you follow"],
  builtTitle: "How it is built",
  built: [
    ["Flutter", "the Android app"],
    ["Spring Boot", "the API behind it"],
    ["Neo4j", "readers, books and the links between them"],
    ["Open Library", "book details and covers"],
  ],
  video: "Watch the demo on YouTube",
  other: "Another project: BloodCheck",
  language: "Language",
};

const tr: typeof en = {
  title: "Sıradaki kitabını takip ettiğin insanlardan bul",
  intro:
    "Okuduklarını listele, puan ver, başka okurları takip et. BookApp onların raflarına bakar ve seninkinde eksik olanı önerir.",
  play: "Google Play'den indir",
  source: "Kaynak kodu GitHub'da gör",
  screenAlt: "BookApp giriş ekranı",
  howTitle: "Birini takip et, önerinin değişmesini izle",
  howIntro:
    "Uygulamanın Neo4j grafiği üzerinde çalıştırdığı kural bu. Arkadaşlarının okuduğu kitaplar yukarı çıkar, senin okudukların önerilmez.",
  follow: "Takip et",
  following: "Takip ediliyor",
  yours: "Bunu okudun",
  readers: (n) => `${n} arkadaşın okudu`,
  noReaders: "Okuyan arkadaşın yok",
  suggestion: "Sıradaki kitabın:",
  noSuggestion: "Öneri almak için en az bir okuru takip et.",
  booksTitle: "Şu an kütüphanede",
  topRated: "En yüksek puanlılar",
  mostRead: "En çok okunanlar",
  readCount: (n) => `${n} okur`,
  rating: (p) => `5 üzerinden ${p} puan`,
  loading: "Kitaplar yükleniyor",
  booksError: "Kitap listesi yüklenemedi. Bağlantını kontrol edip tekrar dene.",
  booksEmpty: "Kütüphanede henüz kitap yok.",
  retry: "Tekrar dene",
  screensTitle: "Uygulamanın içinden",
  screens: ["Okuma listen, en yeniden eskiye", "Takip edebileceğin okurlar", "Senin için seçilen kitaplar", "Seni takip edenler ve takip ettiklerin"],
  builtTitle: "Nasıl yapıldı",
  built: [
    ["Flutter", "Android uygulaması"],
    ["Spring Boot", "arkasındaki API"],
    ["Neo4j", "okurlar, kitaplar ve aralarındaki bağlar"],
    ["Open Library", "kitap bilgileri ve kapaklar"],
  ],
  video: "Tanıtımı YouTube'da izle",
  other: "Diğer projem: BloodCheck",
  language: "Dil",
};

export const text = { en, tr };
export type Text = typeof en;
