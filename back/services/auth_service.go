package services

import (
	"context"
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
	LoginWithGoogle(input models.GoogleLoginInput) (models.User, bool, error)
	UpdateUsername(idUser uint, newUsername string) (models.User, error)
	UpdatePassword(idUser uint, oldPassword, newPassword string) error
}

type authService struct {
	db *gorm.DB
}

func NewAuthService(db *gorm.DB) AuthService {
	return &authService{
		db: db,
	}
}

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

	user.Password = ""

	return user, nil
}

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

	// Jika akun dibuat lewat Google dan belum pernah menambahkan password manual
	if strings.TrimSpace(user.Password) == "" {
		return models.User{}, errors.New("akun ini terdaftar menggunakan Google, silakan masuk dengan Google atau atur kata sandi di Profil")
	}

	err = bcrypt.CompareHashAndPassword(
		[]byte(user.Password),
		[]byte(input.Password),
	)
	if err != nil {
		return models.User{}, errors.New("email atau password salah")
	}

	user.Password = ""

	return user, nil
}

func (s *authService) LoginWithGoogle(
	input models.GoogleLoginInput,
) (models.User, bool, error) {

	input.IDToken = strings.TrimSpace(input.IDToken)

	if input.IDToken == "" {
		return models.User{}, false, errors.New("Google ID token wajib diisi")
	}

	const googleClientID =
		"1042097971776-k5i95an41dcpstk7rbteinmok3e1b5tp.apps.googleusercontent.com"

	payload, err := idtoken.Validate(
		context.Background(),
		input.IDToken,
		googleClientID,
	)

	if err != nil {
		return models.User{}, false, errors.New("Google ID token tidak valid")
	}

	googleID := payload.Subject

	email, ok := payload.Claims["email"].(string)
	if !ok || strings.TrimSpace(email) == "" {
		return models.User{}, false, errors.New("email Google tidak ditemukan")
	}

	email = strings.TrimSpace(email)

	emailVerified, ok := payload.Claims["email_verified"].(bool)
	if !ok || !emailVerified {
		return models.User{}, false, errors.New("email Google belum diverifikasi")
	}

	username := ""

	if name, ok := payload.Claims["name"].(string); ok {
		username = strings.TrimSpace(name)
	}

	if username == "" {
		username = strings.Split(email, "@")[0]
	}

	var user models.User

	// 1. Cek berdasarkan Google ID (sudah pernah terhubung)
	err = s.db.
		Where("google_id = ?", googleID).
		First(&user).Error

	if err == nil {
		user.Password = ""
		return user, false, nil // isNewUser = false
	}

	if !errors.Is(err, gorm.ErrRecordNotFound) {
		return models.User{}, false, errors.New("gagal mencari akun Google")
	}

	// 2. Cek berdasarkan email (sudah pernah daftar manual, lalu masuk pakai Google)
	err = s.db.
		Where("email = ?", email).
		First(&user).Error

	if err == nil {
		user.GoogleID = googleID

		if err := s.db.Save(&user).Error; err != nil {
			return models.User{}, false, errors.New(
				"gagal menghubungkan akun dengan Google",
			)
		}

		user.Password = ""

		return user, false, nil // isNewUser = false
	}

	if !errors.Is(err, gorm.ErrRecordNotFound) {
		return models.User{}, false, errors.New("gagal mencari email user")
	}

	// 3. Akun benar-benar baru: buat tanpa password acak (Password dikosongkan)
	username = s.generateUniqueUsername(username)

	user = models.User{
		Username: username,
		Email:    email,
		Password: "",
		GoogleID: googleID,
	}

	if err := s.db.Create(&user).Error; err != nil {
		return models.User{}, false, errors.New(
			"gagal membuat user Google",
		)
	}

	user.Password = ""

	return user, true, nil // isNewUser = true
}

func (s *authService) UpdateUsername(idUser uint, newUsername string) (models.User, error) {
	newUsername = strings.TrimSpace(newUsername)
	if newUsername == "" {
		return models.User{}, errors.New("username baru wajib diisi")
	}

	var user models.User
	if err := s.db.First(&user, idUser).Error; err != nil {
		return models.User{}, errors.New("user tidak ditemukan")
	}

	var existing models.User
	err := s.db.Where("username = ? AND id_user != ?", newUsername, idUser).First(&existing).Error
	if err == nil {
		return models.User{}, errors.New("username sudah digunakan akun lain")
	}

	user.Username = newUsername
	if err := s.db.Save(&user).Error; err != nil {
		return models.User{}, errors.New("gagal memperbarui username")
	}

	user.Password = ""
	return user, nil
}

func (s *authService) UpdatePassword(idUser uint, oldPassword, newPassword string) error {
	if newPassword == "" {
		return errors.New("password baru wajib diisi")
	}
	if len(newPassword) < 6 {
		return errors.New("password baru minimal 6 karakter")
	}

	var user models.User
	if err := s.db.First(&user, idUser).Error; err != nil {
		return errors.New("user tidak ditemukan")
	}

	// Jika user sudah punya password sebelumnya, wajib verifikasi oldPassword
	if strings.TrimSpace(user.Password) != "" {
		if oldPassword == "" {
			return errors.New("kata sandi lama wajib diisi")
		}
		if err := bcrypt.CompareHashAndPassword([]byte(user.Password), []byte(oldPassword)); err != nil {
			return errors.New("kata sandi lama tidak sesuai")
		}
	}

	passwordHash, err := bcrypt.GenerateFromPassword([]byte(newPassword), bcrypt.DefaultCost)
	if err != nil {
		return errors.New("gagal mengenkripsi kata sandi baru")
	}

	user.Password = string(passwordHash)
	if err := s.db.Save(&user).Error; err != nil {
		return errors.New("gagal menyimpan kata sandi baru")
	}

	return nil
}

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
