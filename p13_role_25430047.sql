-- Modul 13: Milestone Proyek 13 — Role dan Akun per Peran PinkTech
-- Nama     : Vicky Pradana (25430047)
-- Database : toko_daring_pinktech_47
-- CATATAN  : Jalankan sebagai root. Ganti '<password_...>' dengan password lokal saat eksekusi.

-- ============================================================
-- 1. Role & Akun Admin Toko
-- ============================================================
CREATE ROLE IF NOT EXISTS r_admin_pinktech_047;
GRANT SELECT ON toko_daring_pinktech_47.v_admin_pelanggan TO r_admin_pinktech_047;
GRANT SELECT ON toko_daring_pinktech_47.v_admin_pesanan   TO r_admin_pinktech_047;

CREATE USER IF NOT EXISTS 'admin_pinktech_047'@'localhost' IDENTIFIED BY '<password_admin>';
GRANT r_admin_pinktech_047 TO 'admin_pinktech_047'@'localhost';
SET DEFAULT ROLE r_admin_pinktech_047 FOR 'admin_pinktech_047'@'localhost';

-- ============================================================
-- 2. Role & Akun Petugas Gudang
-- ============================================================
CREATE ROLE IF NOT EXISTS r_gudang_pinktech_047;
GRANT SELECT ON toko_daring_pinktech_47.v_gudang_pengiriman   TO r_gudang_pinktech_047;
GRANT SELECT ON toko_daring_pinktech_47.v_gudang_stok_menipis TO r_gudang_pinktech_047;

CREATE USER IF NOT EXISTS 'gudang_pinktech_047'@'localhost' IDENTIFIED BY '<password_gudang>';
GRANT r_gudang_pinktech_047 TO 'gudang_pinktech_047'@'localhost';
SET DEFAULT ROLE r_gudang_pinktech_047 FOR 'gudang_pinktech_047'@'localhost';

-- ============================================================
-- 3. Role & Akun Manajer / Pemilik Toko
-- ============================================================
CREATE ROLE IF NOT EXISTS r_manajer_pinktech_047;
GRANT SELECT ON toko_daring_pinktech_47.v_manajer_omzet_harian TO r_manajer_pinktech_047;
GRANT SELECT ON toko_daring_pinktech_47.v_gudang_stok_menipis  TO r_manajer_pinktech_047;

CREATE USER IF NOT EXISTS 'manajer_pinktech_047'@'localhost' IDENTIFIED BY '<password_manajer>';
GRANT r_manajer_pinktech_047 TO 'manajer_pinktech_047'@'localhost';
SET DEFAULT ROLE r_manajer_pinktech_047 FOR 'manajer_pinktech_047'@'localhost';

-- ============================================================
-- Kueri Pembuktian per Peran (jalankan setelah login akun masing-masing)
-- ============================================================
-- [Login: admin_pinktech_047]
-- SELECT * FROM v_admin_pelanggan LIMIT 3;       -- berhasil
-- SELECT * FROM pelanggan LIMIT 1;               -- ditolak ERROR 1142

-- [Login: gudang_pinktech_047]
-- SELECT * FROM v_gudang_pengiriman LIMIT 3;     -- berhasil
-- SELECT * FROM pelanggan LIMIT 1;               -- ditolak ERROR 1142

-- [Login: manajer_pinktech_047]
-- SELECT * FROM v_manajer_omzet_harian;          -- berhasil
-- SELECT * FROM pesanan LIMIT 1;                 -- ditolak ERROR 1142
