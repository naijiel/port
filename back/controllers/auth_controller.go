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
		statusCode := http.StatusBadRequest
		if err.Error() == "email sudah terdaftar" {
			statusCode = http.StatusConflict
		}
		ctx.JSON(statusCode, gin.H{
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

	user, isNewUser, err := c.authService.LoginWithGoogle(input)
	if err != nil {
		ctx.JSON(http.StatusUnauthorized, gin.H{
			"status":  "error",
			"message": err.Error(),
		})
		return
	}

	ctx.JSON(http.StatusOK, gin.H{
		"status":      "success",
		"message":     "Login Google berhasil",
		"is_new_user": isNewUser,
		"data":        user,
	})
}

func (c *AuthController) UpdateUsername(ctx *gin.Context) {
	var input struct {
		IdUser   uint   `json:"id_user" binding:"required"`
		Username string `json:"username" binding:"required"`
	}

	if err := ctx.ShouldBindJSON(&input); err != nil {
		ctx.JSON(http.StatusBadRequest, gin.H{
			"status":  "error",
			"message": "Data username tidak valid",
		})
		return
	}

	user, err := c.authService.UpdateUsername(input.IdUser, input.Username)
	if err != nil {
		ctx.JSON(http.StatusBadRequest, gin.H{
			"status":  "error",
			"message": err.Error(),
		})
		return
	}

	ctx.JSON(http.StatusOK, gin.H{
		"status":  "success",
		"message": "Username berhasil diperbarui",
		"data":    user,
	})
}

func (c *AuthController) UpdatePassword(ctx *gin.Context) {
	var input struct {
		IdUser      uint   `json:"id_user" binding:"required"`
		OldPassword string `json:"old_password"`
		NewPassword string `json:"new_password" binding:"required"`
	}

	if err := ctx.ShouldBindJSON(&input); err != nil {
		ctx.JSON(http.StatusBadRequest, gin.H{
			"status":  "error",
			"message": "Input kata sandi tidak valid",
		})
		return
	}

	if err := c.authService.UpdatePassword(input.IdUser, input.OldPassword, input.NewPassword); err != nil {
		ctx.JSON(http.StatusBadRequest, gin.H{
			"status":  "error",
			"message": err.Error(),
		})
		return
	}

	ctx.JSON(http.StatusOK, gin.H{
		"status":  "success",
		"message": "Kata sandi berhasil diperbarui",
	})
}
