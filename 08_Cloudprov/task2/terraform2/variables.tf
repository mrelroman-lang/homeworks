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

variable "nat_image_id" {
  description = "ID образа для NAT-инстанса"
  type        = string
  default     = "fd80mrhj8fl2oe87o4e1"
}

variable "bucket_name" {
  description = "Имя бакета"
  type        = string
  default     = "mrelroman-lang-05-12-2026"
}
