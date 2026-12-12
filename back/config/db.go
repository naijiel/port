package config

import (
	"fmt"
	"log"
	"os"

	"back/models"

	"github.com/joho/godotenv"
	"gorm.io/driver/mysql"
	"gorm.io/gorm"
)

func getEnv(key, fallback string) string {
	if value := os.Getenv(key); value != "" {
		return value
	}
	return fallback
}

func InitDB() *gorm.DB {
	// Muat file .env agar variabel environment terbaca
	if err := godotenv.Load(); err != nil {
		log.Println("Info: File .env tidak ditemukan, menggunakan environment default")
	}

	dbUser := getEnv("DB_USER", "root")
	dbPass := getEnv("DB_PASS", "")
	dbHost := getEnv("DB_HOST", "127.0.0.1")
	dbPort := getEnv("DB_PORT", "3306")

	// Pilih database utama atau testing berdasarkan APP_ENV di .env
	appEnv := getEnv("APP_ENV", "main")
	dbName := getEnv("DB_NAME_MAIN", "sisain")
	if appEnv == "test" {
		dbName = getEnv("DB_NAME_TEST", "sisain_test")
	}

	dsn := fmt.Sprintf("%s:%s@tcp(%s:%s)/%s?charset=utf8mb4&parseTime=True&loc=Local",
		dbUser, dbPass, dbHost, dbPort, dbName,
	)

	db, err := gorm.Open(mysql.Open(dsn), &gorm.Config{
		DisableForeignKeyConstraintWhenMigrating: true,
	})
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

	log.Printf("Berhasil terhubung ke database MySQL: %s (Mode: %s)\n", dbName, appEnv)
	return db
}
