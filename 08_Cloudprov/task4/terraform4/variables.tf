variable "yc_cloud_id" {
  description = "ID облака Yandex Cloud"
  type        = string
  default     = "b1g9ltpnld3i2scko10m"
}

variable "yc_folder_id" {
  description = "ID каталога Yandex Cloud"
  type        = string
  default     = "b1gkthj4hud7k4fp6ben"
}

variable "yc_zone" {
  description = "Зона доступности"
  type        = string
  default     = "ru-central1-a"
}

variable "yc_service_account_id" {
  description = "ID сервисного аккаунта Yandex Cloud"
  type        = string
  default     = "ajev5dqrl61dhoqcpbk0"
}

variable "db_password" {
  description = "Пароль БД"
  type      = string
  sensitive = true
}
