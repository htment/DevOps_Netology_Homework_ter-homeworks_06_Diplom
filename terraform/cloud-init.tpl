#cloud-config
package_update: true
packages:
  - docker.io
  - docker-compose
  - curl
  - jq

write_files:
  - path: /opt/app/docker-compose.yml
    content: |
      version: '3'
      services:
        app:
          image: cr.yandex/${registry_id}/web-app:latest
          ports:
            - "80:3000"
          environment:
            DB_HOST: ${db_host}
            DB_NAME: ${db_name}
            DB_USER: ${db_user}
          env_file:
            - .env
          restart: always

runcmd:
  # Получение пароля из Lockbox
  - |
    TOKEN=$(curl -H "Metadata-Flavor: Google" 169.254.169.254/computeMetadata/v1/instance/service-accounts/default/token | jq -r '.access_token')
    PASSWORD=$(curl -H "Authorization: Bearer $TOKEN" https://payload.lockbox.api.cloud.yandex.net/lockbox/v1/secrets/${lockbox_id}/payload | jq -r '.entries[] | select(.key=="db_password") | .text_value')
    echo "DB_PASSWORD=$PASSWORD" > /opt/app/.env


    
  # Логин в Container Registry (исправлено!)
  - |
    TOKEN=$(curl -H "Metadata-Flavor: Google" 169.254.169.254/computeMetadata/v1/instance/service-accounts/default/token | jq -r '.access_token')
    docker login --username iam --password $TOKEN cr.yandex

  # Запуск приложения
  - cd /opt/app && docker-compose up -d
