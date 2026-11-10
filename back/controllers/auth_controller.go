package controllers

import (
	"back/models"
	"back/services"
	"net/http"

	"github.com/gin-gonic/gin"
)

type AuthController struct {
	authService services.AuthService
}

func NewAuthController(authService services.AuthService) *AuthController {
	return &AuthController{
		authService: authService,
	}
}

func (c *AuthController) Register(ctx *gin.Context) {
	var input models.RegisterInput

	if err := ctx.ShouldBindJSON(&input); err != nil {
		ctx.JSON(http.StatusBadRequest, gin.H{
			"status":  "error",
			"message": "Username, email, dan password tidak valid",
		})
		return
	}

	user, err := c.authService.Register(input)
	if err != nil {
		ctx.JSON(http.StatusBadRequest, gin.H{
			"status":  "error",
			"message": err.Error(),
		})
		return
	}

	ctx.JSON(http.StatusCreated, gin.H{
		"status":  "success",
		"message": "Registrasi berhasil",
		"data":    user,
	})
}

func (c *AuthController) Login(ctx *gin.Context) {
	var input models.LoginInput

	if err := ctx.ShouldBindJSON(&input); err != nil {
		ctx.JSON(http.StatusBadRequest, gin.H{
			"status":  "error",
			"message": "Email atau password tidak valid",
		})
		return
	}

	user, err := c.authService.Login(input)
	if err != nil {
		ctx.JSON(http.StatusUnauthorized, gin.H{
			"status":  "error",
			"message": err.Error(),
		})
		return
	}

	ctx.JSON(http.StatusOK, gin.H{
		"status":  "success",
		"message": "Login berhasil",
		"data":    user,
	})
}

func (c *AuthController) LoginWithGoogle(ctx *gin.Context) {
	var input models.GoogleLoginInput

	if err := ctx.ShouldBindJSON(&input); err != nil {
		ctx.JSON(http.StatusBadRequest, gin.H{
			"status":  "error",
			"message": "Data Google tidak valid",
		})
		return
	}

	user, err := c.authService.LoginWithGoogle(input)
	if err != nil {
		ctx.JSON(http.StatusUnauthorized, gin.H{
			"status":  "error",
			"message": err.Error(),
		})
		return
	}

	ctx.JSON(http.StatusOK, gin.H{
		"status":  "success",
		"message": "Login Google berhasil",
		"data":    user,
	})
}


// package controllers

// import (
// 	"back/models"
// 	"back/services"
// 	"net/http"

// 	"github.com/gin-gonic/gin"
// )

// type AuthController struct {
// 	authService services.AuthService
// }

// func NewAuthController(authService services.AuthService) *AuthController {
// 	return &AuthController{
// 		authService: authService,
// 	}
// }

// func (c *AuthController) Register(ctx *gin.Context) {
// 	var input models.RegisterInput

// 	if err := ctx.ShouldBindJSON(&input); err != nil {
// 		ctx.JSON(http.StatusBadRequest, gin.H{
// 			"status":  "error",
// 			"message": "Username, email, dan password tidak valid",
// 		})
// 		return
// 	}

// 	user, err := c.authService.Register(input)
// 	if err != nil {
// 		ctx.JSON(http.StatusBadRequest, gin.H{
// 			"status":  "error",
// 			"message": err.Error(),
// 		})
// 		return
// 	}

// 	ctx.JSON(http.StatusCreated, gin.H{
// 		"status":  "success",
// 		"message": "Registrasi berhasil",
// 		"data":    user,
// 	})
// }

// func (c *AuthController) Login(ctx *gin.Context) {
// 	var input models.LoginInput

// 	if err := ctx.ShouldBindJSON(&input); err != nil {
// 		ctx.JSON(http.StatusBadRequest, gin.H{
// 			"status":  "error",
// 			"message": "Email atau password tidak valid",
// 		})
// 		return
// 	}

// 	user, err := c.authService.Login(input)
// 	if err != nil {
// 		ctx.JSON(http.StatusUnauthorized, gin.H{
// 			"status":  "error",
// 			"message": err.Error(),
// 		})
// 		return
// 	}

// 	ctx.JSON(http.StatusOK, gin.H{
// 		"status":  "success",
// 		"message": "Login berhasil",
// 		"data":    user,
// 	})
// }