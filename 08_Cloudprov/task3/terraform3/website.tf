# 1. Бакет — имя совпадает с доменом
resource "yandex_storage_bucket" "site" {
  bucket = "relroman.ru"

  anonymous_access_flags {
    read = true
    list = true
  }

  website {
    index_document = "index.html"
    error_document = "error.html"
  }

    https {
    certificate_id = "fpqss3cll7pa8kab30ds"
  }
}

# 2. Статическая страница
resource "yandex_storage_object" "index" {
  bucket       = yandex_storage_bucket.site.bucket
  key          = "index.html"
  source       = "${path.module}/site/index.html"
  acl          = "public-read"
  content_type = "text/html"
}

resource "yandex_storage_object" "site_image" {
  bucket       = yandex_storage_bucket.site.bucket
  key          = "cat.jpg"
  source       = "${path.module}/site/cat.jpg"
  acl          = "public-read"
  content_type = "image/jpeg"
}
