# Quiz App Backend

Backend untuk aplikasi Quiz App menggunakan Express.js dan PostgreSQL.

## Prasyarat

- Node.js
- PostgreSQL

## Setup Database

1. Install PostgreSQL jika belum memilikinya
2. Buat database baru bernama `quizapp`:

```sql
CREATE DATABASE quizapp;
```

3. Ubah konfigurasi database di file `database.js` sesuai dengan pengaturan PostgreSQL Anda:

```javascript
const pool = new Pool({
    user: 'postgres',      // Ganti dengan username PostgreSQL Anda
    host: 'localhost',     // Ganti jika server PostgreSQL Anda berada di host yang berbeda
    database: 'quizapp',   // Ganti dengan nama database Anda
    password: 'postgres',  // Ganti dengan password PostgreSQL Anda
    port: 5432,            // Port default PostgreSQL
});
```

## Instalasi

1. Install dependensi:

```
npm install
```

2. Jalankan server:

```
npm run dev
```

Server akan berjalan di http://localhost:3000

## API Endpoints

### Authentication
- `POST /api/auth/register` - Mendaftarkan pengguna baru
- `POST /api/auth/login` - Login pengguna

### Decks
- `GET /api/decks` - Mendapatkan semua deck
- `GET /api/decks/:id` - Mendapatkan deck berdasarkan ID
- `POST /api/decks` - Membuat deck baru
- `PUT /api/decks/:id` - Memperbarui deck
- `DELETE /api/decks/:id` - Menghapus deck

### Cards
- `GET /api/cards/deck/:deckId` - Mendapatkan semua kartu dalam deck
- `GET /api/cards/:id` - Mendapatkan kartu berdasarkan ID
- `POST /api/cards` - Membuat kartu baru
- `PUT /api/cards/:id` - Memperbarui kartu
- `DELETE /api/cards/:id` - Menghapus kartu

### Quiz Attempts
- `GET /api/attempts` - Mendapatkan semua upaya kuis
- `GET /api/attempts/:id` - Mendapatkan upaya kuis berdasarkan ID
- `GET /api/attempts/user/:userId` - Mendapatkan semua upaya kuis untuk pengguna tertentu
- `POST /api/attempts` - Membuat upaya kuis baru 