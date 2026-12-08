# Confess.id

Dinding pengakuan (confession) anonim. Satu halaman, tanpa login, tanpa drama.

![Tema](https://img.shields.io/badge/tema-rose%2Fpink-fb7185) ![Stack](https://img.shields.io/badge/stack-HTML%20%2B%20Supabase-f472b6)

## Fitur

- 💌 Tulis confession anonim (opsional pakai nama samaran)
- 🏷️ Kategori: Cinta, Kuliah, Kerja, Keluarga, Rahasia, Lainnya
- ❤️😂😢😮🥰 Reaksi (satu per orang per confession, bisa dibatalkan)
- 💬 Komentar/balasan anonim untuk tiap confession
- 🔍 Pencarian & filter kategori
- 🔗 Share (Web Share API) atau salin ke clipboard
- 🌙 Dark/light mode
- ☁️ Backend Supabase (PostgreSQL) — dinding publik, semua pengunjung saling melihat

## Menjalankan

Statis — buka `index.html` langsung, atau:

```bash
python3 -m http.server 8080
```

## Setup Supabase (dinding publik)

Tanpa setup, situs jalan dalam **mode perangkat** (data hanya di localStorage browser masing-masing pengunjung). Supaya confession bersifat publik:

1. Buat project gratis di [supabase.com](https://supabase.com) → **New project**
2. Buka **SQL Editor** → New query → tempel seluruh isi [`supabase-schema.sql`](supabase-schema.sql) → **Run**
   (membuat tabel `confessions` + `comments` dengan RLS dan fungsi RPC reaksi)
3. Buka **Project Settings → API**, salin:
   - **Project URL**
   - **anon public** key (key publik, aman untuk frontend)
4. Isi keduanya ke [`config.js`](config.js):

   ```js
   const SUPABASE_CONFIG = {
     url: "https://xxxx.supabase.co",
     anonKey: "eyJ..."
   };
   ```

5. Commit & push. Selesai — dinding confession kini publik.

> Kunci `anon` aman dipakai di frontend karena akses tulis dibatasi RLS:
> pengunjung hanya bisa membaca, menambah confession/komentar, dan
> menambah reaksi lewat fungsi `react` — tidak bisa mengubah/menghapus data orang lain.

## Deploy

Situs ini di-host di GitHub Pages:

- **Settings → Pages → Source: Deploy from a branch → `main` / root**
- URL: https://tama28162.github.io/Tamzz123/
