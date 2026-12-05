USE kopma_47;


-- D.1 Menilai Kualitas Awal (Profil Masalah)

SELECT 'nama kosong' AS masalah, COUNT(*) AS jumlah
FROM anggota_impor WHERE TRIM(nama) = ''
UNION ALL SELECT 'NIM bukan 10 digit', COUNT(*)
FROM anggota_impor WHERE nim NOT REGEXP '^[0-9]{10}$'
UNION ALL SELECT 'NIM sudah terdaftar', COUNT(*)
FROM anggota_impor i JOIN anggota a ON a.nim_anggota = REGEXP_REPLACE(i.nim, '[^0-9]', '')
UNION ALL SELECT 'HP tidak baku', COUNT(*)
FROM anggota_impor WHERE no_hp IS NULL OR no_hp NOT REGEXP '^08[0-9]{8,11}$'
UNION ALL SELECT 'NIM ganda dalam berkas', COUNT(*)
FROM (
    SELECT REGEXP_REPLACE(nim, '[^0-9]', '') AS nim_bersih
    FROM anggota_impor
    GROUP BY nim_bersih
    HAVING COUNT(*) > 1
) AS dup
UNION ALL SELECT 'tanggal tidak valid', COUNT(*)
FROM anggota_impor
WHERE tgl_daftar NOT REGEXP '^[0-9]{2}/[0-9]{2}/[0-9]{4}$'
   OR CAST(LEFT(tgl_daftar, 2) AS UNSIGNED) NOT BETWEEN 1 AND
      DAY(LAST_DAY(STR_TO_DATE(CONCAT('01', SUBSTRING(tgl_daftar, 3)), '%d/%m/%Y')));

-- Uji Titik Analisis 1: STR_TO_DATE pada tanggal mustahil 31/09/2026
SELECT STR_TO_DATE('31/09/2026', '%d/%m/%Y') AS hasil_str_to_date;


-- D.3 Membersihkan di Tabel Penampung (anggota_bersih)

DROP TABLE IF EXISTS anggota_bersih;

CREATE TABLE anggota_bersih AS
SELECT baris,
  REGEXP_REPLACE(nim, '[^0-9]', '') AS nim_anggota,
  CONCAT(UPPER(LEFT(TRIM(nama), 1)), LOWER(SUBSTRING(TRIM(nama), 2))) AS nama_anggota,
  CASE WHEN UPPER(REGEXP_REPLACE(TRIM(prodi), ' +', ' ')) IN ('ILMU KOMPUTER', 'ILKOM', 'IK')
            THEN 'Ilmu Komputer'
       WHEN UPPER(TRIM(prodi)) IN ('SISTEM INFORMASI', 'SI') THEN 'Sistem Informasi'
       WHEN UPPER(TRIM(prodi)) IN ('TEKNIK INFORMATIKA', 'TI') THEN 'Teknik Informatika'
       WHEN UPPER(TRIM(prodi)) IN ('PENDIDIKAN MATEMATIKA', 'PEND. MATEMATIKA')
            THEN 'Pendidikan Matematika' END AS prodi_anggota,
  CASE WHEN REGEXP_REPLACE(no_hp, '[^0-9]', '') REGEXP '^628[0-9]{7,10}$'
            THEN CONCAT('0', SUBSTRING(REGEXP_REPLACE(no_hp, '[^0-9]', ''), 3))
       WHEN REGEXP_REPLACE(no_hp, '[^0-9]', '') REGEXP '^8[0-9]{8,11}$'
            THEN CONCAT('0', REGEXP_REPLACE(no_hp, '[^0-9]', ''))
       WHEN REGEXP_REPLACE(no_hp, '[^0-9]', '') REGEXP '^08[0-9]{8,11}$'
            THEN REGEXP_REPLACE(no_hp, '[^0-9]', '') END AS no_hp_anggota,
  CASE WHEN tgl_daftar REGEXP '^[0-9]{2}/[0-9]{2}/[0-9]{4}$'
        AND CAST(LEFT(tgl_daftar, 2) AS UNSIGNED) BETWEEN 1 AND
            DAY(LAST_DAY(STR_TO_DATE(CONCAT('01', SUBSTRING(tgl_daftar, 3)), '%d/%m/%Y')))
       THEN STR_TO_DATE(tgl_daftar, '%d/%m/%Y') END AS tgl_daftar_anggota
FROM anggota_impor;

SELECT * FROM anggota_bersih ORDER BY baris;


-- D.4 Memindahkan Data Bersih ke Tabel anggota & Mengukur Ulang

INSERT INTO anggota (no_anggota, nim_anggota, nama_anggota, prodi_anggota,
                     no_hp_anggota, status_anggota, tgl_daftar_anggota)
SELECT CONCAT('A-', LPAD(maks.n + ROW_NUMBER() OVER (ORDER BY k.baris), 4, '0')),
       k.nim_anggota, k.nama_anggota, k.prodi_anggota, k.no_hp_anggota,
       'aktif', k.tgl_daftar_anggota
FROM (
    SELECT b.*, ROW_NUMBER() OVER (PARTITION BY b.nim_anggota ORDER BY b.baris) AS urut
    FROM anggota_bersih b
    WHERE b.nama_anggota <> ''
      AND b.tgl_daftar_anggota IS NOT NULL
      AND b.prodi_anggota IS NOT NULL
      AND b.nim_anggota REGEXP '^[0-9]{10}$'
      AND NOT EXISTS (SELECT 1 FROM anggota a WHERE a.nim_anggota = b.nim_anggota)
) AS k
CROSS JOIN (SELECT MAX(CAST(SUBSTRING(no_anggota, 3) AS UNSIGNED)) AS n FROM anggota) AS maks
WHERE k.urut = 1;

-- Cek 6 anggota baru yang masuk
SELECT no_anggota, nim_anggota, nama_anggota, prodi_anggota, no_hp_anggota, tgl_daftar_anggota
FROM anggota
WHERE id_anggota > 12
ORDER BY no_anggota;

-- Daftar 4 baris yang ditolak untuk dikembalikan ke panitia
SELECT b.baris, b.nim_anggota, b.nama_anggota, b.prodi_anggota, b.tgl_daftar_anggota,
       CASE
           WHEN b.nama_anggota = '' THEN 'nama kosong'
           WHEN b.tgl_daftar_anggota IS NULL THEN 'tanggal tidak valid (31/09/2026)'
           WHEN b.baris = 4 THEN 'NIM sudah terdaftar di tabel anggota'
           ELSE 'NIM ganda di dalam berkas impor'
       END AS alasan_ditolak
FROM anggota_bersih b
WHERE b.baris IN (4, 6, 8, 9)
ORDER BY b.baris;

-- Pengukuran ulang kualitas pada 6 anggota baru yang masuk
SELECT 'nama kosong' AS masalah, COUNT(*) AS jumlah FROM anggota WHERE id_anggota > 12 AND TRIM(nama_anggota) = ''
UNION ALL SELECT 'NIM bukan 10 digit', COUNT(*) FROM anggota WHERE id_anggota > 12 AND nim_anggota NOT REGEXP '^[0-9]{10}$'
UNION ALL SELECT 'HP tidak baku (diisi tapi salah format)', COUNT(*) FROM anggota WHERE id_anggota > 12 AND no_hp_anggota IS NOT NULL AND no_hp_anggota NOT REGEXP '^08[0-9]{8,11}$'
UNION ALL SELECT 'HP kosong (diterima NULL)', COUNT(*) FROM anggota WHERE id_anggota > 12 AND no_hp_anggota IS NULL;


-- E.1 Mengubah Setiap Kata Nama Menjadi Kapital Awal (Title Case)

SELECT baris,
       nama AS nama_asli,
       CONCAT(
           UPPER(LEFT(SUBSTRING_INDEX(TRIM(nama), ' ', 1), 1)),
           LOWER(SUBSTRING(SUBSTRING_INDEX(TRIM(nama), ' ', 1), 2)),
           CASE WHEN LOCATE(' ', TRIM(nama)) > 0
                THEN CONCAT(' ',
                     UPPER(LEFT(TRIM(SUBSTRING(TRIM(nama), LOCATE(' ', TRIM(nama)) + 1)), 1)),
                     LOWER(SUBSTRING(TRIM(SUBSTRING(TRIM(nama), LOCATE(' ', TRIM(nama)) + 1)), 2)))
                ELSE '' END
       ) AS nama_title_case
FROM anggota_impor
WHERE TRIM(nama) <> ''
ORDER BY baris;


-- E.2 Dimensi Akurasi: 2 Digit Awal NIM vs Tahun Pendaftaran

SELECT baris, nim_anggota, nama_anggota, tgl_daftar_anggota,
       LEFT(nim_anggota, 2) AS angkatan_nim,
       RIGHT(YEAR(tgl_daftar_anggota), 2) AS tahun_daftar,
       CASE WHEN LEFT(nim_anggota, 2) <> RIGHT(YEAR(tgl_daftar_anggota), 2)
            THEN 'tidak cocok (perlu verifikasi panitia)'
            ELSE 'cocok' END AS status_akurasi
FROM anggota_bersih
WHERE tgl_daftar_anggota IS NOT NULL AND nama_anggota <> ''
ORDER BY baris;
