import { useEffect, useState } from "react";
import type { Text } from "./text";

type Book = {
  name: string;
  author: string | null;
  point: number;
  totalRead: number;
  imgUrl: string | null;
  webUrl: string | null;
};
type Lists = { topRated: Book[]; mostRead: Book[] };

// Open Library serves a medium cover with the -M suffix.
const cover = (url: string) => url.replace(/(\/b\/\w+\/[^/.-]+)\.jpg$/, "$1-M.jpg").replace(/^http:/, "https:");
// The stored address is the JSON record; the same address without .json is the page.
const page = (url: string) => url.replace(/\.json$/, "");

function Shelf({ title, books, t, show }: { title: string; books: Book[]; t: Text; show: "point" | "readers" }) {
  return (
    <div className="shelf">
      <h3>{title}</h3>
      <ul>
        {books.map((book) => {
          const content = (
            <>
              <span className="cover">
                <span className="cover-title">{book.name}</span>
                {book.imgUrl && (
                  <img src={cover(book.imgUrl)} alt="" loading="lazy" onError={(e) => e.currentTarget.remove()} />
                )}
              </span>
              <span className="book-name">{book.name}</span>
              {book.author && <span className="author">{book.author}</span>}
              {show === "point" ? (
                <span className="fact" aria-label={t.rating(book.point)}>
                  <span className="star" aria-hidden="true">★</span> {book.point}
                </span>
              ) : (
                <span className="fact">{t.readCount(book.totalRead)}</span>
              )}
            </>
          );
          return (
            <li key={book.webUrl ?? book.name}>
              {book.webUrl ? <a href={page(book.webUrl)}>{content}</a> : content}
            </li>
          );
        })}
      </ul>
    </div>
  );
}

export function Library({ t }: { t: Text }) {
  const [lists, setLists] = useState<Lists>();
  const [failed, setFailed] = useState(false);
  const [attempt, setAttempt] = useState(0);

  useEffect(() => {
    const abort = new AbortController();
    setFailed(false);
    fetch("/public/books", { signal: abort.signal })
      .then((response) => {
        if (!response.ok) throw new Error(`HTTP ${response.status}`);
        return response.json() as Promise<Lists>;
      })
      .then(setLists)
      .catch(() => {
        if (!abort.signal.aborted) setFailed(true);
      });
    return () => abort.abort();
  }, [attempt]);

  return (
    <section className="library">
      <h2>{t.booksTitle}</h2>
      {failed ? (
        <div role="alert">
          <p>{t.booksError}</p>
          <button type="button" className="button" onClick={() => setAttempt((n) => n + 1)}>
            {t.retry}
          </button>
        </div>
      ) : !lists ? (
        <p role="status">{t.loading}</p>
      ) : lists.topRated.length + lists.mostRead.length === 0 ? (
        <p>{t.booksEmpty}</p>
      ) : (
        <>
          <Shelf title={t.topRated} books={lists.topRated} t={t} show="point" />
          <Shelf title={t.mostRead} books={lists.mostRead} t={t} show="readers" />
        </>
      )}
    </section>
  );
}
