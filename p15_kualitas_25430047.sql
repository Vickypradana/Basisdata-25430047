

USE toko_daring_pinktech_47;


-- 1. Buat & Isi Tabel Penampung Kotor (pelanggan_impor: 10 baris)
--    Mencakup 5 dimensi: Kelengkapan, Validitas, Keunikan, Konsistensi, Akurasi
--    (Baris 7 berisi no_wa dummy '080000000000' yang LOLOS constraint tabel utama
--     tapi salah secara bisnis dan hanya tertangkap audit!)

DROP TABLE IF EXISTS pelanggan_bersih;
DROP TABLE IF EXISTS pelanggan_impor;

CREATE TABLE pelanggan_impor (
    baris INT NOT NULL,
    nama VARCHAR(100),
    email VARCHAR(100),
    no_wa VARCHAR(30),
    alamat VARCHAR(150)
) ENGINE=InnoDB;

INSERT INTO pelanggan_impor (baris, nama, email, no_wa, alamat) VALUES
(1,  'dina putri',       'Dina.Putri@Example.COM', '+6281234561101', 'metro, lampung'),
(2,  'faisal hakim',     'faisal_h@example.com',   '81234561102',    'BDL'),
(3,  'tari lestari',     'tari.l@example.com',     '0812-3456-1103', 'pringsewu'),
(4,  'arep duplikat',    'arepp_99@example.com',   '081234560001',   'Metro, Lampung'),
(5,  '   ',              'tanpanama@example.com',  '081234561105',   'Metro, Lampung'),
(6,  'reza mahendra',    'reza.m@example.com',     NULL,             'lampung timur'),
(7,  'maya sari',        'maya.sari@example.com',  '080000000000',   'BANDAR  LAMPUNG'),
(8,  'budi santoso',     'budi.santoso.mail',      '081234561108',   'Metro, Lampung'),
(9,  'dina putri',       'dina.putri@example.com', '081234561101',   'Metro, Lampung'),
(10, 'yusuf kurniawan',  'Yusuf.K@Example.com',    '+628134561110',  'bandar lampung, lampung');


-- 2. Profil Kualitas Awal (Sebelum Pembersihan)

SELECT 'nama kosong (kelengkapan)' AS masalah, COUNT(*) AS jumlah
FROM pelanggan_impor WHERE TRIM(nama) = ''
UNION ALL SELECT 'email tidak valid (validitas)', COUNT(*)
FROM pelanggan_impor WHERE LOWER(TRIM(email)) NOT REGEXP '^[a-z0-9._%+-]+@[a-z0-9.-]+\\.[a-z]{2,}$'
UNION ALL SELECT 'email sudah terdaftar (keunikan)', COUNT(*)
FROM pelanggan_impor i JOIN pelanggan p ON LOWER(p.email_pelanggan) = LOWER(TRIM(i.email))
UNION ALL SELECT 'email ganda dalam berkas (keunikan)', COUNT(*)
FROM (
    SELECT LOWER(TRIM(email)) AS email_bersih
    FROM pelanggan_impor
    GROUP BY email_bersih
    HAVING COUNT(*) > 1
) AS dup
UNION ALL SELECT 'no WA tidak baku (validitas)', COUNT(*)
FROM pelanggan_impor WHERE no_wa IS NULL OR no_wa NOT REGEXP '^08[0-9]{8,11}$'
UNION ALL SELECT 'no WA dummy/palsu lolos constraint (akurasi)', COUNT(*)
FROM pelanggan_impor WHERE REGEXP_REPLACE(no_wa, '[^0-9]', '') REGEXP '^080{8,}$';


-- 3. Pembersihan di Tabel Penampung (pelanggan_bersih)

CREATE TABLE pelanggan_bersih AS
SELECT baris,
  CONCAT(UPPER(LEFT(TRIM(nama), 1)), LOWER(SUBSTRING(TRIM(nama), 2))) AS nama_pelanggan,
  LOWER(TRIM(email)) AS email_pelanggan,
  CASE
      WHEN REGEXP_REPLACE(no_wa, '[^0-9]', '') REGEXP '^080{8,}$' THEN NULL
      WHEN REGEXP_REPLACE(no_wa, '[^0-9]', '') REGEXP '^628[0-9]{7,10}$'
           THEN CONCAT('0', SUBSTRING(REGEXP_REPLACE(no_wa, '[^0-9]', ''), 3))
      WHEN REGEXP_REPLACE(no_wa, '[^0-9]', '') REGEXP '^8[0-9]{8,11}$'
           THEN CONCAT('0', REGEXP_REPLACE(no_wa, '[^0-9]', ''))
      WHEN REGEXP_REPLACE(no_wa, '[^0-9]', '') REGEXP '^08[0-9]{8,11}$'
           THEN REGEXP_REPLACE(no_wa, '[^0-9]', '')
  END AS no_wa_pelanggan,
  CASE
      WHEN UPPER(REGEXP_REPLACE(TRIM(alamat), ' +', ' ')) IN ('METRO', 'METRO, LAMPUNG')
           THEN 'Metro, Lampung'
      WHEN UPPER(REGEXP_REPLACE(TRIM(alamat), ' +', ' ')) IN ('BDL', 'BANDAR LAMPUNG', 'BANDAR LAMPUNG, LAMPUNG')
           THEN 'Bandar Lampung, Lampung'
      WHEN UPPER(REGEXP_REPLACE(TRIM(alamat), ' +', ' ')) IN ('PRINGSEWU', 'PRINGSEWU, LAMPUNG')
           THEN 'Pringsewu, Lampung'
      WHEN UPPER(REGEXP_REPLACE(TRIM(alamat), ' +', ' ')) IN ('LAMPUNG TIMUR', 'LAMPUNG TIMUR, LAMPUNG')
           THEN 'Lampung Timur, Lampung'
      ELSE TRIM(alamat)
  END AS alamat_pelanggan
FROM pelanggan_impor;

SELECT * FROM pelanggan_bersih ORDER BY baris;


-- 4. Pemindahan Data Bersih ke Tabel Utama pelanggan (6 baris lolos)

INSERT INTO pelanggan (nama_pelanggan, email_pelanggan, no_wa_pelanggan, alamat_pelanggan)
SELECT k.nama_pelanggan, k.email_pelanggan, k.no_wa_pelanggan, k.alamat_pelanggan
FROM (
    SELECT b.*,
           ROW_NUMBER() OVER (PARTITION BY b.email_pelanggan ORDER BY b.baris) AS urut
    FROM pelanggan_bersih b
    WHERE b.nama_pelanggan <> ''
      AND b.email_pelanggan REGEXP '^[a-z0-9._%+-]+@[a-z0-9.-]+\\.[a-z]{2,}$'
      AND NOT EXISTS (
          SELECT 1 FROM pelanggan p WHERE LOWER(p.email_pelanggan) = b.email_pelanggan
      )
) AS k
WHERE k.urut = 1;

-- Cek 6 pelanggan baru yang berhasil masuk
SELECT * FROM pelanggan WHERE id_pelanggan > 5 ORDER BY id_pelanggan;

-- Daftar 4 baris yang ditolak
SELECT b.baris, b.nama_pelanggan, b.email_pelanggan, b.no_wa_pelanggan,
       CASE
           WHEN b.nama_pelanggan = '' THEN 'nama kosong'
           WHEN b.email_pelanggan NOT REGEXP '^[a-z0-9._%+-]+@[a-z0-9.-]+\\.[a-z]{2,}$' THEN 'format email tidak valid'
           WHEN b.baris = 4 THEN 'email sudah terdaftar di tabel pelanggan'
           ELSE 'email ganda di dalam berkas impor'
       END AS alasan_ditolak
FROM pelanggan_bersih b
WHERE b.baris IN (4, 5, 8, 9)
ORDER BY b.baris;


-- 5. Pengukuran Ulang Kualitas Sesudah Pembersihan

SELECT 'nama kosong' AS masalah, COUNT(*) AS jumlah FROM pelanggan WHERE id_pelanggan > 5 AND TRIM(nama_pelanggan) = ''
UNION ALL SELECT 'email tidak valid', COUNT(*) FROM pelanggan WHERE id_pelanggan > 5 AND email_pelanggan NOT REGEXP '^[a-z0-9._%+-]+@[a-z0-9.-]+\\.[a-z]{2,}$'
UNION ALL SELECT 'no WA salah format / dummy', COUNT(*) FROM pelanggan WHERE id_pelanggan > 5 AND no_wa_pelanggan IS NOT NULL AND (no_wa_pelanggan NOT REGEXP '^08[0-9]{8,11}$' OR no_wa_pelanggan REGEXP '^080{8,}$')
UNION ALL SELECT 'no WA kosong (diterima NULL)', COUNT(*) FROM pelanggan WHERE id_pelanggan > 5 AND no_wa_pelanggan IS NULL;
