# CashLog - Aplikasi Catatan Keuangan

Aplikasi mobile Flutter untuk mencatat pemasukan dan pengeluaran pribadi, dilengkapi backend REST API dan penyimpanan lokal SQLite.

---

## Fitur Utama

- Catat transaksi pemasukan dan pengeluaran
- Rekap total saldo, rekap bulanan, dan kategori transaksi
- Penyimpanan lokal menggunakan SQLite (sqflite)
- Backup cloud via REST API
- Grafik statistik keuangan bulanan
- Filter transaksi berdasarkan bulan, kategori, dan jenis
- Sinkronisasi data ke server (akses data eksternal)

---

## Struktur Proyek

```
cashlog/
├── lib/
│   ├── main.dart                          # Entry point
│   ├── models/
│   │   ├── transaction_model.dart         # Model transaksi
│   │   └── user_model.dart                # Model pengguna
│   ├── services/
│   │   ├── database_service.dart          # SQLite (penyimpanan lokal)
│   │   └── api_service.dart               # REST API (akses eksternal)
│   ├── providers/
│   │   └── transaction_provider.dart      # State management (ChangeNotifier)
│   ├── screens/
│   │   ├── main_shell.dart                # Navigasi utama
│   │   ├── home/
│   │   │   ├── home_screen.dart           # Layar beranda
│   │   │   ├── statistics_screen.dart     # Statistik & grafik
│   │   │   └── profile_screen.dart        # Profil & pengaturan
│   │   └── transactions/
│   │       ├── add_transaction_screen.dart    # Tambah transaksi
│   │       └── transaction_list_screen.dart   # Daftar semua transaksi
│   ├── widgets/
│   │   └── cashlog_widgets.dart           # Widget reusable
│   └── utils/
│       └── app_theme.dart                 # Tema & konstanta
├── backend/
│   ├── server.js                          # Express REST API
│   └── package.json
└── pubspec.yaml
```

---

## Pemenuhan Ketentuan

| Ketentuan | Implementasi |
|---|---|
| Pengolahan Data | Menghitung total saldo, rekap bulanan, rekap per kategori (`database_service.dart`) |
| Penyimpanan Lokal | SQLite via `sqflite` (`database_service.dart`) |
| Akses Data Eksternal (REST API) | HTTP ke server Express (`api_service.dart`) dengan GET/POST/DELETE/SYNC |
| Widget Stateless | `BalanceCard`, `SummaryTile`, `TransactionTile`, `CategoryChip`, `SectionHeader`, `EmptyState` |
| Widget Stateful | `HomeScreen`, `AddTransactionScreen`, `_MonthSelectorWidget`, `_SyncButton`, `StatisticsScreen`, `ProfileScreen` |

---

## Cara Menjalankan

### 1. Backend (Node.js)

```bash
cd cashlog/backend
npm install
npm start
```

Server akan berjalan di `http://localhost:3000`

### 2. Flutter App

```bash
cd cashlog
flutter pub get
flutter run
```

> Untuk emulator Android: ganti `localhost` di `lib/utils/app_theme.dart` dengan `10.0.2.2`

---

## REST API Endpoints

| Method | Path | Deskripsi |
|---|---|---|
| GET | /api/health | Cek status server |
| GET | /api/transactions | Ambil semua transaksi |
| POST | /api/transactions | Buat transaksi baru |
| PUT | /api/transactions/:id | Update transaksi |
| DELETE | /api/transactions/:id | Hapus transaksi |
| POST | /api/transactions/sync | Sinkronisasi batch dari mobile |
| GET | /api/summary?year=&month= | Rekap bulanan |
| GET | /api/sync-logs | Log riwayat sinkronisasi |

### Contoh Body POST /api/transactions

```json
{
  "title": "Gaji Bulanan",
  "amount": 8500000,
  "type": "income",
  "category": "Gaji",
  "date": "2024-06-01T00:00:00.000Z",
  "note": "Gaji bulan Juni"
}
```

---

## Dependensi Flutter

```yaml
provider: ^6.1.1          # State management
http: ^1.1.0              # HTTP client (REST API)
sqflite: ^2.3.0           # Penyimpanan lokal SQLite
google_fonts: ^6.1.0      # Font DM Serif Display & DM Sans
fl_chart: ^0.66.2         # Grafik bar & pie
intl: ^0.19.0             # Format tanggal & currency (id_ID)
uuid: ^4.2.1              # Generate ID unik
```

---

## Catatan Pengembangan

- Aplikasi menyimpan data lokal terlebih dahulu, baru sinkronisasi ke server di background
- Transaksi yang belum tersinkronisasi ditandai dengan ikon cloud-off
- Tombol sinkronisasi manual tersedia di pojok kanan atas layar beranda
- Backend menggunakan in-memory storage; untuk produksi, ganti dengan PostgreSQL/MySQL
