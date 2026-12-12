package controllers

import (
	"fmt"
	"net/http"
	"time"

	"back/models"

	"github.com/gin-gonic/gin"
	"gorm.io/gorm"
)

type StokController struct {
	DB *gorm.DB
}

func NewStokController(db *gorm.DB) *StokController {
	return &StokController{DB: db}
}

func getAuthenticatedUserID(c *gin.Context) (uint, bool) {
	val, exists := c.Get("id_user")
	if !exists {
		c.JSON(http.StatusUnauthorized, gin.H{"message": "User tidak terautentikasi"})
		return 0, false
	}
	idUser, ok := val.(uint)
	if !ok {
		c.JSON(http.StatusUnauthorized, gin.H{"message": "ID user tidak valid"})
		return 0, false
	}
	return idUser, true
}

func (s *StokController) CreateStok(c *gin.Context) {
	idUser, ok := getAuthenticatedUserID(c)
	if !ok {
		return
	}

	var input models.Stok
	if err := c.ShouldBindJSON(&input); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"message": "Data input tidak valid: " + err.Error()})
		return
	}

	// Paksa IDUser berasal dari token JWT yang sah
	input.IDUser = idUser
	if input.StatusStok == "" {
		input.StatusStok = "AKTIF"
	}

	if err := s.DB.Create(&input).Error; err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"message": "Gagal menyimpan stok ke database"})
		return
	}

	c.JSON(http.StatusOK, gin.H{
		"message": "Stok berhasil ditambahkan",
		"data":    input,
	})
}

func (s *StokController) GetStokByUser(c *gin.Context) {
	idUser, ok := getAuthenticatedUserID(c)
	if !ok {
		return
	}
	idUserStr := fmt.Sprintf("%d", idUser)

	s.syncAutoExpired(idUserStr)

	var listStok []models.Stok
	if err := s.DB.Preload("Kategori").
		Where("id_user = ? AND status_stok = ?", idUser, "AKTIF").
		Order("id_stok desc").
		Find(&listStok).Error; err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"message": "Gagal mengambil data stok"})
		return
	}

	c.JSON(http.StatusOK, gin.H{
		"data": listStok,
	})
}

func (s *StokController) HapusStok(c *gin.Context) {
	idUser, ok := getAuthenticatedUserID(c)
	if !ok {
		return
	}
	idStok := c.Param("id")

	var stok models.Stok
	if err := s.DB.Where("id_stok = ? AND id_user = ?", idStok, idUser).First(&stok).Error; err != nil {
		c.JSON(http.StatusNotFound, gin.H{"message": "Stok tidak ditemukan"})
		return
	}

	if err := s.DB.Model(&stok).Update("status_stok", "SELESAI").Error; err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"message": "Gagal memindahkan stok ke riwayat"})
		return
	}

	var count int64
	s.DB.Model(&models.Riwayat{}).Where("id_stok = ?", stok.IDStok).Count(&count)
	if count == 0 {
		riwayat := models.Riwayat{
			IDStok:             stok.IDStok,
			TanggalDipindahkan: time.Now().Format("2006-01-02"),
			Keterangan:         "Dihapus manual (Selesai)",
		}
		if err := s.DB.Create(&riwayat).Error; err != nil {
			c.JSON(http.StatusInternalServerError, gin.H{"message": "Gagal mencatat ke tabel riwayat"})
			return
		}
	}

	c.JSON(http.StatusOK, gin.H{"message": "berhasil ditandai selesai"})
}

func (s *StokController) GetRiwayatStok(c *gin.Context) {
	idUser, ok := getAuthenticatedUserID(c)
	if !ok {
		return
	}
	idUserStr := fmt.Sprintf("%d", idUser)

	s.syncAutoExpired(idUserStr)

	var expiredRiwayat []models.Riwayat
	s.DB.Where("tanggal_dipindahkan < DATE_SUB(CURDATE(), INTERVAL 30 DAY)").Find(&expiredRiwayat)
	for _, r := range expiredRiwayat {
		s.DB.Delete(&r)
		s.DB.Where("id_stok = ?", r.IDStok).Delete(&models.Stok{})
	}

	var riwayatList []models.Riwayat
	if err := s.DB.Preload("Stok.Kategori").
		Joins("JOIN STOK ON STOK.id_stok = RIWAYAT.id_stok").
		Where("STOK.id_user = ?", idUser).
		Order("RIWAYAT.tanggal_dipindahkan DESC, RIWAYAT.id_riwayat DESC").
		Find(&riwayatList).Error; err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"message": "Gagal mengambil data riwayat"})
		return
	}

	hasil := make([]models.Stok, 0, len(riwayatList))
	for _, r := range riwayatList {
		hasil = append(hasil, r.Stok)
	}

	c.JSON(http.StatusOK, gin.H{"data": hasil})
}

func (s *StokController) UpdateStok(c *gin.Context) {
	idUser, ok := getAuthenticatedUserID(c)
	if !ok {
		return
	}
	idStok := c.Param("id")
	var existing models.Stok

	if err := s.DB.Where("id_stok = ? AND id_user = ?", idStok, idUser).First(&existing).Error; err != nil {
		c.JSON(http.StatusNotFound, gin.H{"message": "Stok tidak ditemukan"})
		return
	}

	var input models.Stok
	if err := c.ShouldBindJSON(&input); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"message": "Data tidak valid", "error": err.Error()})
		return
	}

	existing.IDKategori = input.IDKategori
	existing.NamaBahan = input.NamaBahan
	existing.TanggalMasuk = input.TanggalMasuk
	existing.TanggalPembusukan = input.TanggalPembusukan
	existing.Deskripsi = input.Deskripsi
	existing.Notifikasi3HariSebelum = input.Notifikasi3HariSebelum
	existing.Notifikasi1HariSebelum = input.Notifikasi1HariSebelum
	existing.NotifikasiHariPembusukan = input.NotifikasiHariPembusukan

	if err := s.DB.Save(&existing).Error; err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"message": "Gagal memperbarui stok"})
		return
	}

	c.JSON(http.StatusOK, gin.H{"message": "Stok berhasil diperbarui", "data": existing})
}

func (s *StokController) syncAutoExpired(idUser string) {
	var expiredStoks []models.Stok
	s.DB.Where("id_user = ? AND status_stok = ? AND CURDATE() > DATE_ADD(tanggal_pembusukan, INTERVAL 1 DAY)", idUser, "AKTIF").
		Find(&expiredStoks)

	today := time.Now().Format("2006-01-02")
	for _, item := range expiredStoks {
		s.DB.Model(&models.Stok{}).
			Where("id_stok = ?", item.IDStok).
			Update("status_stok", "TERABAIKAN")

		var count int64
		s.DB.Model(&models.Riwayat{}).Where("id_stok = ?", item.IDStok).Count(&count)
		if count == 0 {
			riwayat := models.Riwayat{
				IDStok:             item.IDStok,
				TanggalDipindahkan: today,
				Keterangan:         "Dialihkan otomatis oleh sistem (Terabaikan)",
			}
			s.DB.Create(&riwayat)
		}
	}
}

type TitikGrafik struct {
	Urutan    int     `json:"urutan"`
	Durasi    float64 `json:"durasi"`
	NamaBahan string  `json:"nama_bahan"`
}

func (s *StokController) GetStatistikStok(c *gin.Context) {
	idUser, ok := getAuthenticatedUserID(c)
	if !ok {
		return
	}
	idUserStr := fmt.Sprintf("%d", idUser)

	s.syncAutoExpired(idUserStr)

	var totalAktif, totalSelesai, totalTerabaikan int64

	s.DB.Model(&models.Stok{}).
		Where("id_user = ? AND status_stok = ? AND MONTH(tanggal_masuk) = MONTH(CURDATE()) AND YEAR(tanggal_masuk) = YEAR(CURDATE())", idUser, "AKTIF").
		Count(&totalAktif)

	s.DB.Table("RIWAYAT").
		Joins("JOIN STOK ON STOK.id_stok = RIWAYAT.id_stok").
		Where("STOK.id_user = ? AND STOK.status_stok = ? AND MONTH(RIWAYAT.tanggal_dipindahkan) = MONTH(CURDATE()) AND YEAR(RIWAYAT.tanggal_dipindahkan) = YEAR(CURDATE())", idUser, "SELESAI").
		Count(&totalSelesai)

	s.DB.Table("RIWAYAT").
		Joins("JOIN STOK ON STOK.id_stok = RIWAYAT.id_stok").
		Where("STOK.id_user = ? AND STOK.status_stok = ? AND MONTH(RIWAYAT.tanggal_dipindahkan) = MONTH(CURDATE()) AND YEAR(RIWAYAT.tanggal_dipindahkan) = YEAR(CURDATE())", idUser, "TERABAIKAN").
		Count(&totalTerabaikan)

	totalSemua := totalAktif + totalSelesai + totalTerabaikan

	type RowDurasi struct {
		NamaBahan          string `gorm:"column:nama_bahan"`
		NamaKategori       string `gorm:"column:nama_kategori"`
		TanggalPembusukan  string `gorm:"column:tanggal_pembusukan"`
		TanggalDipindahkan string `gorm:"column:tanggal_dipindahkan"`
	}

	var rows []RowDurasi
	s.DB.Table("RIWAYAT").
		Select("STOK.nama_bahan, KATEGORI.nama_kategori, STOK.tanggal_pembusukan, RIWAYAT.tanggal_dipindahkan").
		Joins("JOIN STOK ON STOK.id_stok = RIWAYAT.id_stok").
		Joins("JOIN KATEGORI ON KATEGORI.id_kategori = STOK.id_kategori").
		Where("STOK.id_user = ? AND STOK.status_stok = ? AND MONTH(RIWAYAT.tanggal_dipindahkan) = MONTH(CURDATE()) AND YEAR(RIWAYAT.tanggal_dipindahkan) = YEAR(CURDATE())", idUser, "SELESAI").
		Order("RIWAYAT.tanggal_dipindahkan ASC, RIWAYAT.id_riwayat ASC").
		Scan(&rows)

	grafikKategori := map[string][]TitikGrafik{
		"Sayuran": {},
		"Daging":  {},
		"Buah":    {},
		"Bumbu":   {},
	}

	var totalSisaHariSemua float64
	var jumlahSelesaiBulanIni int

	for _, r := range rows {
		if len(r.TanggalPembusukan) < 10 || len(r.TanggalDipindahkan) < 10 {
			continue
		}

		tglBusuk, err1 := time.Parse("2006-01-02", r.TanggalPembusukan[:10])
		tglPindah, err2 := time.Parse("2006-01-02", r.TanggalDipindahkan[:10])
		if err1 != nil || err2 != nil {
			continue
		}

		sisaHari := tglBusuk.Sub(tglPindah).Hours() / 24.0
		if sisaHari < 0 {
			sisaHari = 0
		}

		kat := r.NamaKategori
		list := grafikKategori[kat]
		list = append(list, TitikGrafik{
			Urutan:    len(list) + 1,
			Durasi:    sisaHari,
			NamaBahan: r.NamaBahan,
		})
		grafikKategori[kat] = list

		totalSisaHariSemua += sisaHari
		jumlahSelesaiBulanIni++
	}

	rataRataDurasi := 0.0
	if jumlahSelesaiBulanIni > 0 {
		rataRataDurasi = totalSisaHariSemua / float64(jumlahSelesaiBulanIni)
	}

	c.JSON(http.StatusOK, gin.H{
		"total_terinput":   totalSemua,
		"total_aktif":      totalAktif,
		"total_selesai":    totalSelesai,
		"total_terabaikan": totalTerabaikan,
		"rata_rata_durasi": rataRataDurasi,
		"grafik_kategori":  grafikKategori,
	})
}
