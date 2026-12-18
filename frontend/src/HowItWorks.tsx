import { useState } from "react";
import { recommend, type Person } from "./recommend";
import type { Text } from "./text";

const BOOKS = ["Fantastic Mr Fox", "The Glass Castle", "The Twits", "Ender's Game"];
const MINE = ["The Twits"];
const PEOPLE: Person[] = [
  { name: "Patricia", reads: ["Fantastic Mr Fox", "The Twits"] },
  { name: "Steven", reads: ["The Glass Castle", "The Twits"] },
  { name: "Kimberly", reads: ["The Glass Castle", "Ender's Game"] },
  { name: "Andrew", reads: ["Ender's Game", "Fantastic Mr Fox"] },
];

const rowCenter = (index: number, rows: number) => ((index + 0.5) / rows) * 100;

export function HowItWorks({ t }: { t: Text }) {
  const [followed, setFollowed] = useState<ReadonlySet<string>>(new Set(["Patricia"]));
  const suggestions = recommend(PEOPLE, followed, MINE);
  const best = suggestions[0];

  const toggle = (name: string) =>
    setFollowed((current) => {
      const next = new Set(current);
      if (!next.delete(name)) next.add(name);
      return next;
    });

  return (
    <section className="how">
      <div className="how-text">
        <h2>{t.howTitle}</h2>
        <p>{t.howIntro}</p>
        <p className="suggestion" aria-live="polite">
          {best ? (
            <>
              {t.suggestion} <strong>{best.book}</strong>
            </>
          ) : (
            t.noSuggestion
          )}
        </p>
      </div>
      <div className="graph">
        <ul className="people">
          {PEOPLE.map(({ name }) => (
            <li key={name}>
              <button type="button" aria-pressed={followed.has(name)} onClick={() => toggle(name)}>
                <span className="person">{name}</span>
                <span className="state">{followed.has(name) ? t.following : t.follow}</span>
              </button>
            </li>
          ))}
        </ul>
        <svg className="links" viewBox="0 0 100 100" preserveAspectRatio="none" aria-hidden="true">
          {PEOPLE.flatMap((person, p) =>
            person.reads.map((book) => {
              const from = rowCenter(p, PEOPLE.length);
              const to = rowCenter(BOOKS.indexOf(book), BOOKS.length);
              return (
                <path
                  key={person.name + book}
                  className={followed.has(person.name) ? "on" : undefined}
                  d={`M0 ${from} C50 ${from} 50 ${to} 100 ${to}`}
                />
              );
            }),
          )}
        </svg>
        <ul className="books">
          {BOOKS.map((book) => {
            const readers = suggestions.find((s) => s.book === book)?.readers ?? 0;
            return (
              <li key={book} className={book === best?.book ? "best" : undefined}>
                <span className="book">{book}</span>
                <span className="state">
                  {MINE.includes(book) ? t.yours : readers ? t.readers(readers) : t.noReaders}
                </span>
              </li>
            );
          })}
        </ul>
      </div>
    </section>
  );
}
