#!/bin/bash

if [ -z "$REGISTRY_ID" ]; then
    echo "Please set REGISTRY_ID environment variable"
    echo "You can get it from terraform output:"
    echo "  cd terraform && terraform output registry_id"
    exit 1
fi

# Сборка образа
echo "Building Docker image..."
docker build -t web-app .

# Тегирование
echo "Tagging image..."
docker tag web-app cr.yandex/$REGISTRY_ID/web-app:latest

# Логин в registry
echo "Logging to Container Registry..."
docker login --username oauth --password $(yc iam create-token) cr.yandex

# Пуш образа
echo "Pushing image..."
docker push cr.yandex/$REGISTRY_ID/web-app:latest

echo "Done! Image pushed to cr.yandex/$REGISTRY_ID/web-app:latest"
