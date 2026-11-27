create database SisaIn;
use SisaIn;

CREATE TABLE KATEGORI (
    id_kategori INT AUTO_INCREMENT PRIMARY KEY,
    nama_kategori VARCHAR(50) NOT NULL
);

CREATE TABLE RESEP (
    id_resep INT AUTO_INCREMENT PRIMARY KEY,
    nama_resep VARCHAR(100) NOT NULL,
    deskripsi TEXT,
    langkah_memasak TEXT
);

CREATE TABLE USER (
    id_user INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    google_id VARCHAR(255) DEFAULT NULL,
    created_at DATETIME(3) DEFAULT CURRENT_TIMESTAMP(3),
    updated_at DATETIME(3) DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3)
);

-- CREATE TABLE USER (
--     id_user INT AUTO_INCREMENT PRIMARY KEY,
--     nama VARCHAR(100) NOT NULL,
--     email VARCHAR(100) NOT NULL UNIQUE,
--     password VARCHAR(255) NOT NULL
-- );

CREATE TABLE STOK (
    id_stok INT AUTO_INCREMENT PRIMARY KEY,
    id_user INT NOT NULL,
    id_kategori INT NOT NULL,
    nama_bahan VARCHAR(100) NOT NULL,
    tanggal_masuk DATE NOT NULL,
    tanggal_pembusukan DATE NOT NULL,
    deskripsi TEXT,
    notifikasi_3_hari_sebelum BOOLEAN NOT NULL DEFAULT FALSE,
    notifikasi_hari_pembusukan BOOLEAN NOT NULL DEFAULT FALSE,
    status_stok VARCHAR(20) NOT NULL DEFAULT 'AKTIF',

    FOREIGN KEY (id_user) REFERENCES USER(id_user),
    FOREIGN KEY (id_kategori) REFERENCES KATEGORI(id_kategori)
);

CREATE TABLE NOTIFIKASI (
    id_notifikasi INT AUTO_INCREMENT PRIMARY KEY,
    id_stok INT NOT NULL,
    jenis_notifikasi VARCHAR(30) NOT NULL,
    tanggal_notifikasi DATE NOT NULL,
    status_notifikasi BOOLEAN NOT NULL DEFAULT FALSE,

    FOREIGN KEY (id_stok) REFERENCES STOK(id_stok)
);

CREATE TABLE RIWAYAT (
    id_riwayat INT AUTO_INCREMENT PRIMARY KEY,
    id_stok INT NOT NULL,
    tanggal_dipindahkan DATE NOT NULL,
    keterangan TEXT,

    FOREIGN KEY (id_stok) REFERENCES STOK(id_stok)
);

CREATE TABLE BAHAN (
    id_bahan INT AUTO_INCREMENT PRIMARY KEY,
    nama_bahan VARCHAR(100) NOT NULL,
    id_kategori INT NOT NULL,

    FOREIGN KEY (id_kategori) REFERENCES KATEGORI(id_kategori)
);

CREATE TABLE RESEP_BAHAN (
    id_resep INT NOT NULL,
    id_bahan INT NOT NULL,
    jumlah DECIMAL(10,2) NOT NULL,
    satuan VARCHAR(30) NOT NULL,

    PRIMARY KEY (id_resep, id_bahan),

    FOREIGN KEY (id_resep) REFERENCES RESEP(id_resep),
    FOREIGN KEY (id_bahan) REFERENCES BAHAN(id_bahan)
);


-- dml (gausah)

INSERT INTO USER (nama, email, password) VALUES
('Naila', 'naila@gmail.com', 'naila123'),
('Kenny', 'kenny@gmail.com', 'kenny123'),
('Alya', 'alya@gmail.com', 'alya123'),
('Raka', 'raka@gmail.com', 'raka123'),
('Dina', 'dina@gmail.com', 'dina123');

INSERT INTO KATEGORI (nama_kategori) VALUES
('Sayuran'),
('Daging'),
('Buah'),
('Bumbu');

INSERT INTO RESEP (nama_resep, deskripsi, langkah_memasak) VALUES
('Sup Ayam', 'Sup sederhana dengan ayam dan sayuran.', 'Rebus ayam, masukkan sayuran, lalu masak hingga matang.'),
('Tumis Bayam', 'Tumis bayam sederhana dengan bumbu.', 'Tumis bumbu, masukkan bayam, lalu masak hingga layu.'),
('Ayam Goreng', 'Ayam goreng sederhana.', 'Bumbui ayam lalu goreng hingga matang.'),
('Tumis Kangkung', 'Tumis kangkung dengan bumbu sederhana.', 'Tumis bumbu, masukkan kangkung, lalu masak hingga matang.'),
('Nasi Goreng', 'Nasi goreng sederhana dengan telur dan bumbu.', 'Tumis bumbu, masukkan nasi dan telur, lalu aduk hingga matang.');

INSERT INTO BAHAN (nama_bahan, id_kategori) VALUES
('Wortel', 1),
('Ayam', 2),
('Apel', 3),
('Bawang Merah', 4),
('Anggur', 3);

INSERT INTO STOK (
    id_user,
    id_kategori,
    nama_bahan,
    tanggal_masuk,
    tanggal_pembusukan,
    deskripsi,
    notifikasi_3_hari_sebelum,
    notifikasi_hari_pembusukan,
    status_stok
) VALUES
(1, 1, 'Wortel', '2026-10-20', '2026-10-25', 'Wortel untuk memasak', TRUE, FALSE, 'AKTIF'),
(1, 2, 'Ayam', '2026-10-21', '2026-10-26', 'Ayam untuk stok masakan', TRUE, TRUE, 'AKTIF'),
(2, 3, 'Apel', '2026-10-19', '2026-10-24', 'Apel segar', FALSE, TRUE, 'AKTIF'),
(3, 4, 'Bawang Merah', '2026-10-20', '2026-10-27', 'Bawang untuk bumbu', TRUE, FALSE, 'AKTIF'),
(4, 3, 'Beras', '2026-10-18', '2026-11-18', 'Beras untuk kebutuhan sehari-hari', FALSE, FALSE, 'AKTIF');

INSERT INTO NOTIFIKASI (
    id_stok,
    jenis_notifikasi,
    tanggal_notifikasi,
    status_notifikasi
) VALUES
(1, '3_HARI_SEBELUM', '2026-10-22', TRUE),
(2, '3_HARI_SEBELUM', '2026-10-23', TRUE),
(2, 'HARI_PEMBUSUKAN', '2026-10-26', FALSE),
(3, 'HARI_PEMBUSUKAN', '2026-10-24', TRUE),
(4, '3_HARI_SEBELUM', '2026-10-24', FALSE);


INSERT INTO RIWAYAT (
    id_stok,
    tanggal_dipindahkan,
    keterangan
) VALUES
(1, '2026-10-26', 'TERABAIKAN'),
(2, '2026-10-28', 'TERABAIKAN'),
(3, '2026-10-26', 'TERABAIKAN'),
(4, '2026-10-29', 'TERABAIKAN'),
(5, '2026-11-20', 'TERABAIKAN');

INSERT INTO RESEP_BAHAN (
    id_resep,
    id_bahan,
    jumlah,
    satuan
) VALUES
(1, 2, 500, 'gram'),
(1, 1, 2, 'buah'),
(2, 4, 3, 'siung'),
(3, 2, 500, 'gram'),
(5, 5, 2, 'gelas');