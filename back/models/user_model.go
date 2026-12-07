package models

import (
	"strings"
	"time"

	"gorm.io/gorm"
)

type User struct {
	ID          uint      `gorm:"primaryKey;column:id_user" json:"id_user"`
	Username    string    `gorm:"type:varchar(100);unique;not null" json:"username"`
	Email       string    `gorm:"type:varchar(100);unique;not null" json:"email"`
	Password    string    `gorm:"type:varchar(255);not null" json:"-"`
	GoogleID    string    `gorm:"type:varchar(255)" json:"google_id,omitempty"`
	HasPassword bool      `gorm:"-" json:"has_password"`
	CreatedAt   time.Time `gorm:"autoCreateTime" json:"created_at"`
	UpdatedAt   time.Time `gorm:"autoUpdateTime" json:"updated_at"`
}

func (User) TableName() string {
	return "USER"
}

func (u *User) AfterFind(tx *gorm.DB) (err error) {
	u.HasPassword = strings.TrimSpace(u.Password) != ""
	return nil
}

type RegisterInput struct {
	Username string `json:"username" binding:"required"`
	Email    string `json:"email" binding:"required,email"`
	Password string `json:"password" binding:"required,min=6"`
}

type LoginInput struct {
	Email    string `json:"email" binding:"required,email"`
	Password string `json:"password" binding:"required"`
}

type GoogleLoginInput struct {
	IDToken string `json:"id_token" binding:"required"`
}
