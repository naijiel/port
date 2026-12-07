-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Dec 04, 2026 at 05:26 PM
-- Server version: 10.4.32-MariaDB
-- PHP Version: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `sisain`
--

-- --------------------------------------------------------

--
-- Table structure for table `kategori`
--

CREATE TABLE `kategori` (
  `id_kategori` int(11) NOT NULL,
  `nama_kategori` varchar(50) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `kategori`
--

INSERT INTO `kategori` (`id_kategori`, `nama_kategori`) VALUES
(1, 'Sayuran'),
(2, 'Daging'),
(3, 'Buah'),
(4, 'Bumbu'),
(5, 'Sayuran'),
(6, 'Daging'),
(7, 'Buah'),
(8, 'Bumbu');

-- --------------------------------------------------------

--
-- Table structure for table `riwayat`
--

CREATE TABLE `riwayat` (
  `id_riwayat` int(11) NOT NULL,
  `id_stok` int(11) NOT NULL,
  `tanggal_dipindahkan` date NOT NULL,
  `keterangan` text DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `riwayat`
--

INSERT INTO `riwayat` (`id_riwayat`, `id_stok`, `tanggal_dipindahkan`, `keterangan`) VALUES
(28, 15, '2026-11-20', 'TERABAIKAN'),
(29, 18, '2026-11-26', 'Dihapus manual (Selesai)'),
(30, 19, '2026-11-26', 'Dialihkan otomatis oleh sistem (Terabaikan)'),
(31, 20, '2026-11-26', 'Dihapus manual (Selesai)'),
(32, 21, '2026-11-30', 'Dihapus manual (Selesai)'),
(33, 14, '2026-11-30', 'Dialihkan otomatis oleh sistem (Terabaikan)'),
(34, 22, '2026-12-01', 'Dihapus manual (Selesai)'),
(35, 27, '2026-12-04', 'Dihapus manual (Selesai)'),
(36, 26, '2026-12-04', 'Dihapus manual (Selesai)'),
(37, 25, '2026-12-04', 'Dihapus manual (Selesai)'),
(38, 24, '2026-12-04', 'Dihapus manual (Selesai)'),
(39, 23, '2026-12-04', 'Dialihkan otomatis oleh sistem (Terabaikan)'),
(40, 29, '2026-12-04', 'Dihapus manual (Selesai)'),
(41, 30, '2026-12-04', 'Dihapus manual (Selesai)'),
(42, 31, '2026-12-04', 'Dihapus manual (Selesai)'),
(43, 32, '2026-12-04', 'Dihapus manual (Selesai)'),
(44, 33, '2026-12-04', 'Dihapus manual (Selesai)');

-- --------------------------------------------------------

--
-- Table structure for table `stok`
--

CREATE TABLE `stok` (
  `id_stok` int(11) NOT NULL,
  `id_user` int(11) NOT NULL,
  `id_kategori` int(11) NOT NULL,
  `nama_bahan` varchar(100) NOT NULL,
  `tanggal_masuk` date NOT NULL,
  `tanggal_pembusukan` date NOT NULL,
  `deskripsi` text DEFAULT NULL,
  `notifikasi_3_hari_sebelum` tinyint(1) NOT NULL DEFAULT 0,
  `notifikasi_hari_pembusukan` tinyint(1) NOT NULL DEFAULT 0,
  `status_stok` varchar(20) NOT NULL DEFAULT 'AKTIF'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `stok`
--

INSERT INTO `stok` (`id_stok`, `id_user`, `id_kategori`, `nama_bahan`, `tanggal_masuk`, `tanggal_pembusukan`, `deskripsi`, `notifikasi_3_hari_sebelum`, `notifikasi_hari_pembusukan`, `status_stok`) VALUES
(11, 1, 1, 'Wortel', '2026-10-20', '2026-10-25', 'Wortel untuk memasak', 1, 0, 'AKTIF'),
(12, 1, 2, 'Ayam', '2026-10-21', '2026-10-26', 'Ayam untuk stok masakan', 1, 1, 'AKTIF'),
(13, 2, 3, 'Apel', '2026-10-19', '2026-10-24', 'Apel segar', 0, 1, 'AKTIF'),
(14, 3, 4, 'Bawang Merah', '2026-10-20', '2026-10-27', 'Bawang untuk bumbu', 1, 0, 'TERABAIKAN'),
(15, 4, 5, 'Beras', '2026-10-18', '2026-11-18', 'Beras untuk kebutuhan sehari-hari', 0, 0, 'AKTIF'),
(16, 5, 2, 'filet paha 1kh', '2026-11-24', '2026-11-26', 'run test', 1, 1, 'DIKELOLA'),
(17, 5, 1, 'test', '2026-11-24', '2026-11-25', '', 1, 1, 'SELESAI'),
(18, 5, 2, 'mama', '2026-11-27', '2026-11-29', 'j', 1, 1, 'SELESAI'),
(19, 5, 1, 'agj', '2026-11-22', '2026-11-22', 'jzb', 1, 1, 'TERABAIKAN'),
(20, 5, 1, 'xa', '2026-11-25', '2026-11-28', 'xhsb', 1, 1, 'SELESAI'),
(21, 5, 1, 'cisvs', '2026-12-01', '2026-12-01', '', 1, 1, 'SELESAI'),
(22, 3, 2, 'Filet Paha 1kg', '2026-12-01', '2026-12-06', '', 0, 1, 'SELESAI'),
(23, 3, 2, 'salmon', '2026-12-01', '2026-12-02', 'ini sangat bagus', 1, 1, 'TERABAIKAN'),
(24, 3, 2, 'nugget', '2026-12-04', '2026-12-05', '', 1, 1, 'SELESAI'),
(25, 3, 1, 'selada', '2026-12-04', '2026-12-05', '', 1, 1, 'SELESAI'),
(26, 3, 1, 'tomat', '2026-12-04', '2026-12-05', '', 1, 1, 'SELESAI'),
(27, 3, 4, 'xisvzjs', '2026-12-04', '2026-12-07', '', 1, 1, 'SELESAI'),
(28, 3, 1, 'gundul patootai', '2026-12-04', '2026-12-05', '', 1, 1, 'AKTIF'),
(29, 3, 1, 'xjzbzk', '2026-11-28', '2026-12-06', '', 1, 1, 'SELESAI'),
(30, 3, 2, 'xisbzj', '2026-12-01', '2026-12-09', '', 1, 1, 'SELESAI'),
(31, 3, 4, 'disbz', '2026-11-30', '2026-12-08', '', 1, 1, 'SELESAI'),
(32, 3, 3, 'dkcbk', '2026-12-01', '2026-12-10', '', 1, 1, 'SELESAI'),
(33, 3, 3, 'xizbzk', '2026-11-29', '2026-12-07', '', 1, 1, 'SELESAI');

-- --------------------------------------------------------

--
-- Table structure for table `user`
--

CREATE TABLE `user` (
  `id_user` int(11) NOT NULL,
  `username` varchar(100) NOT NULL,
  `email` varchar(100) NOT NULL,
  `password` varchar(255) NOT NULL,
  `google_id` varchar(255) DEFAULT NULL,
  `created_at` datetime(3) DEFAULT NULL,
  `updated_at` datetime(3) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `user`
--

INSERT INTO `user` (`id_user`, `username`, `email`, `password`, `google_id`, `created_at`, `updated_at`) VALUES
(1, 'nainai', 'nai123@gmail.com', '$2a$10$MB8702foxN.lZ3e12iW4e.JoYEnp27IZlK/WyGLImpd1mjysiBW72', '', '2026-11-09 23:13:37.692', '2026-11-09 23:13:37.692'),
(2, 'Naila Zahwa', 'nzahwa421@gmail.com', '$2a$10$079a/i11KdfCMgRa/LV4O.PqcNFmNS6Ef6vOCXkCZh7OGVOJ.aP4e', '112099885903897534594', '2026-11-09 23:14:32.755', '2026-11-09 23:14:32.755'),
(3, 'theoo', 'theoreaken@gmail.com', '$2a$10$PQquj7AaSJKSD0Q/AJasYOJ1OlMl93l2fqgUuP3VL4jg0h4WvBw2W', '', '2026-11-09 23:41:20.135', '2026-12-04 05:55:13.231'),
(4, 'Naila Zahwa1', 'lalazahwa04@gmail.com', '$2a$10$Z8jwuyeahnAEbsjbmpGNQufSjY.k/fezx2/5eDr5poTbdnU0xcBGG', '117126894984933580839', '2026-11-13 18:37:42.949', '2026-11-13 18:37:42.949'),
(5, 'theore', 'theokk@gmail.com', '$2a$10$Wgv7NJSjYNTkHLM4QPdt3.UT.K5KhcFUUoHEnywzFmzCjuRMKLqN6', '', '2026-11-20 02:37:21.910', '2026-11-30 09:37:29.505');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `kategori`
--
ALTER TABLE `kategori`
  ADD PRIMARY KEY (`id_kategori`);

--
-- Indexes for table `riwayat`
--
ALTER TABLE `riwayat`
  ADD PRIMARY KEY (`id_riwayat`),
  ADD KEY `id_stok` (`id_stok`);

--
-- Indexes for table `stok`
--
ALTER TABLE `stok`
  ADD PRIMARY KEY (`id_stok`),
  ADD KEY `id_user` (`id_user`),
  ADD KEY `id_kategori` (`id_kategori`);

--
-- Indexes for table `user`
--
ALTER TABLE `user`
  ADD PRIMARY KEY (`id_user`),
  ADD UNIQUE KEY `uni_USER_username` (`username`),
  ADD UNIQUE KEY `uni_USER_email` (`email`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `kategori`
--
ALTER TABLE `kategori`
  MODIFY `id_kategori` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;

--
-- AUTO_INCREMENT for table `riwayat`
--
ALTER TABLE `riwayat`
  MODIFY `id_riwayat` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=45;

--
-- AUTO_INCREMENT for table `stok`
--
ALTER TABLE `stok`
  MODIFY `id_stok` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=34;

--
-- AUTO_INCREMENT for table `user`
--
ALTER TABLE `user`
  MODIFY `id_user` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `riwayat`
--
ALTER TABLE `riwayat`
  ADD CONSTRAINT `riwayat_ibfk_1` FOREIGN KEY (`id_stok`) REFERENCES `stok` (`id_stok`);

--
-- Constraints for table `stok`
--
ALTER TABLE `stok`
  ADD CONSTRAINT `stok_ibfk_1` FOREIGN KEY (`id_user`) REFERENCES `user` (`id_user`),
  ADD CONSTRAINT `stok_ibfk_2` FOREIGN KEY (`id_kategori`) REFERENCES `kategori` (`id_kategori`);
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
