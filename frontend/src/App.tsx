import { useEffect, useState } from "react";
import { HowItWorks } from "./HowItWorks";
import { Library } from "./Library";
import { text, type Lang } from "./text";

const PLAY = "https://play.google.com/store/apps/details?id=com.ahmeteminsaglik.flutter_book_app";
const GITHUB = "https://github.com/AhmetEminSaglik/BookAppDemo";
const YOUTUBE = "https://www.youtube.com/watch?v=qRQQ2kkqFew";
const BLOODCHECK = "https://bloodcheck.aesaglik.com/";
const SCREENS = ["my-books", "readers", "suggestions", "profile"];
const LANGS: Lang[] = ["tr", "en"];

function initialLang(): Lang {
  const saved = localStorage.getItem("lang");
  if (saved === "tr" || saved === "en") return saved;
  return navigator.language.startsWith("tr") ? "tr" : "en";
}

export function App() {
  const [lang, setLang] = useState(initialLang);
  const t = text[lang];

  useEffect(() => {
    document.documentElement.lang = lang;
    localStorage.setItem("lang", lang);
  }, [lang]);

  return (
    <>
      <header className="hero">
        <nav>
          <span className="brand">
            BookApp <span className="badge">{t.demo}</span>
          </span>
          <div className="langs" role="group" aria-label={t.language}>
            {LANGS.map((code) => (
              <button key={code} type="button" aria-pressed={lang === code} onClick={() => setLang(code)}>
                {code === "tr" ? "Türkçe" : "English"}
              </button>
            ))}
          </div>
        </nav>
        <div className="hero-body">
          <div className="hero-text">
            <h1>{t.title}</h1>
            <p className="demo-line">{t.demoLine}</p>
            <p>{t.intro}</p>
            <div className="actions">
              <a className="button" href={PLAY}>{t.play}</a>
              <a className="plain" href={GITHUB}>{t.source}</a>
            </div>
          </div>
          <img className="phone" src="/images/login.png" width="417" height="889" alt={t.screenAlt} />
        </div>
      </header>
      <main>
        <HowItWorks t={t} />
        <Library t={t} />
        <section className="screens">
          <h2>{t.screensTitle}</h2>
          <ul>
            {SCREENS.map((name, i) => (
              <li key={name}>
                <img src={`/images/${name}.png`} width="415" height="880" alt="" loading="lazy" />
                <p>{t.screens[i]}</p>
              </li>
            ))}
          </ul>
        </section>
        <section className="built">
          <h2>{t.builtTitle}</h2>
          <dl>
            {t.built.map(([name, role]) => (
              <div key={name}>
                <dt>{name}</dt>
                <dd>{role}</dd>
              </div>
            ))}
          </dl>
        </section>
      </main>
      <footer>
        <p>{t.demoNote}</p>
        <a href={YOUTUBE}>{t.video}</a>
        <a href={GITHUB}>{t.source}</a>
        <a href={BLOODCHECK}>{t.other}</a>
      </footer>
    </>
  );
}
