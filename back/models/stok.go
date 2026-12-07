package models

type Kategori struct {
	IDKategori   uint   `gorm:"primaryKey;column:id_kategori;autoIncrement" json:"id_kategori"`
	NamaKategori string `gorm:"column:nama_kategori;type:varchar(50);not null" json:"nama_kategori"`
}

func (Kategori) TableName() string {
	return "KATEGORI"
}

type Stok struct {
	IDStok                   uint     `gorm:"primaryKey;column:id_stok;autoIncrement" json:"id_stok"`
	IDUser                   uint     `gorm:"column:id_user;not null" json:"id_user"`
	IDKategori               uint     `gorm:"column:id_kategori;not null" json:"id_kategori"`
	Kategori                 Kategori `gorm:"foreignKey:IDKategori;references:IDKategori" json:"kategori,omitempty"`
	NamaBahan                string   `gorm:"column:nama_bahan;type:varchar(100);not null" json:"nama_bahan"`
	TanggalMasuk             string   `gorm:"column:tanggal_masuk;type:date;not null" json:"tanggal_masuk"`
	TanggalPembusukan        string   `gorm:"column:tanggal_pembusukan;type:date;not null" json:"tanggal_pembusukan"`
	Deskripsi                string   `gorm:"column:deskripsi;type:text" json:"deskripsi"`
	Notifikasi3HariSebelum   bool     `gorm:"column:notifikasi_3_hari_sebelum;not null;default:false" json:"notifikasi_3_hari_sebelum"`
	Notifikasi1HariSebelum   bool     `gorm:"column:notifikasi_1_hari_sebelum;default:true" json:"notifikasi_1_hari_sebelum"`
	NotifikasiHariPembusukan bool     `gorm:"column:notifikasi_hari_pembusukan;not null;default:false" json:"notifikasi_hari_pembusukan"`
	StatusStok               string   `gorm:"column:status_stok;type:varchar(20);not null;default:'AKTIF'" json:"status_stok"`
}

func (Stok) TableName() string {
	return "STOK"
}