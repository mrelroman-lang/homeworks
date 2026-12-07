# 1. Ресурсы VPC network - в файлe network.tf

# 2. Публичная группа виртуальных машин Instanses - в отдельном файле instance-group.tf

# 3. Вывод данных для подключения в отдельный файл outputs.tf 

# Задание из 15.2.md
# 4. Создание бакета с использованием IAM-токена

resource "yandex_storage_bucket" "public" {
  bucket    = var.bucket_name
  folder_id = var.yc_folder_id
}

resource "yandex_storage_object" "image" {
  bucket = yandex_storage_bucket.public.bucket
  key    = "cat.jpg"
  source = "${path.module}/files/cat.jpg"
  acl    = "public-read"
  content_type = "image/jpeg"
}
