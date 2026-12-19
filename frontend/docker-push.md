# Frontend Docker imajı: build ve push

İmaj: `ahmeteminsaglik/react-bookapp` (public). Komutlar Windows cmd'de, `frontend` klasöründe çalıştırılır.

```
docker build -t ahmeteminsaglik/react-bookapp:1.1 .
docker push ahmeteminsaglik/react-bookapp:1.1
```

- Lokalde `npm run build` gerekmez, sayfa imajın içinde derlenir.
- nginx 80 portunda sayfayı açar; `/users`, `/books`, `/authors`, `/public` ve `/data-creation` isteklerini `bookapp` adlı backend servisine iletir. Backend'e yeni bir ana yol eklenirse `nginx.conf` da güncellenmeli.
- Yeni sürümde tag'i artır (1.2, 1.3, ...) ve `ws-bookapp/docker-compose.yml` içindeki tag'i de güncelle.
