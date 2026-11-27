package main

import (
	"back/config"
	"back/controllers"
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

	api := r.Group("/v1/auth")
	{
		api.POST("/register", authController.Register)
		api.POST("/login", authController.Login)
		api.POST("/google", authController.LoginWithGoogle)
	}

	stokController := controllers.NewStokController(db)
	v1Stok := r.Group("/v1/stok")
	{
		v1Stok.POST("", stokController.CreateStok)
		v1Stok.GET("", stokController.GetStokByUser)
		v1Stok.GET("/statistik", stokController.GetStatistikStok)
		v1Stok.GET("/riwayat", stokController.GetRiwayatStok)
		v1Stok.PUT("/:id", stokController.UpdateStok)
		v1Stok.PATCH("/:id/hapus", stokController.HapusStok)
	}

	r.Run("0.0.0.0:8080")
}

// package main

// import (
// 	"back/config"
// 	"back/controllers"
// 	"back/services"

// 	"github.com/gin-gonic/gin"
// )

// func CORSMiddleware() gin.HandlerFunc {
// 	return func(c *gin.Context) {
// 		c.Writer.Header().Set("Access-Control-Allow-Origin", "*")
// 		c.Writer.Header().Set("Access-Control-Allow-Credentials", "true")
// 		c.Writer.Header().Set("Access-Control-Allow-Headers", "Content-Type, Authorization")
// 		c.Writer.Header().Set("Access-Control-Allow-Methods", "POST, OPTIONS, GET, PUT, DELETE")

// 		if c.Request.Method == "OPTIONS" {
// 			c.AbortWithStatus(204)
// 			return
// 		}

// 		c.Next()
// 	}
// }

// func main() {
// 	// 1. Inisialisasi koneksi DB MySQL
// 	db := config.InitDB()

// 	// 2. Setup router Gin & CORS
// 	r := gin.Default()
// 	r.Use(CORSMiddleware())

// 	// 3. Inject dependency (DB -> Service -> Controller)
// 	authService := services.NewAuthService(db)
// 	authController := controllers.NewAuthController(authService)

// 	// 4. Routing Endpoint Auth
// 	api := r.Group("/v1/auth")
// 	{
// 		api.POST("/register", authController.Register)
// 		api.POST("/login", authController.Login)
// 	}

// 	// 5. Jalankan server di port 8080
// 	r.Run("0.0.0.0:8080")
// }