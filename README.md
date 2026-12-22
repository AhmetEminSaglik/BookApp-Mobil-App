<h1><i>Book App (Social Media) </i> </h1>


<h2>Content</h2>
<ul>
        <li><a href="#about-project">1-) About The Project</a></li>
        <li><a href="#why-project-created">2-) Why The Project Is Created?</a></li>
        <li><a href="#used-technologies">3-) Used Technologies </a></li>
        <li><a href="#images">4-) Images </a></li>
        <li><a href="#video-links">5-) Video Links</a></li>
        <li><a href="#workflow">6-) Workflow</a> (not added yet)</li>
        <li><a href="#requirement">7-) Requirements</a></li>
        <li><a href="#installation">8-) Installation</a></li>
        
</ul>

<h2 id="about-project">1-) About The Project</h2>
The project is a basic social media app. Users can like books, see details of any books, and follow and unfollow other users like Instagram. Also, users can remove their followers. <i><b>The most important side of the project is the recommended page. </b></i> On this page, the user most frequently followed by their friends is recommended as a recommended user. Similarly, the book most commonly read by their friends but not read by the user is recommended as a recommended book.
<br>

<h2 id="why-project-created">2-) Why The Project Is Created?</h2>
The project was created to make a web service app with Spring Boot, Flutter, and Neo4j.

<h2 id="used-technologies">3-) Used Technologies</h2>

* Core Technologies :
  * Spring Boot
  * Neo4j
  * Flutter
  * React
* External Libraries and APIs
  * RandomUser
  * OpenLibrary

<h2 id="images">4-) Images </h2>

<img src="images/1.png" alt="image 1" width="33%"><img src="images/2.png" alt="image 2" width="33%"><img src="images/3.png" alt="image 3" width="33.5%">
<img src="images/4.png" alt="image 4" width="33.5%"><img src="images/5.png" alt="image 5" width="32.7%"><img src="images/6.png" alt="image 6" width="33.8%">
<img src="images/7.png" alt="image 7" width="33%"><img src="images/8.png" alt="image 8" width="33.4%"><img src="images/9.png" alt="image 9" width="33.3%">



<!-- 
![login image](https://github.com/AhmetEminSaglik/BookAppDemo/blob/master/images/1.png)
![login image](https://github.com/AhmetEminSaglik/BookAppDemo/blob/master/images/2.png)
![login image](https://github.com/AhmetEminSaglik/BookAppDemo/blob/master/images/3.png)
![login image](https://github.com/AhmetEminSaglik/BookAppDemo/blob/master/images/4.png)
![login image](https://github.com/AhmetEminSaglik/BookAppDemo/blob/master/images/5.png)
![login image](https://github.com/AhmetEminSaglik/BookAppDemo/blob/master/images/6.png)
![login image](https://github.com/AhmetEminSaglik/BookAppDemo/blob/master/images/7.png)
![login image](https://github.com/AhmetEminSaglik/BookAppDemo/blob/master/images/8.png)
![login image](https://github.com/AhmetEminSaglik/BookAppDemo/blob/master/images/9.png)
-->
<!-- -> <h2 id="gif">GIF</h2>
!["PathFinderGif"](image/PathFinderGif.gif)->


<!-- <h2 id="netbeans-output"> Netbeans Output</h2>

!["PathFinderGif"](image/ss-netbeans.png)

<h2 id="windows-cmd-output"> Windows Cmd Output </h2>

!["PathFinderGif"](image/ss-cmd.png)
-->



<br>
<h2 id="video-links">5-) Video Links</h2>

* <a href="https://www.youtube.com/watch?v=qRQQ2kkqFew"> Youtube Link </a>

* <a href="https://www.linkedin.com/posts/ahmeteminsaglik_java-springboot-flutter-activity-7183031906781843456-NNvl?utm_source=share&utm_medium=member_desktop"> Linkedin Link </a>


<h2 id="workflow">6-) Workflow </h2>
Workflow will be added later.


<h2 id="requirement">7-) Requirements</h2>



* <a href="https://www.oracle.com/java/technologies/javase/jdk21-archive-downloads.html">JDK 21</a> (is necessary for neo4j) 
* <a href="https://www.jetbrains.com/idea/download/?section=windows"> Intelij IDEA (Community Edition) </a>(For Spring Boot)</li> 
* <a href="https://developer.android.com/studio?hl=tr"> Android Studio  </a>(For Flutter)</li>
* <a href="https://neo4j.com/deployment-center/"> Neo4j Community edition</a></li>  

<h2 id="installation">8-) Installation </h2>

1-) Copy and paste the following command in your cmd. 
```
git clone  https://github.com/AhmetEminSaglik/BookAppDemo.git
```
2-) After successfully cloning the project, go into the cloned project's folder
* Open with IntelliJ Idea  ```ws-bookapp``` folder
* Note: The database is empty at first. The ```/data-creation``` request loads the books from Open Library and writes lines like these to the log (time and thread columns are left out):

```
INFO  OpenLibraryFreeAPIData : Loading 18 books from Open Library
WARN  OpenLibraryFreeAPIData : Book 45876 is skipped: Cover image is missing
INFO  OpenLibraryFreeAPIData : 17 of 18 books are loaded from Open Library
```

* Open with Android Studio ```FlutterBookApp``` folder

3-) Launch the Neo4j database with the following steps :
<br>
  * Go to downloaded Neo4j's folder 
  * Open in CMD  ```neo4j-community-5.20.0\bin``` directory (version can be different)
  * Type or copy and paste the following  code to CMD
    
    ```
    neo4j.bat console
    ```
  * Go to the following URL to check Neo4j database is working or not: 
    
     ```
    http://localhost:7474/browser/
     ```
  * When you visit first time the upper URL, then please make sure to change your password. I recommend you to update it as  ```neo4jneo4j```. If you prefer another password then please update the password in ```application.properties``` in Spring Boot.

    default username: `neo4j`
    <br>default password: `neo4j`
    
4-) The project is ready to run.

5-) To run the backend on your own computer, use the ```local``` profile. It connects to Neo4j on ```localhost:7687``` and needs no other settings if the password is ```neo4jneo4j```:
* In IntelliJ IDEA open Run > Edit Configurations > Environment variables and add ```SPRING_PROFILES_ACTIVE=local```
* If your Neo4j password is different, also add ```DB_PASSWORD=your-password```

On a server, do not use the ```local``` profile. Set these environment variables instead (with Docker, put them in ```ws-bookapp/.env```):

| Variable | Used for |
|---|---|
| `DB_USERNAME`, `DB_PASSWORD` | Neo4j login |
| `JWT_SECRET` | Signs login tokens. At least 32 random characters. |
| `API_KEY` | Maintenance requests only, such as `/data-creation`. Never put it in the mobile app. |

<h3>Server setup</h3>

1-) Put ```ws-bookapp/docker-compose.yml``` in a folder on the server and create a ```.env``` file next to it with the four variables above. Write the values without quotes. ```DB_USERNAME``` must be ```neo4j```.

2-) Start the containers:
```
docker compose pull bookapp frontend
docker compose up -d
```
Point the server's nginx to ```http://127.0.0.1:3100```. The frontend container serves the page there and passes API requests to the backend.

3-) Only for an empty database, load the books and demo users about 30 seconds after the start. The books come from Open Library, so the server needs internet access.
```
BOOKAPP_API_KEY=$(grep '^API_KEY=' .env | cut -d= -f2-)
curl -H "X-API-KEY: $BOOKAPP_API_KEY" http://localhost:3100/data-creation
```
The first line reads the key from ```.env```, so run it in the folder that has this file. The variable lasts until you close the terminal.

The loading runs in the background and takes about a minute. If the page still shows no books, wait 5 minutes and refresh, because browsers keep the old list that long.

4-) Recalculate the totals, in this order. Author points use the book points, so books come first. These requests are safe to repeat, and the totals do not update by themselves when someone rates a book or follows a reader. Run them in the folder that has the ```.env``` file, while the containers are running.
```
BOOKAPP_API_KEY=$(grep '^API_KEY=' .env | cut -d= -f2-)
curl -i -H "X-API-KEY: $BOOKAPP_API_KEY" http://localhost:3100/users/fix
curl -i -H "X-API-KEY: $BOOKAPP_API_KEY" http://localhost:3100/books/fix
curl -i -H "X-API-KEY: $BOOKAPP_API_KEY" http://localhost:3100/authors/fix
```
Each one returns ```200``` with an empty body. ```401``` or ```403``` means the key is missing or wrong. ```502``` means the backend is still starting, so wait a little and try again.

To start again from zero, run ```docker compose down -v```. **This deletes the whole database**, so repeat steps 2 to 4 after it.

<h3>Web page</h3>

The landing page is a React app in ```frontend``` with its own Docker image. To build the images, see ```ws-bookapp/docker-push.md``` and ```frontend/docker-push.md```.
While working on the page, start the backend and run:
```
cd frontend
npm install
npm run dev
```
