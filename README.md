# BookApp

🔗 **[Live](https://bookapp.aesaglik.com)** · 📱 **[Google Play](https://play.google.com/store/apps/details?id=com.ahmeteminsaglik.flutter_book_app)** · ▶️ **[Video](https://www.youtube.com/watch?v=qRQQ2kkqFew)** · 💼 **[LinkedIn post](https://www.linkedin.com/posts/ahmeteminsaglik_java-springboot-flutter-activity-7183031906781843456-NNvl?utm_source=share&utm_medium=member_desktop)**

A small social media app for readers. You follow other readers, mark the books you have read, and get book and reader suggestions from the people you follow. I built it to learn how a recommendation system works on a graph database (Neo4j).

<img src="images/1.png" alt="BookApp screen 1" width="33%"><img src="images/2.png" alt="BookApp screen 2" width="33%"><img src="images/3.png" alt="BookApp screen 3" width="33.5%">

## Features

- Suggests the books your friends read most and you have not read yet
- Suggests the readers your friends follow most
- Follow, unfollow and remove followers
- Book details, ratings, and highest rated and most read lists
- Mobile app in English and Turkish

## Technologies

- **Backend:** Java 22, Spring Boot 3, Spring Security (JWT), Neo4j
- **Mobile:** Flutter
- **Web page:** React, TypeScript, Vite
- **Data:** Open Library (books), RandomUser (demo users)

## Run with Docker

This starts Neo4j, the backend and the web page.

```
git clone https://github.com/AhmetEminSaglik/BookApp-Mobil-App.git
cd BookApp-Mobil-App/ws-bookapp
```

Create a `.env` file in this folder. Write the values without quotes:

```
DB_USERNAME=neo4j
DB_PASSWORD=choose-a-password
JWT_SECRET=at-least-32-random-characters
API_KEY=choose-a-key
```

Start the containers, wait about 30 seconds, then load the books and demo users. This is needed only once:

```
docker compose up -d
curl -H "X-API-KEY: choose-a-key" http://localhost:3100/data-creation
```

Loading takes about a minute. Then open http://localhost:3100.

For a server setup, see [docs/DEPLOYMENT.md](docs/DEPLOYMENT.md). To build the images yourself, see [ws-bookapp/docker-push.md](ws-bookapp/docker-push.md) and [frontend/docker-push.md](frontend/docker-push.md) (in Turkish).

## Run for development

You need JDK 22, Flutter, Node.js and Docker (for Neo4j).

**1. Database**

```
docker run -d --name bookapp-neo4j -p 7474:7474 -p 7687:7687 -e NEO4J_AUTH=neo4j/neo4jneo4j neo4j
```

**2. Backend:** open `ws-bookapp` in IntelliJ IDEA, add the environment variable `SPRING_PROFILES_ACTIVE=local` to the run configuration and run it. It starts on port 8080. If your Neo4j password is different, also add `DB_PASSWORD`.

The database is empty at first. Load the data with the `/data-creation` request above, on port 8080 and with the `app.api.key` value in `application-local.properties`.

**3. Mobile app** (Android emulator). Without `API_URL`, the app connects to the live server.

```
cd FlutterBookApp
flutter run --dart-define=API_URL=http://10.0.2.2:8080
```

**4. Web page**

```
cd frontend
npm install
npm run dev
```

## More screenshots

<img src="images/4.png" alt="BookApp screen 4" width="33.5%"><img src="images/5.png" alt="BookApp screen 5" width="32.7%"><img src="images/6.png" alt="BookApp screen 6" width="33.8%">
<img src="images/7.png" alt="BookApp screen 7" width="33%"><img src="images/8.png" alt="BookApp screen 8" width="33.4%"><img src="images/9.png" alt="BookApp screen 9" width="33.3%">
