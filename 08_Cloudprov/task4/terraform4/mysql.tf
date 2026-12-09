## Существующая сеть из предыдущего ДЗ — только чтение
#data "yandex_vpc_network" "main" {
#  name = "lamp-net"
#}

# Три приватные подсети — по одной на зону
resource "yandex_vpc_subnet" "private_a" {
  name           = "private-a"
  zone           = "ru-central1-a"
  network_id     = data.yandex_vpc_network.main.id
  v4_cidr_blocks = ["10.10.0.0/24"]
}

resource "yandex_vpc_subnet" "private_e" {
  name           = "private-e"
  zone           = "ru-central1-e"
  network_id     = data.yandex_vpc_network.main.id
  v4_cidr_blocks = ["10.10.1.0/24"]
}

resource "yandex_vpc_subnet" "private_d" {
  name           = "private-d"
  zone           = "ru-central1-d"
  network_id     = data.yandex_vpc_network.main.id
  v4_cidr_blocks = ["10.10.2.0/24"]
}

resource "yandex_vpc_security_group" "mysql" {
  name        = "mysql-sg"
  network_id  = data.yandex_vpc_network.main.id

  ingress {
    protocol       = "TCP"
    port           = 3306
    v4_cidr_blocks = [
      "10.10.0.0/24", "10.10.1.0/24", "10.10.2.0/24",
      "10.30.0.0/24", "10.30.1.0/24"
    ]
  }
}

resource "yandex_mdb_mysql_cluster" "mysql" {
  name        = "mysql-cluster"
  environment = "PRESTABLE"
  network_id  = data.yandex_vpc_network.main.id
  version     = "8.0"

  security_group_ids  = [yandex_vpc_security_group.mysql.id]
  deletion_protection = true

  resources {
    resource_preset_id = "b2.medium"
    disk_type_id       = "network-ssd"
    disk_size          = 20
  }

  maintenance_window {
    type = "ANYTIME"
  }

  backup_window_start {
    hours   = 23
    minutes = 59
  }

  host {
    zone      = "ru-central1-a"
    subnet_id = yandex_vpc_subnet.private_a.id
  }
  host {
    zone      = "ru-central1-e"
    subnet_id = yandex_vpc_subnet.private_e.id
  }
  host {
    zone      = "ru-central1-d"
    subnet_id = yandex_vpc_subnet.private_d.id
  }
}

resource "yandex_mdb_mysql_database" "netology_db" {
  cluster_id = yandex_mdb_mysql_cluster.mysql.id
  name       = "netology_db"
}

resource "yandex_mdb_mysql_user" "app" {
  cluster_id = yandex_mdb_mysql_cluster.mysql.id
  name       = "app"
  password   = var.db_password

  permission {
    database_name = yandex_mdb_mysql_database.netology_db.name
    roles         = ["ALL"]
  }
}
