# Backend Docker imajı: build ve push

İmaj: `ahmeteminsaglik/ws-bookapp` (public). Komutlar Windows cmd'de, `ws-bookapp` klasöründe çalıştırılır.

```
mvnw.cmd clean package
docker build -t ahmeteminsaglik/ws-bookapp:1.0 .
docker push ahmeteminsaglik/ws-bookapp:1.0
```

- Dockerfile jar'ı derlemez, hazır `target/bookapp-1.0.jar` dosyasını kopyalar. Önce Maven komutunu çalıştır.
- Yeni sürümde tag'i artır (1.1, 1.2, ...) ve `docker-compose.yml` içindeki tag'i de güncelle.
- Eski `ahmeteminsaglik/ws-neo4j-bookapp` imajı (1.0 - 1.3) olduğu gibi kalır. 1.0 ilk açılışta veritabanındaki şifreleri hash'lediği için 1.3'e dönülürse mevcut kullanıcılar giriş yapamaz. Geçişten önce veritabanının yedeğini al.

## Sunucuda

Kurulum adımları ana [README](../README.md) dosyasındaki "Server setup" bölümünde.

Compose dosyasını eskisiyle aynı klasörde tut. Volume adları klasör adından gelir, klasör değişirse veritabanı boş açılır. `neo4j` imajını da çekmemek için servis adlarını yaz, yoksa veritabanı sürümü fark etmeden yükselebilir.
