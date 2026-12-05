
USE kopma_47;


-- D.1 Membuat 4 View per Peran (sebagai mhs_047)


-- 1. View Kasir: data anggota tanpa kolom pribadi (no_hp_anggota, tgl_daftar_anggota)
CREATE OR REPLACE VIEW v_kasir_anggota AS
SELECT id_anggota, no_anggota, nim_anggota, nama_anggota, status_anggota
FROM anggota;

-- 2. View Kasir: data barang tanpa stok_min_barang
CREATE OR REPLACE VIEW v_kasir_barang AS
SELECT kode_barang, nama_barang, harga_jual_barang, stok_barang
FROM barang;

-- 3. View Gudang: barang menipis dengan WITH CHECK OPTION (tanpa harga_jual_barang)
CREATE OR REPLACE VIEW v_barang_menipis AS
SELECT kode_barang, nama_barang, stok_barang, stok_min_barang
FROM barang
WHERE stok_barang < stok_min_barang
WITH CHECK OPTION;

-- 4. View Ketua: ringkasan omzet & jumlah nota per hari (KI-01, tanpa rincian nota)
CREATE OR REPLACE VIEW v_omzet_harian AS
SELECT DATE(p.tgl_penjualan) AS tanggal,
       COUNT(DISTINCT p.id_penjualan) AS jumlah_nota,
       SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS total_omzet
FROM penjualan p
JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
GROUP BY DATE(p.tgl_penjualan);

-- Cek DEFINER view
SHOW CREATE VIEW v_kasir_anggota;


-- D.4 Uji WITH CHECK OPTION (sebagai mhs_047)
-- Harapan: ditolak dengan ERROR 1369 CHECK OPTION failed

-- UPDATE v_barang_menipis
-- SET stok_barang = 50
-- WHERE nama_barang = 'Roti Cokelat';
