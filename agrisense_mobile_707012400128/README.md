# AgriSense Mobile — 707012400128

Aplikasi Flutter AgriSense untuk monitoring sensor pertanian, laporan kondisi, lampiran bukti, sesi persisten, cache offline-first, dan tema terang/gelap.

## Teknologi pilihan

- **State management:** Cubit (`flutter_bloc`) untuk autentikasi, sensor, laporan, status koneksi, dan tema.
- **Penyimpanan lokal:** `shared_preferences` menyimpan token dan profil login, pengaturan tema, waktu sinkronisasi, serta snapshot JSON sensor/laporan. Cache dibaca sebelum sinkronisasi API agar data tetap tersedia saat jaringan putus.
- **REST:** seluruh HTTP berada di `ApiService`; setiap request memiliki batas waktu 10 detik.

## Menjalankan

Alamat API bawaan proyek adalah `http://10.21.36.39:8000/api`. Pastikan server dosen aktif dan komputer/perangkat tersambung ke jaringan yang dapat menjangkaunya. Jika alamat berubah, gunakan `--dart-define` berikut:

```powershell
flutter run --dart-define=AGRI_API_URL=http://10.21.36.39:8000/api
```

Jika konfigurasi API baru saja diubah, hentikan aplikasi lalu jalankan ulang penuh (hot restart tidak selalu mengganti konstanta `String.fromEnvironment`). Ketika asesmen masuk tahap tanpa internet, jalankan dengan `--no-pub`; Web juga memerlukan `--no-web-resources-cdn`. Siapkan semua package dan lakukan build pertama saat tahap online sesuai aturan asesmen.

## Cakupan

Registrasi/login dan pemulihan sesi lokal; dashboard berdasarkan peran; pencarian, detail, serta CRUD sensor khusus admin; daftar dan CRUD laporan dengan lampiran bukti maksimal 2 MB; sinkronisasi saat koneksi kembali; indikator offline; dan tema tersimpan.

## Jika login/registrasi timeout

`localhost:<port>` pada address bar adalah server debug Flutter Web, bukan server REST. API yang dipanggil aplikasi adalah `http://10.21.36.39:8000/api`. Cek dahulu `http://10.21.36.39:8000/api/sensor` di browser. Jika tidak terbuka, pastikan server Laravel berjalan dengan `php artisan serve --host=0.0.0.0 --port=8000`, perangkat dan server berada pada jaringan yang sama, lalu cek firewall port 8000. Jika endpoint sensor terbuka tetapi aplikasi Web masih gagal, periksa CORS API untuk origin `http://localhost:<port>`. Setelah mengganti alamat API, hentikan lalu jalankan ulang aplikasi, bukan hanya mengandalkan hot reload.
