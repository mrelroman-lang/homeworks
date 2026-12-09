resource "yandex_kms_symmetric_key" "bucket_key" {
  name                = "task3-bucket-key2"
  description         = "Ключ для шифрования бакета Object Storage (задание 3)"
  default_algorithm   = "AES_256"
  rotation_period     = "876h"
  deletion_protection = true 
}
