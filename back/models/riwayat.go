package models

type Riwayat struct {
	IDRiwayat          uint   `gorm:"column:id_riwayat;primaryKey;autoIncrement" json:"id_riwayat"`
	IDStok             uint   `gorm:"column:id_stok;not null" json:"id_stok"`
	TanggalDipindahkan string `gorm:"column:tanggal_dipindahkan;type:date;not null" json:"tanggal_dipindahkan"`
	Keterangan         string `gorm:"column:keterangan;type:text" json:"keterangan"`
	Stok               Stok   `gorm:"foreignKey:IDStok;references:IDStok" json:"stok"`
}

func (Riwayat) TableName() string {
	return "RIWAYAT"
}
