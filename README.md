# Notes from an Unwritten Ending - RPG Engine Documentation

Selamat datang di dokumentasi mesin RPG berbasis teks ini. Proyek ini dibangun menggunakan **Godot Engine 4.x** dan dirancang agar mudah dimodifikasi bahkan jika Anda bukan seorang programmer ahli.

## Struktur Folder

Berikut adalah gambaran umum struktur direktori dalam proyek ini:

| Direktori | Deskripsi |
| :--- | :--- |
| `assets/` | Berisi aset visual dan audio (saat ini digunakan untuk placeholder). |
| `data/` | **Paling Penting.** Berisi `StoryData.gd` yang menyimpan semua narasi dan logika percabangan. |
| `scenes/` | Berisi file `.tscn` (scene Godot). `MainScreen.tscn` adalah tampilan utama game. |
| `scripts/` | Berisi logika utama game dalam bahasa GDScript. |
| `themes/` | Berisi file tema untuk mengatur tampilan UI secara global. |

---

## Cara Modifikasi Cerita (`data/StoryData.gd`)

Narasi game disimpan dalam sebuah dictionary besar. Setiap entri adalah sebuah "Node" cerita.

### Anatomi Sebuah Node

```gdscript
"id_node": {
    "location": "[b]Nama Lokasi[/b]",
    "characters": ["id_karakter"],
    "text": "Teks narasi yang akan muncul di layar.",
    "on_enter": [ /* Efek saat masuk ke node ini */ ],
    "choices": [ /* Daftar pilihan tindakan */ ]
}
```

### Properti Penting:

1.  **`location`**: Teks yang muncul di panel kiri atas. Gunakan tag BBCode seperti `[b]` untuk menebalkan.
2.  **`characters`**: Daftar ID karakter yang ada di lokasi tersebut. Nama asli mereka akan muncul jika sudah "ditemukan".
3.  **`text`**: Cerita utama. Mendukung BBCode (`[b]`, `[i]`, `[color]`, dll).
4.  **`on_enter`**: List efek yang dijalankan segera setelah pemain masuk ke node ini.
    - Contoh: `{"type": "modify_stat", "stat": "STR", "value": -1}`
5.  **`choices`**: Daftar tombol aksi.
    - **`text`**: Label tombol.
    - **`conditions`**: (Opsional) Syarat agar pilihan ini muncul (misal: stat minimal atau punya item).
    - **`effects`**: (Opsional) Apa yang terjadi jika pilihan ini diklik (misal: dapat item, stat berubah).
    - **`next`**: ID node tujuan selanjutnya.

---

## Sistem Stat & Item (`scripts/GameState.gd`)

Semua data pemain disimpan di `GameState.gd`. Anda bisa menambah stat baru di sini.

### Stat Default:
- `STR` (Strength/Kekuatan)
- `DEX` (Dexterity/Ketangkasan)
- `INT` (Intelligence/Kecerdasan)
- `CHA` (Charisma/Karismatik)

### Menambah Item:
Gunakan efek `add_item` dalam `StoryData.gd`:
```gdscript
"effects": [{"type": "add_item", "item": "Kunci Karat"}]
```

---

## Logika Mesin Cerita (`scripts/StoryEngine.gd`)

File ini menangani proses perpindahan antar node. Jika Anda ingin menambah jenis kondisi baru (misal: mengecek waktu atau lokasi spesifik), Anda perlu memodifikasi fungsi `_evaluate_conditions` dan `_apply_effect` di sini.

---

## Tips Kustomisasi UI (`scripts/MainScreen.gd`)

- **Font**: Jika Anda ingin mengganti font, cari bagian `# Configure fonts` di fungsi `_ready()`.
- **Ukuran Text**: Cari `add_theme_font_size_override` dalam fungsi `_on_story_updated`.
- **Kecepatan Ketik**: Ubah nilai pembagi pada variabel `duration` (saat ini `text.length() / 40.0`). Semakin besar angkanya, semakin cepat teks muncul.

---

## Menambahkan Karakter Baru

Tambahkan karakter ke dalam dictionary `characters` di `GameState.gd`:
```gdscript
"id_baru": {"alias": "Orang Misterius", "name": "Nama Aslinya", "known": false}
```
Gunakan efek `discover_character` di cerita untuk mengubah status `known` menjadi `true`.
