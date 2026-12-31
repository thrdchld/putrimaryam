# Cerita Putri Maryam — Petualangan Dongeng 3D

Proyek Godot 4.3 (`gl_compatibility`) untuk seri game dongeng 3D anak-anak **Cerita Putri Maryam** (Buku 1: *Pencuri dari Hutan Terlarang*, Bab 1–5 lengkap dengan narasi suara bahasa Indonesia, kontrol sentuh, keyboard, dan controller Xbox/Bluetooth).

## Cara Rilis Otomatis ke GitHub Pages (3 Langkah)
1. Buat repository baru di GitHub (misalnya `cerita-putri-maryam`), lalu unggah seluruh isi folder ini (termasuk folder `.github/workflows/deploy-pages.yml`).
2. Buka tab **Settings → Pages** di repository GitHub tersebut.
3. Pada bagian **Build and deployment → Source**, pilih **GitHub Actions**.

Setiap kali kamu *push* ke branch `main`, GitHub Actions akan otomatis mengekspor versi Web *single-threaded* Godot 4.3 dan menerbitkannya langsung ke domain `https://<username>.github.io/<nama-repo>/`.

## Kontrol yang Didukung
- **HP / Tablet (Sentuh):** Joystick virtual + tombol Lompat, Sentuh, dan Bubu.
- **PC / Laptop (Keyboard):** `WASD` / Panah (gerak), `Spasi` (lompat / lanjut cerita), `E` / `F` (sentuh), `H` / `B` (Bubu), `R` (ulangi suara), `Esc` (jeda).
- **Controller Xbox / PlayStation / Bluetooth:** Analog Kiri / D-Pad (gerak), `A` / Cross (lompat & lanjut cerita), `X` / `B` (sentuh), `Y` (Bubu), `Start` (jeda). Tombol sentuh otomatis bersembunyi saat controller digunakan.
