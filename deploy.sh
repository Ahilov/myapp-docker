#!/bin/bash

IMAGE="ahilov/my-python-app:latest" # <-- ЗАМЕНИ НА СВОЙ НИК!
CONTAINER="my-python-app"
LAST_DIGEST=""

echo "Запущен агент CD. Проверяю обновления каждые 10 секунд..."

while true; do
    # Скачиваем образ молча
    docker pull $IMAGE > /dev/null 2>&1
    
    # Получаем digest (уникальный хэш) скачанного образа
    NEW_DIGEST=$(docker inspect --format='{{index .RepoDigests 0}}' $IMAGE 2>/dev/null | cut -d'@' -f2)
    
    # Если это первый запуск, просто запоминаем хэш
    if [ -z "$LAST_DIGEST" ]; then
        LAST_DIGEST=$NEW_DIGEST
    fi

    # Если хэш изменился — значит, вышла новая версия!
    if [ "$NEW_DIGEST" != "$LAST_DIGEST" ]; then
        echo "Найдено обновление ($NEW_DIGEST)! Перезапускаю..."
        docker compose up -d --force-recreate app
        LAST_DIGEST=$NEW_DIGEST
        echo "Контейнер обновлен!"
    fi
    
    sleep 10
done
