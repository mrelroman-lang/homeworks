Цели задания
Организация кластера Kubernetes и кластера баз данных MySQL в отказоустойчивой архитектуре.
Размещение в private подсетях кластера БД, а в public — кластера Kubernetes.

# Задание 4. Настроить с помощью Terraform кластер баз данных MySQL.

## Используя настройки VPC из предыдущих домашних заданий, добавить дополнительно подсеть private в разных зонах, чтобы обеспечить отказоустойчивость.


```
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
```


Разместить ноды кластера MySQL в разных подсетях.

```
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
```

все настройки в файле  ![mysql.tf ](./mysql.tf )

Использовать окружение Prestable, платформу Intel Broadwell с производительностью 50% CPU и .
- С такими требованиями опять пришлось запрашивать увеличение квот на CPU, а для начала применил с одним хостом

![](./assets/1.apply.png)

Затем после увеличения квот с полными требованиями:

![](./assets/1.hosts.png)

Требуемые настройки репликации с произвольным временем технического обслуживания, время начала резервного копирования, защита кластера от непреднамеренного удаления, размер диска 20 Гб видно на скриншоте кластера:

![](./assets/1.png)

Создать БД с именем netology_db, 

![](./assets/1.bd.png)

логином и паролем

![](./assets/1.user.png)


## Настроить с помощью Terraform кластер Kubernetes.

Используя настройки VPC из предыдущих домашних заданий, добавить дополнительно две подсети public в разных зонах, чтобы обеспечить отказоустойчивость.

Создать отдельный сервис-аккаунт с необходимыми правами.

Создать региональный мастер Kubernetes с размещением нод в трёх разных подсетях.

Добавить возможность шифрования ключом из KMS, созданным в предыдущем домашнем задании.

Создать группу узлов, состояющую из трёх машин с автомасштабированием до шести.

Подключиться к кластеру с помощью kubectl.
*Запустить микросервис phpmyadmin и подключиться к ранее созданной БД.
*Создать сервис-типы Load Balancer и подключиться к phpmyadmin. Предоставить скриншот с публичным адресом и подключением к БД.
