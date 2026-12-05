
-- D.2 Membuat Role dan Akun Kasir (sebagai root)

CREATE ROLE IF NOT EXISTS r_kasir_047;
GRANT SELECT ON kopma_47.v_kasir_anggota TO r_kasir_047;
GRANT SELECT ON kopma_47.v_kasir_barang  TO r_kasir_047;

CREATE USER IF NOT EXISTS 'kasir_047'@'localhost' IDENTIFIED BY '<password_kasir>';
GRANT r_kasir_047 TO 'kasir_047'@'localhost';
SET DEFAULT ROLE r_kasir_047 FOR 'kasir_047'@'localhost';


-- D.3 Uji Pembatasan (jalankan setelah login sebagai kasir_047)

-- USE kopma_47;
-- SELECT CURRENT_ROLE();
-- SELECT no_hp_anggota FROM anggota LIMIT 1;           -- ditolak ERROR 1142
-- SELECT no_hp_anggota FROM v_kasir_anggota LIMIT 1;   -- ditolak ERROR 1054
-- SELECT no_anggota, nama_anggota, status_anggota FROM v_kasir_anggota LIMIT 2;


-- E.1 Membuat Role dan Akun Ketua (sebagai root)

CREATE ROLE IF NOT EXISTS r_ketua_047;
GRANT SELECT ON kopma_47.v_omzet_harian   TO r_ketua_047;
GRANT SELECT ON kopma_47.v_barang_menipis TO r_ketua_047;

CREATE USER IF NOT EXISTS 'ketua_047'@'localhost' IDENTIFIED BY '<password_ketua>';
GRANT r_ketua_047 TO 'ketua_047'@'localhost';
SET DEFAULT ROLE r_ketua_047 FOR 'ketua_047'@'localhost';


-- E.2 Kasir Berhenti: Cabut Role dan Kunci Akun (sebagai root)

-- REVOKE r_kasir_047 FROM 'kasir_047'@'localhost';
-- ALTER USER 'kasir_047'@'localhost' ACCOUNT LOCK;
