// package services
package services

import (
	"context"
	"crypto/rand"
	"encoding/hex"
	"errors"
	"fmt"
	"strings"

	"back/models"

	"golang.org/x/crypto/bcrypt"
	"google.golang.org/api/idtoken"
	"gorm.io/gorm"
)

type AuthService interface {
	Register(input models.RegisterInput) (models.User, error)
	Login(input models.LoginInput) (models.User, error)
	LoginWithGoogle(input models.GoogleLoginInput) (models.User, error)
}

type authService struct {
	db *gorm.DB
}

func NewAuthService(db *gorm.DB) AuthService {
	return &authService{
		db: db,
	}
}

// ============================================================
// REGISTER
// ============================================================

func (s *authService) Register(input models.RegisterInput) (models.User, error) {
	input.Username = strings.TrimSpace(input.Username)
	input.Email = strings.TrimSpace(input.Email)

	if input.Username == "" {
		return models.User{}, errors.New("username wajib diisi")
	}

	if input.Email == "" {
		return models.User{}, errors.New("email wajib diisi")
	}

	if input.Password == "" {
		return models.User{}, errors.New("password wajib diisi")
	}

	var existingUser models.User

	err := s.db.
		Where("email = ?", input.Email).
		First(&existingUser).Error

	if err == nil {
		return models.User{}, errors.New("email sudah terdaftar")
	}

	if !errors.Is(err, gorm.ErrRecordNotFound) {
		return models.User{}, errors.New("gagal mengecek email")
	}

	err = s.db.
		Where("username = ?", input.Username).
		First(&existingUser).Error

	if err == nil {
		return models.User{}, errors.New("username sudah terdaftar")
	}

	if !errors.Is(err, gorm.ErrRecordNotFound) {
		return models.User{}, errors.New("gagal mengecek username")
	}

	passwordHash, err := bcrypt.GenerateFromPassword(
		[]byte(input.Password),
		bcrypt.DefaultCost,
	)
	if err != nil {
		return models.User{}, errors.New("gagal mengenkripsi password")
	}

	user := models.User{
		Username: input.Username,
		Email:    input.Email,
		Password: string(passwordHash),
	}

	if err := s.db.Create(&user).Error; err != nil {
		return models.User{}, errors.New("gagal menyimpan user ke database")
	}

	// Jangan pernah mengirim password ke response.
	user.Password = ""

	return user, nil
}

// ============================================================
// LOGIN
// ============================================================

func (s *authService) Login(input models.LoginInput) (models.User, error) {
	input.Email = strings.TrimSpace(input.Email)

	if input.Email == "" {
		return models.User{}, errors.New("email wajib diisi")
	}

	if input.Password == "" {
		return models.User{}, errors.New("password wajib diisi")
	}

	var user models.User

	err := s.db.
		Where("email = ?", input.Email).
		First(&user).Error

	if err != nil {
		return models.User{}, errors.New("email atau password salah")
	}

	err = bcrypt.CompareHashAndPassword(
		[]byte(user.Password),
		[]byte(input.Password),
	)
	if err != nil {
		return models.User{}, errors.New("email atau password salah")
	}

	// Jangan pernah mengirim password ke response.
	user.Password = ""

	return user, nil
}

// ============================================================
// GOOGLE LOGIN / REGISTER
// ============================================================

func (s *authService) LoginWithGoogle(
	input models.GoogleLoginInput,
) (models.User, error) {

	input.IDToken = strings.TrimSpace(input.IDToken)

	if input.IDToken == "" {
		return models.User{}, errors.New("Google ID token wajib diisi")
	}

	// ----------------------------------------------------------
	// 1. Verifikasi ID Token ke Google
	// ----------------------------------------------------------

	const googleClientID =
		"1042097971776-k5i95an41dcpstk7rbteinmok3e1b5tp.apps.googleusercontent.com"

	payload, err := idtoken.Validate(
		context.Background(),
		input.IDToken,
		googleClientID,
	)

	if err != nil {
		return models.User{}, errors.New("Google ID token tidak valid")
	}

	// ----------------------------------------------------------
	// 2. Ambil informasi dari token Google
	// ----------------------------------------------------------

	googleID := payload.Subject

	email, ok := payload.Claims["email"].(string)
	if !ok || strings.TrimSpace(email) == "" {
		return models.User{}, errors.New("email Google tidak ditemukan")
	}

	email = strings.TrimSpace(email)

	// Pastikan email Google sudah diverifikasi.
	emailVerified, ok := payload.Claims["email_verified"].(bool)
	if !ok || !emailVerified {
		return models.User{}, errors.New("email Google belum diverifikasi")
	}

	// Ambil nama dari Google.
	// Kalau tidak ada, gunakan bagian sebelum @ pada email.
	username := ""

	if name, ok := payload.Claims["name"].(string); ok {
		username = strings.TrimSpace(name)
	}

	if username == "" {
		username = strings.Split(email, "@")[0]
	}

	// ----------------------------------------------------------
	// 3. Cari user berdasarkan Google ID
	// ----------------------------------------------------------

	var user models.User

	err = s.db.
		Where("google_id = ?", googleID).
		First(&user).Error

	if err == nil {
		user.Password = ""
		return user, nil
	}

	if !errors.Is(err, gorm.ErrRecordNotFound) {
		return models.User{}, errors.New("gagal mencari akun Google")
	}

	// ----------------------------------------------------------
	// 4. Kalau belum ada Google ID, cari berdasarkan email
	// ----------------------------------------------------------

	err = s.db.
		Where("email = ?", email).
		First(&user).Error

	if err == nil {
		// User dengan email tersebut sudah ada.
		// Hubungkan akun tersebut dengan Google.
		user.GoogleID = googleID

		if err := s.db.Save(&user).Error; err != nil {
			return models.User{}, errors.New(
				"gagal menghubungkan akun dengan Google",
			)
		}

		user.Password = ""

		return user, nil
	}

	if !errors.Is(err, gorm.ErrRecordNotFound) {
		return models.User{}, errors.New("gagal mencari email user")
	}

	// ----------------------------------------------------------
	// 5. User belum ada → buat user baru
	// ----------------------------------------------------------

	username = s.generateUniqueUsername(username)

	// Password tetap diperlukan karena kolom password di database
	// sekarang memiliki constraint NOT NULL.
	randomPassword, err := generateRandomPassword()
	if err != nil {
		return models.User{}, errors.New(
			"gagal membuat akun Google",
		)
	}

	passwordHash, err := bcrypt.GenerateFromPassword(
		[]byte(randomPassword),
		bcrypt.DefaultCost,
	)
	if err != nil {
		return models.User{}, errors.New(
			"gagal mengenkripsi password Google",
		)
	}

	user = models.User{
		Username: username,
		Email:    email,
		Password: string(passwordHash),
		GoogleID:  googleID,
	}

	if err := s.db.Create(&user).Error; err != nil {
		return models.User{}, errors.New(
			"gagal membuat user Google",
		)
	}

	// Jangan pernah mengirim password ke response.
	user.Password = ""

	return user, nil
}

// ============================================================
// GENERATE UNIQUE USERNAME
// ============================================================

func (s *authService) generateUniqueUsername(
	baseUsername string,
) string {

	baseUsername = strings.TrimSpace(baseUsername)

	if baseUsername == "" {
		baseUsername = "user"
	}

	username := baseUsername
	counter := 1

	for {
		var existingUser models.User

		err := s.db.
			Where("username = ?", username).
			First(&existingUser).Error

		if errors.Is(err, gorm.ErrRecordNotFound) {
			return username
		}

		username = fmt.Sprintf("%s%d", baseUsername, counter)
		counter++
	}
}

// ============================================================
// RANDOM PASSWORD
// ============================================================

func generateRandomPassword() (string, error) {
	bytes := make([]byte, 32)

	if _, err := rand.Read(bytes); err != nil {
		return "", err
	}

	return hex.EncodeToString(bytes), nil
}



// import (
// 	"back/models"
// 	"errors"
// 	"strings"

// 	"golang.org/x/crypto/bcrypt"
// 	"gorm.io/gorm"
// )

// type AuthService interface {
// 	Register(input models.RegisterInput) (models.User, error)
// 	Login(input models.LoginInput) (models.User, error)
// 	LoginWithGoogle(input models.GoogleLoginInput) (models.User, error)
// }

// type authService struct {
// 	db *gorm.DB
// }

// func NewAuthService(db *gorm.DB) AuthService {
// 	return &authService{
// 		db: db,
// 	}
// }

// func (s *authService) Register(input models.RegisterInput) (models.User, error) {
// 	input.Username = strings.TrimSpace(input.Username)
// 	input.Email = strings.TrimSpace(input.Email)

// 	if input.Username == "" {
// 		return models.User{}, errors.New("username wajib diisi")
// 	}

// 	if input.Email == "" {
// 		return models.User{}, errors.New("email wajib diisi")
// 	}

// 	if input.Password == "" {
// 		return models.User{}, errors.New("password wajib diisi")
// 	}

// 	var existingUser models.User

// 	err := s.db.
// 		Where("email = ?", input.Email).
// 		First(&existingUser).Error

// 	if err == nil {
// 		return models.User{}, errors.New("email sudah terdaftar")
// 	}

// 	if !errors.Is(err, gorm.ErrRecordNotFound) {
// 		return models.User{}, errors.New("gagal mengecek email")
// 	}

// 	passwordHash, err := bcrypt.GenerateFromPassword(
// 		[]byte(input.Password),
// 		bcrypt.DefaultCost,
// 	)
// 	if err != nil {
// 		return models.User{}, errors.New("gagal mengenkripsi password")
// 	}

// 	user := models.User{
// 		Username: input.Username,
// 		Email:    input.Email,
// 		Password: string(passwordHash),
// 	}

// 	if err := s.db.Create(&user).Error; err != nil {
// 		return models.User{}, errors.New("gagal menyimpan user ke database")
// 	}

// 	// Jangan pernah mengirim password ke response.
// 	user.Password = ""

// 	return user, nil
// }

// func (s *authService) Login(input models.LoginInput) (models.User, error) {
// 	input.Email = strings.TrimSpace(input.Email)

// 	if input.Email == "" {
// 		return models.User{}, errors.New("email wajib diisi")
// 	}

// 	if input.Password == "" {
// 		return models.User{}, errors.New("password wajib diisi")
// 	}

// 	var user models.User

// 	err := s.db.
// 		Where("email = ?", input.Email).
// 		First(&user).Error

// 	if err != nil {
// 		return models.User{}, errors.New("email atau password salah")
// 	}

// 	err = bcrypt.CompareHashAndPassword(
// 		[]byte(user.Password),
// 		[]byte(input.Password),
// 	)
// 	if err != nil {
// 		return models.User{}, errors.New("email atau password salah")
// 	}

// 	// Jangan pernah mengirim password ke response.
// 	user.Password = ""

// 	return user, nil
// }

// func (s *authService) LoginWithGoogle(input models.GoogleLoginInput) (models.User, error) {
// 	// Implementasi final menunggu model/config Google.
// 	return models.User{}, errors.New("Google Sign-In belum dikonfigurasi")
// }



// package services

// import (
// 	"back/models"
// 	"errors"
// 	"strings"

// 	"golang.org/x/crypto/bcrypt"
// 	"gorm.io/gorm"
// )

// type AuthService interface {
// 	Register(input models.RegisterInput) (models.User, error)
// 	Login(input models.LoginInput) (models.User, error)
// }

// type authService struct {
// 	db *gorm.DB
// }

// func NewAuthService(db *gorm.DB) AuthService {
// 	return &authService{
// 		db: db,
// 	}
// }

// func (s *authService) Register(input models.RegisterInput) (models.User, error) {
// 	input.Username = strings.TrimSpace(input.Username)
// 	input.Email = strings.TrimSpace(input.Email)

// 	// Cek email
// 	var existingUser models.User

// 	err := s.db.
// 		Where("email = ?", input.Email).
// 		First(&existingUser).Error

// 	if err == nil {
// 		return models.User{}, errors.New("email sudah terdaftar")
// 	}

// 	if !errors.Is(err, gorm.ErrRecordNotFound) {
// 		return models.User{}, errors.New("gagal mengecek email")
// 	}

// 	// Hash password
// 	passwordHash, err := bcrypt.GenerateFromPassword(
// 		[]byte(input.Password),
// 		bcrypt.DefaultCost,
// 	)

// 	if err != nil {
// 		return models.User{}, errors.New("gagal mengenkripsi password")
// 	}

// 	// Buat user
// 	user := models.User{
// 		Username: input.Username,
// 		Email:    input.Email,
// 		Password: string(passwordHash),
// 	}

// 	// INSERT ke database
// 	if err := s.db.Create(&user).Error; err != nil {
// 		return models.User{}, errors.New("gagal menyimpan user ke database")
// 	}

// 	// Jangan kirim password ke Flutter
// 	user.Password = ""

// 	return user, nil
// }

// func (s *authService) Login(input models.LoginInput) (models.User, error) {
// 	var user models.User

// 	input.Email = strings.TrimSpace(input.Email)

// 	// Cari user berdasarkan email
// 	err := s.db.
// 		Where("email = ?", input.Email).
// 		First(&user).Error

// 	if err != nil {
// 		return models.User{}, errors.New("email atau password salah")
// 	}

// 	// Cocokkan password
// 	err = bcrypt.CompareHashAndPassword(
// 		[]byte(user.Password),
// 		[]byte(input.Password),
// 	)

// 	if err != nil {
// 		return models.User{}, errors.New("email atau password salah")
// 	}

// 	// Jangan kirim password hash
// 	user.Password = ""

// 	return user, nil
// }