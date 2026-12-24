# Value Stream dan Prinsip DevOps CareerPath

## 1. Ruang lingkup

Dokumen ini memetakan perjalanan satu fitur CareerPath dari permintaan sampai production dan feedback. Fitur yang dijadikan contoh adalah **integrasi database serta login mahasiswa dan HRD**, yang masuk ke GitHub pada 3 November 2026.

Sumber data:

- **Riwayat Git:** tanggal commit, jumlah commit, dan merge commit.
- **Estimasi tim:** durasi pengerjaan dan pengujian. Angka ini perkiraan, bukan hasil pengukuran otomatis.

Kondisi yang digambarkan adalah kondisi per 24 Desember 2026, sebelum perbaikan diterapkan.

## 2. Value stream saat ini

```mermaid
flowchart TD
    A["1. Request<br/>Ide fitur dibahas tim<br/>Tunggu: 10 hari"] --> B["2. Coding<br/>VS Code dan XAMPP<br/>Durasi: 30 hari"]
    B --> C["3. Testing<br/>Manual lewat browser<br/>Durasi: 20 menit"]
    C --> D["4. Commit<br/>Langsung ke main<br/>Jeda: 5 jam"]
    D --> E["5. Deploy<br/>Manual ke hosting kampus<br/>TERHENTI"]
    E -.-> F["6. Production<br/>Belum tercapai"]
    F -.-> G["7. Feedback<br/>Belum ada pemantauan"]
    G -.-> A

    classDef hambat fill:#FEE2E2,stroke:#DC2626,color:#7F1D1D
    classDef belum fill:#F1F5F9,stroke:#64748B,color:#334155
    class C,D,E hambat
    class F,G belum
```

Kotak merah adalah bottleneck. Garis putus-putus adalah alur yang belum berjalan.

| Tahap | Kondisi saat ini | Waktu | Sumber |
|---|---|---|---|
| 1. Request | Ide fitur dibahas tim, melanjutkan aplikasi dari mata kuliah sebelumnya | 10 hari menunggu | Estimasi tim |
| 2. Coding | Penambahan fitur dan perbaikan di VS Code dan XAMPP | 30 hari | Estimasi tim |
| 3. Testing | Diuji manual oleh satu orang (Jovanka) | 20 menit per pengujian | Estimasi tim |
| 4. Commit | Langsung ke branch `main` | 5 jam setelah coding selesai | Estimasi tim |
| 5. Deploy | Manual, login panel hosting gagal | Terhenti sejak sekitar 10 November | Estimasi tim |
| 6. Production | Belum tercapai | Belum ada data | - |
| 7. Feedback | Belum ada pemantauan otomatis | Belum ada data | - |

**Lead time dari ide sampai GitHub sekitar 40 hari** (10 hari menunggu dan 30 hari coding). Lead time sampai production belum dapat dihitung karena deploy belum berhasil.

## 3. Bottleneck

### Bottleneck 1: Perubahan masuk ke `main` tanpa review

- **Bukti:** terdapat 23 commit di `main` dan tidak ada merge commit.
- **Dampak:** kesalahan dapat masuk ke versi utama tanpa diketahui anggota lain. Contohnya, baris pertama `careerpath/logout.php` tertulis `<<?php`, padahal seharusnya `<?php`.

### Bottleneck 2: Pengujian manual dan bergantung pada satu orang

- **Bukti:** `docs/testing-result.md` dibuat pada 1 November, sedangkan versi database masuk pada 3 November. Hasil uji tertulis belum mencakup versi terbaru.
- **Dampak:** setiap perubahan perlu diuji ulang dari awal, sehingga pengujian mudah terlewat.

### Bottleneck 3: Deploy bergantung pada akses hosting kampus

- **Bukti:** login panel hosting gagal sejak sekitar 10 November dan belum terselesaikan.
- **Dampak:** fitur yang sudah berjalan di lokal belum dapat digunakan pengguna. Tim juga belum mendapat feedback dari production.

## 4. Usulan perbaikan

| No. | Usulan | Prinsip DevOps | Bottleneck | Ukuran keberhasilan |
|---|---|---|---|---|
| 1 | Setiap perubahan memakai feature branch dan Pull Request, dengan review minimal satu anggota selain pembuatnya | Quality gate, ownership | 1 | Tidak ada commit langsung ke `main` |
| 2 | GitHub Actions menjalankan cek sintaks PHP dan pengujian pada setiap Pull Request | Automation, quality gate | 1 dan 2 | Pull Request hanya di-merge jika pipeline lulus |
| 3 | Aplikasi dan database dijalankan dengan Docker Compose | Automation | 3 | Aplikasi dapat dijalankan di laptop anggota lain tanpa hosting kampus |
| 4 | Health check dan pencatatan log pada container | Observability | 3 | Gangguan aplikasi atau database terlihat dari status container |
| 5 | Setiap Issue memiliki satu penanggung jawab, termasuk Issue akses hosting | Ownership | 2 dan 3 | Tidak ada Issue aktif tanpa penanggung jawab |

## 5. Value stream yang dituju

```mermaid
flowchart TD
    A["1. Request<br/>Issue dengan penanggung jawab"] --> B["2. Coding<br/>Feature branch"]
    B --> C["3. Pull Request"]
    C --> D{"4. Quality gate<br/>CI lulus dan<br/>review disetujui?"}
    D -- "Tidak" --> B
    D -- "Ya" --> E["5. Merge ke main<br/>Artifact per commit"]
    E --> F["6. Deploy<br/>Docker Compose"]
    F --> G["7. Feedback<br/>Health check dan log"]
    G --> A

    classDef gate fill:#DBEAFE,stroke:#2563EB,color:#1E3A8A
    class D gate
```

Diagram ini adalah **target**, bukan kondisi yang sudah tercapai. Penerapannya dilakukan bertahap melalui Pull Request, Continuous Integration, dan containerization.

## 6. Kesimpulan

Hambatan utama CareerPath bukan hanya pada penulisan kode, tetapi juga pada proses setelahnya: perubahan belum direview, pengujian belum otomatis, dan deploy bergantung pada akses hosting. Perbaikan dimulai dari Pull Request dan CI karena keduanya dapat diterapkan tanpa menunggu masalah hosting selesai.
