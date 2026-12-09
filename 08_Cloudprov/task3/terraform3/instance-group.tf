# 4. Публичная группа виртуальных машин Instanses

resource "yandex_compute_instance_group" "lamp" {
  name                = "lamp-group"
  folder_id           = var.yc_folder_id
  service_account_id  = var.yc_service_account_id
  deletion_protection = false

  allocation_policy {
    zones = [var.yc_zone]
  }

  # Фиксированный размер группы — 3 ВМ
  scale_policy {
    fixed_scale {
      size = 3
    }
  }

  deploy_policy {
    max_unavailable = 1
    max_creating    = 2
    max_expansion   = 0
  }

  instance_template {
    platform_id = "standard-v3"
    resources {
      cores         = 2
      memory        = 2
      core_fraction = 20
    }

    boot_disk {
      initialize_params {
        image_id = "fd827b91d99psvq5fjit"
        type     = "network-hdd"
        size     = 10
      }
    }

    network_interface {
      network_id         = yandex_vpc_network.main.id
      subnet_ids         = [yandex_vpc_subnet.public.id]
      nat                = true
      security_group_ids = [yandex_vpc_security_group.web.id]
    }

    metadata = {
      ssh-keys = "${file(pathexpand("~/.ssh/id_rsa.pub"))}"
      user-data = templatefile("${path.module}/lamp_user_data.tftpl", {
        image_url = "https://${yandex_storage_object.image.bucket}.storage.yandexcloud.net/${yandex_storage_object.image.key}"
      })
    }
  }

  # Проверка состояния ВМ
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

  # Интеграция с сетевым балансировщиком
  load_balancer {
    target_group_name = "lamp-nlb-tg"
  }
}
