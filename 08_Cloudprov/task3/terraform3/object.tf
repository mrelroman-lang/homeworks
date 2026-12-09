resource "yandex_storage_object" "image" {
  bucket       = yandex_storage_bucket.public.bucket
  key          = "cat.jpg"
  source       = "${path.module}/files/cat.jpg"
  acl          = "public-read"
  content_type = "image/jpeg"
}
