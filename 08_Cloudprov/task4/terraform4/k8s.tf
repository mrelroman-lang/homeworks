# Сеть из предыдущего ДЗ — только чтение 
data "yandex_vpc_network" "main" {
  network_id = "enpkn6uburoobee2v5td"
}

# Существующая public-подсеть из прошлого ДЗ 
data "yandex_vpc_subnet" "public_a" {
  subnet_id = "e9b3ehrq8g4h825hifr4"   # подставьте свой ID из yc vpc subnet list
}

# Две новые public-подсети в разных зонах
resource "yandex_vpc_subnet" "k8s_e" {
  name           = "k8s-public-e"
  zone           = "ru-central1-e"
  network_id     = data.yandex_vpc_network.main.id
  v4_cidr_blocks = ["10.30.0.0/24"]
}

resource "yandex_vpc_subnet" "k8s_d" {
  name           = "k8s-public-d"
  zone           = "ru-central1-d"
  network_id     = data.yandex_vpc_network.main.id
  v4_cidr_blocks = ["10.30.1.0/24"]
}

# Сервисный аккаунт для ресурсов кластера 
resource "yandex_iam_service_account" "k8s" {
  name        = "k8s-cluster-sa"
  description = "Service account for regional Kubernetes cluster"
}

resource "yandex_resourcemanager_folder_iam_member" "k8s-agent" {
  folder_id = var.yc_folder_id
  role      = "k8s.clusters.agent"
  member    = "serviceAccount:${yandex_iam_service_account.k8s.id}"
}

resource "yandex_resourcemanager_folder_iam_member" "vpc-admin" {
  folder_id = var.yc_folder_id
  role      = "vpc.publicAdmin"
  member    = "serviceAccount:${yandex_iam_service_account.k8s.id}"
}

resource "yandex_resourcemanager_folder_iam_member" "images-puller" {
  folder_id = var.yc_folder_id
  role      = "container-registry.images.puller"
  member    = "serviceAccount:${yandex_iam_service_account.k8s.id}"
}

resource "yandex_resourcemanager_folder_iam_member" "kms" {
  folder_id = var.yc_folder_id
  role      = "kms.keys.encrypterDecrypter"
  member    = "serviceAccount:${yandex_iam_service_account.k8s.id}"
}

# KMS-ключ из прошлого ДЗ 
data "yandex_kms_symmetric_key" "bucket_key" {
  name = "task3-bucket-key2" 
}

# Группа безопасности кластера 
resource "yandex_vpc_security_group" "k8s" {
  name        = "k8s-sg"
  description = "Базовые правила для кластера Managed K8s"
  network_id  = data.yandex_vpc_network.main.id

  ingress {
    protocol          = "TCP"
    description       = "Проверки доступности от балансировщика"
    predefined_target = "loadbalancer_healthchecks"
    from_port         = 0
    to_port           = 65535
  }

  ingress {
    protocol          = "ANY"
    description       = "Мастер-узел и узел-узел внутри группы безопасности"
    predefined_target = "self_security_group"
    from_port         = 0
    to_port           = 65535
  }

  ingress {
    protocol  = "ANY"
    description = "Под-под и сервис-сервис в подсетях кластера"
    v4_cidr_blocks = concat(
      yandex_vpc_subnet.k8s_e.v4_cidr_blocks,
      yandex_vpc_subnet.k8s_d.v4_cidr_blocks,
      data.yandex_vpc_subnet.public_a.v4_cidr_blocks,
    )
    from_port = 0
    to_port   = 65535
  }

  ingress {
    protocol       = "ICMP"
    description    = "Отладочные ICMP из внутренних подсетей"
    v4_cidr_blocks = ["10.0.0.0/8", "172.16.0.0/12", "192.168.0.0/16"]
  }

  ingress {
    protocol       = "TCP"
    description    = "NodePort из интернета"
    v4_cidr_blocks = ["0.0.0.0/0"]
    from_port      = 30000
    to_port        = 32767
  }

  egress {
    protocol       = "ANY"
    description    = "Разрешаем весь исходящий"
    v4_cidr_blocks = ["0.0.0.0/0"]
    from_port      = 0
    to_port        = 65535
  }
}

# Региональный кластер 
resource "yandex_kubernetes_cluster" "k8s" {
  name        = "k8s-regional"
  description = "Regional Kubernetes cluster"
  network_id  = data.yandex_vpc_network.main.id

  master {
    version = "1.35"   # проверить актуальную!

    master_location {
      zone      = data.yandex_vpc_subnet.public_a.zone
      subnet_id = data.yandex_vpc_subnet.public_a.id
    }
    master_location {
      zone      = yandex_vpc_subnet.k8s_e.zone
      subnet_id = yandex_vpc_subnet.k8s_e.id
    }
    master_location {
      zone      = yandex_vpc_subnet.k8s_d.zone
      subnet_id = yandex_vpc_subnet.k8s_d.id
    }

    public_ip = true
    security_group_ids = [yandex_vpc_security_group.k8s.id]
  }

  service_account_id      = yandex_iam_service_account.k8s.id
  node_service_account_id = yandex_iam_service_account.k8s.id

  kms_provider {
    key_id = data.yandex_kms_symmetric_key.bucket_key.id
  }

  depends_on = [
    yandex_resourcemanager_folder_iam_member.k8s-agent,
    yandex_resourcemanager_folder_iam_member.vpc-admin,
    yandex_resourcemanager_folder_iam_member.images-puller,
    yandex_resourcemanager_folder_iam_member.kms,
  ]
}

# Группа узлов с автомасштабированием 3 → 6 
resource "yandex_kubernetes_node_group" "workers" {
  cluster_id = yandex_kubernetes_cluster.k8s.id
  name       = "workers"
  
  allocation_policy {
    location {
      zone      = "ru-central1-a"
    }
  }  
  
  scale_policy {
    auto_scale {
      min     = 3
      max     = 6
      initial = 3
    }
  }

  instance_template {
    platform_id = "standard-v3"

    resources {
      cores         = 2
      core_fraction = 100
      memory        = 4
    }

    boot_disk {
      type = "network-ssd"
      size = 64
    }

    network_interface {
      subnet_ids = [data.yandex_vpc_subnet.public_a.id]
      nat        = true
    }
#      subnet_ids = [
#        data.yandex_vpc_subnet.public_a.id,
#        yandex_vpc_subnet.k8s_e.id,
#        yandex_vpc_subnet.k8s_d.id,
#      ]

    scheduling_policy {
      preemptible = false
    }

    metadata = {
      ssh-keys = "ubuntu:${file("~/.ssh/id_rsa.pub")}"
    }
  }
}
