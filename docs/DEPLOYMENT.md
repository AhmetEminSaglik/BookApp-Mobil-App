# Server setup

## Environment variables

Do not use the `local` profile on a server. Set these variables in the `.env` file next to `docker-compose.yml`. Write the values without quotes.

| Variable | Used for |
|---|---|
| `DB_USERNAME`, `DB_PASSWORD` | Neo4j login. `DB_USERNAME` must be `neo4j`. |
| `JWT_SECRET` | Signs login tokens. At least 32 random characters. |
| `API_KEY` | Maintenance requests only, such as `/data-creation`. Never put it in the mobile app. |

## Install

1. Put `ws-bookapp/docker-compose.yml` in a folder on the server and create the `.env` file next to it.

2. Start the containers:

   ```
   docker compose pull bookapp frontend
   docker compose up -d
   ```

   Point the server's nginx to `http://127.0.0.1:3100`. The frontend container serves the page there and passes API requests to the backend.

3. Only for an empty database, load the books and demo users about 30 seconds after the start. The books come from Open Library, so the server needs internet access. Run this in the folder that has the `.env` file, because the first line reads the key from it:

   ```
   BOOKAPP_API_KEY=$(grep '^API_KEY=' .env | cut -d= -f2-)
   curl -H "X-API-KEY: $BOOKAPP_API_KEY" http://localhost:3100/data-creation
   ```

   The loading runs in the background and takes about a minute. If the page still shows no books, wait 5 minutes and refresh, because browsers keep the old list that long. The log looks like this (time and thread columns are left out):

   ```
   INFO  OpenLibraryFreeAPIData : Loading 18 books from Open Library
   WARN  OpenLibraryFreeAPIData : Book 45876 is skipped: Cover image is missing
   INFO  OpenLibraryFreeAPIData : 17 of 18 books are loaded from Open Library
   ```

4. Recalculate the totals, in this order. Author points use the book points, so books come first.

   ```
   BOOKAPP_API_KEY=$(grep '^API_KEY=' .env | cut -d= -f2-)
   curl -i -H "X-API-KEY: $BOOKAPP_API_KEY" http://localhost:3100/users/fix
   curl -i -H "X-API-KEY: $BOOKAPP_API_KEY" http://localhost:3100/books/fix
   curl -i -H "X-API-KEY: $BOOKAPP_API_KEY" http://localhost:3100/authors/fix
   ```

   These requests are safe to repeat. The totals do not update by themselves when someone rates a book or follows a reader. Each request returns `200` with an empty body. `401` or `403` means the key is missing or wrong. `502` means the backend is still starting, so wait a little and try again.

## Start again from zero

`docker compose down -v` **deletes the whole database**. Repeat steps 2 to 4 after it.
