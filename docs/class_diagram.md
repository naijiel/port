# Class Diagram — SisaIn (Backend)

Class diagram untuk entitas utama **`User`**, **`Stok`**, dan **`Riwayat`**, dengan method yang disamakan dengan fungsi pada controller dan service backend.

```mermaid
classDiagram
    direction LR

    class User {
        +ID: uint
        +Username: string
        +Email: string
        +Password: string
        +GoogleID: string
        +Register()
        +Login()
        +LoginWithGoogle()
        +UpdateUsername()
        +UpdatePassword()
    }

    class Stok {
        +IDStok: uint
        +IDUser: uint
        +IDKategori: uint
        +NamaBahan: string
        +TanggalMasuk: string
        +TanggalPembusukan: string
        +Deskripsi: string
        +Notifikasi3HariSebelum: bool
        +NotifikasiHariPembusukan: bool
        +StatusStok: string
        +CreateStok()
        +GetStokByUser()
        +UpdateStok()
        +HapusStok()
        +GetStatistikStok()
    }

    class Riwayat {
        +IDRiwayat: uint
        +IDStok: uint
        +TanggalDipindahkan: string
        +Keterangan: string
        +GetRiwayatStok()
    }

    User "1" --> "0..*" Stok : memiliki
    Stok "1" --> "0..1" Riwayat : dicatat ke
```

## Referensi Implementasi

| Class | Model | Method / Fungsi Terkait |
| :--- | :--- | :--- |
| `User` | [`back/models/user_model.go`](../back/models/user_model.go) | `Register`, `Login`, `LoginWithGoogle`, `UpdateUsername`, `UpdatePassword` ([`auth_controller.go`](../back/controllers/auth_controller.go) & [`auth_service.go`](../back/services/auth_service.go)) |
| `Stok` | [`back/models/stok.go`](../back/models/stok.go) | `CreateStok`, `GetStokByUser`, `UpdateStok`, `HapusStok`, `GetStatistikStok` ([`stok_controller.go`](../back/controllers/stok_controller.go)) |
| `Riwayat` | [`back/models/riwayat.go`](../back/models/riwayat.go) | `GetRiwayatStok` ([`stok_controller.go`](../back/controllers/stok_controller.go)) |
