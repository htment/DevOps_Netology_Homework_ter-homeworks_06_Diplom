# Итоговый проект: Веб-приложение в Yandex Cloud

## Инструменты и дополнительные материалы, которые пригодятся для выполнения задания:
- Docker
- Docker Compose
- Terraform
 
Описание итогового проекта:
Задания итогового проекта охватывают полный цикл создания и настройки инфраструктуры, установку необходимых инструментов, сборку и развертывание приложения, а также хранение образов в реестре контейнеров.

В рамках итогового проекта вы:

Соберете простое web-приложение на основании представленных нами данных (с описанием Dockerfile, docker compose yml).
Настроите инфраструктуру в Yandex Cloud, используя Terraform.
Развернете приложение в облачной среде.
 
Инструкция по выполнению итогового проекта:
Используя инструменты Docker, Docker Compose и Terraform, вам необходимо сделать следующее:
 

## Задание 1. Развертывание инфраструктуры в Yandex Cloud.

- Создайте Virtual Private Cloud (VPC).
- Создайте подсети.
- Создайте виртуальные машины (VM):
- Настройте группы безопасности (порты 22, 80, 443).
- Привяжите группу безопасности к VM.
- Опишите создание БД MySQL в Yandex Cloud.
- Опишите создание Container Registry.
 
## Задание 2. Используя user-data (cloud-init), установите Docker и Docker Compose (см. Задания 5 модуля «Виртуализация и контейнеризация»).

## Задание 3. Опишите Docker файл (см. Задания 5 «Виртуализация и контейнеризация») c web-приложением и сохраните контейнер в Container Registry.

## Задание 4. Завяжите работу приложения в контейнере на БД в Yandex Cloud.

## Задание 5*. Положите пароли от БД в LockBox и настройте интеграцию с Terraform так, чтобы пароль для БД брался из LockBox.
 

### Чек-лист готовности итоговой работы:
- инфраструктура в Yandex Cloud описана без хардкода, state хранится удаленно, подключен statelocking
Docker и Docker Compose установлены через cloud-init
-  Dockerfile включает мультисборку и сохранение образа в Container Registry
приложения доступны по ip-адресу машины (в усложненном варианте - настроить DNS)
создан MD-файл, который корректно оформлен и содержит примеры, скриншоты, ссылки



## 📋 Описание
Проект демонстрирует развертывание веб-приложения в Yandex Cloud с использованием Terraform, Docker и Lockbox для безопасного хранения паролей.

## 🏗️ Архитектура
- **VPC** с подсетью и группами безопасности
- **Виртуальная машина** с Ubuntu 22.04
- **MySQL БД** в Managed Service
- **Container Registry** для хранения Docker образов
- **Lockbox** для безопасного хранения пароля БД

## 📦 Структура проекта
# DevOps_Netology_Homework_ter-homeworks_06_Diplom


# Возьмем готовое приложение 

# Инициализация с бэкендом S3
```
terraform init
```
![alt text](image.png)
# Проверка конфигурации
```
terraform validate
```
![alt text](image-1.png)
# Просмотр плана изменений
```
terraform plan
```
![alt text](image-2.png)
# Применение конфигурации
```
terraform apply -auto-approve
```
![alt text](image-3.png)
![alt text](image-4.png)
# Сохранение outputs для дальнейшего использования
```
terraform output > infrastructure_outputs.txt
```


# Получение IP адреса VM
```
VM_IP=$(terraform output -raw vm_ip)
echo "VM IP: $VM_IP"
```
![alt text](image-5.png)

# Проверка доступности VM
ping -c 4 $VM_IP

![alt text](image-6.png)

Пинга нет так как нет разрешающего правила ingress

# Проверка SSH доступа
ssh ubuntu@$VM_IP "echo 'SSH connection successful'"
![alt text](image-7.png)




```
cd ~/ter-homeworks_06_Diplom/final-project/app
```



docker build -t web-app .

# Проверка запущенных контейнеров
ssh ubuntu@$VM_IP "sudo docker ps"

# Проверка доступности веб-приложения
curl http://$VM_IP


![alt text](image-8.png)

# Удалить проект 
```
terraform destroy --auto-approve
```
![alt text](image-9.png)

```
REGISTRY_ID=crpo4j2e4ri7n4n2jasl
yc container image list --registry-id $REGISTRY_ID
```
Удалим все образы


```
 for image_id in $(yc container image list --registry-id $REGISTRY_ID --format=json | jq -r '.[].id'); do
    echo "Удаляем образ $image_id..."
    yc container image delete $image_id
done
```

![alt text](image-10.png)
```
terraform destroy --auto-approve
```