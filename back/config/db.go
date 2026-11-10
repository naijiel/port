package config

import (
	"log"

	"back/models"

	"gorm.io/driver/mysql"
	"gorm.io/gorm"
)

func InitDB() *gorm.DB {
	dsn := "root:@tcp(127.0.0.1:3306)/sisain?charset=utf8mb4&parseTime=True&loc=Local"

	db, err := gorm.Open(mysql.Open(dsn), &gorm.Config{})
	if err != nil {
		log.Fatal("Gagal konek ke database MySQL:", err)
	}

	sqlDB, err := db.DB()
	if err != nil {
		log.Fatal("Gagal mendapatkan koneksi database:", err)
	}

	if err := sqlDB.Ping(); err != nil {
		log.Fatal("MySQL tidak dapat diakses:", err)
	}

	if err := db.AutoMigrate(&models.User{}); err != nil {
		log.Fatal("Gagal migrasi tabel USER:", err)
	}

	log.Println("Berhasil terhubung ke database MySQL")
	log.Println("Database: sisain")
	log.Println("Tabel: USER")

	return db
}


// package config

// import (
// 	"log"

// 	"back/models"

// 	"gorm.io/driver/mysql"
// 	"gorm.io/gorm"
// )

// func InitDB() *gorm.DB {
// 	dsn := "root:@tcp(127.0.0.1:3306)/sisain?charset=utf8mb4&parseTime=True&loc=Local"

// 	db, err := gorm.Open(mysql.Open(dsn), &gorm.Config{})
// 	if err != nil {
// 		log.Fatal("Gagal konek ke database MySQL:", err)
// 	}

// 	if err := db.AutoMigrate(&models.User{}); err != nil {
// 		log.Fatal("Gagal migrasi tabel USER:", err)
// 	}

// 	log.Println("Berhasil terhubung ke database MySQL")

// 	return db
// }