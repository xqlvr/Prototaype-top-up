# Fitur
Splash, onboarding, login/register lokal, beranda (skeleton loading), katalog + filter kategori, pencarian, detail game, pilih nominal, input ID (validasi per game), checkout, metode pembayaran (QRIS/Bank/E-Wallet simulasi: sukses/gagal/kedaluwarsa), pemrosesan pesanan via MockSupplierService (sukses/proses/gagal/timeout + cek status), detail pesanan, riwayat (cari + filter status), notifikasi dalam aplikasi, profil, pengaturan (reset data), bantuan, tentang, admin (statistik, ubah status, harga, aktif/nonaktif game, reset).
Data tersimpan di SharedPreferences.

## Katalog (v1.1.0)
208 game, nominal reguler, Bonus Top Up Pertama (sekali per ID per paket), dan Pass & Membership per game.
Gambar placeholder orisinal. Untuk artwork sendiri, timpa assets/games/<id>.png (daftar id: tools/game_ids.txt).
Ubah isi katalog di tools/gen_catalog.py lalu jalankan `python3 tools/gen_catalog.py` (butuh Pillow).
