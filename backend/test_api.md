# Pengujian API Quiz App

Berikut adalah contoh cara menguji API menggunakan curl atau Postman:

## Register User

```bash
curl -X POST http://localhost:3000/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "username": "testuser",
    "email": "test@example.com",
    "password": "password123",
    "role": "student"
  }'
```

## Login

```bash
curl -X POST http://localhost:3000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "emailOrUsername": "test@example.com",
    "password": "password123"
  }'
```

## Membuat Deck Baru

```bash
curl -X POST http://localhost:3000/api/decks \
  -H "Content-Type: application/json" \
  -d '{
    "title": "Matematika Dasar",
    "description": "Kumpulan soal matematika dasar",
    "user_id": 1
  }'
```

## Mendapatkan Semua Deck

```bash
curl -X GET http://localhost:3000/api/decks
```

## Membuat Kartu Baru

```bash
curl -X POST http://localhost:3000/api/cards \
  -H "Content-Type: application/json" \
  -d '{
    "deck_id": 1,
    "question": "Berapakah hasil dari 2 + 2?",
    "answer": "4"
  }'
```

## Mendapatkan Semua Kartu dalam Deck

```bash
curl -X GET http://localhost:3000/api/cards/deck/1
```

## Mencatat Upaya Quiz

```bash
curl -X POST http://localhost:3000/api/attempts \
  -H "Content-Type: application/json" \
  -d '{
    "user_id": 1,
    "deck_id": 1,
    "score": 8,
    "total_questions": 10,
    "answers_details": "{\"1\":true,\"2\":true,\"3\":false,\"4\":true,\"5\":true,\"6\":true,\"7\":true,\"8\":true,\"9\":false,\"10\":true}"
  }'
```

## Mendapatkan Semua Upaya Quiz Pengguna

```bash
curl -X GET http://localhost:3000/api/attempts/user/1
``` 