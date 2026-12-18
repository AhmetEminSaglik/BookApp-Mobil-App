export type Person = { name: string; reads: string[] };
export type Suggestion = { book: string; readers: number };

/**
 * Same rule as the app: books read by the people you follow, minus the ones
 * you have read, ordered by how many of those people read them.
 */
export function recommend(people: Person[], followed: ReadonlySet<string>, myBooks: string[]): Suggestion[] {
  const readers = new Map<string, number>();
  for (const person of people) {
    if (!followed.has(person.name)) continue;
    for (const book of new Set(person.reads)) {
      if (!myBooks.includes(book)) readers.set(book, (readers.get(book) ?? 0) + 1);
    }
  }
  return [...readers]
    .map(([book, count]) => ({ book, readers: count }))
    .sort((a, b) => b.readers - a.readers);
}
