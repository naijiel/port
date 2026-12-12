package main

import (
	"os"

	"back/config"
	"back/controllers"
	"back/middleware"
	"back/services"

	"github.com/gin-gonic/gin"
)

func CORSMiddleware() gin.HandlerFunc {
	return func(c *gin.Context) {
		c.Writer.Header().Set("Access-Control-Allow-Origin", "*")
		c.Writer.Header().Set("Access-Control-Allow-Credentials", "true")
		c.Writer.Header().Set(
			"Access-Control-Allow-Headers",
			"Content-Type, Authorization",
		)
		c.Writer.Header().Set(
			"Access-Control-Allow-Methods",
			"POST, OPTIONS, GET, PUT, PATCH, DELETE",
		)

		if c.Request.Method == "OPTIONS" {
			c.AbortWithStatus(204)
			return
		}

		c.Next()
	}
}

func main() {
	db := config.InitDB()

	r := gin.Default()
	r.Use(CORSMiddleware())

	authService := services.NewAuthService(db)
	authController := controllers.NewAuthController(authService)

	// Endpoint Publik (tanpa token JWT)
	api := r.Group("/v1/auth")
	{
		api.POST("/register", authController.Register)
		api.POST("/login", authController.Login)
		api.POST("/google", authController.LoginWithGoogle)
	}

	// Endpoint Terproteksi (wajib membawa header Authorization: Bearer <token>)
	protectedAuth := r.Group("/v1/auth")
	protectedAuth.Use(middleware.AuthMiddleware())
	{
		protectedAuth.PUT("/username", authController.UpdateUsername)
		protectedAuth.PUT("/password", authController.UpdatePassword)
	}

	stokController := controllers.NewStokController(db)
	v1Stok := r.Group("/v1/stok")
	v1Stok.Use(middleware.AuthMiddleware())
	{
		v1Stok.POST("", stokController.CreateStok)
		v1Stok.GET("", stokController.GetStokByUser)
		v1Stok.GET("/statistik", stokController.GetStatistikStok)
		v1Stok.GET("/riwayat", stokController.GetRiwayatStok)
		v1Stok.PUT("/:id", stokController.UpdateStok)
		v1Stok.PATCH("/:id/hapus", stokController.HapusStok)
	}

	port := os.Getenv("PORT")
	if port == "" {
		port = "8080"
	}
	r.Run("0.0.0.0:" + port)
}
