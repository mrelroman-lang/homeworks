# Домашнее задание к занятию «Вычислительные мощности. Балансировщики нагрузки»

## Задание 1. Yandex Cloud

Создать бакет Object Storage и разместить в нём файл с картинкой:

Добавим в ![main.tf](./terraform2/main.tf)  блок для backet


```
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
``` 

**Сделать файл доступным из интернета.**

![](./assets/1.png)

**Создать группу ВМ в public подсети фиксированного размера с шаблоном LAMP и веб-страницей, содержащей ссылку на картинку из бакета:**

![](./assets/6.png)

**Создать Instance Group с тремя ВМ и шаблоном LAMP. Для LAMP рекомендуется использовать image_id = fd827b91d99psvq5fjit.**

Перенесём настройки в отдельный файл ![instance_group](./terraform2/instance-group.tf) 

**Для создания стартовой веб-страницы рекомендуется использовать раздел user_data в meta_data.**

`user-data = templatefile("${path.module}/lamp_user_data.tftpl"`

зададим через отдельный шаблон ![lamp_user_data.tftpl](./terraform2/lamp_user_data.tftpl) через который разместим в стартовой веб-странице шаблонной ВМ ссылку на картинку из бакета
```
    cat > /var/www/html/index.html <<'EOF'
    <html><body>
    <h1>Hello from LAMP-s</h1>
    <p><a href="${image_url}">Link on Object Storage</a></p>
    <img src="${image_url}" width="400" alt="Картинка из бакета">
    </body></html>
    EOF
  - chown www-data:www-data /var/www/html/index.html
```

**Настроить проверку состояния ВМ.**
добавим в тот же файл ![instance_group](./terraform2/instance-group.tf) 
```

  health_check {
    healthy_threshold   = 2
    unhealthy_threshold = 2
    interval            = 10
    timeout             = 5
    http_options {
      port = 80
      path = "/"
    }
  }
  ```

**Создать сетевой балансировщик и подключить группу к сетевому балансировщику:**

Через отдельный файл load_balancer ![load-balancer](./terraform2/load-balancer.tf) 

![](./assets/2.png)

**открывается из балансировщика**

![](./assets/3.png)

**и из отдельных виртуальных машин**

![](./assets/4.png)

**Проверить работоспособность, удалив одну или несколько ВМ.**
остановив две ВМ продолжает работать

![](./assets/5.png)
