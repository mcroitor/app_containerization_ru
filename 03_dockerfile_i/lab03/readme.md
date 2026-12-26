# Лабораторная работа №3. Создание первого образа

## Цель

Освоить создание собственного контейнерного образа.

## Пререквизиты

- Lab02;
- установленный Docker;
- понятия образа и контейнера.

## Исходное состояние

Статический сайт из Lab01–Lab02.

## Инструменты

- Docker;
- `nginx:1.31.11-alpine3.24`;
- `versions.env`.

## Git-процесс

Работа выполняется в ветке `work/lab03`:

```bash
git switch -c work/lab03
```

## Обязательная часть

1. Создайте `versions.env` с версией базового образа.
2. Создайте `docker/nginx/Dockerfile`:

```dockerfile
ARG NGINX_IMAGE=nginx:1.31.11-alpine3.24
FROM ${NGINX_IMAGE}
COPY site/static/ /usr/share/nginx/html/
EXPOSE 80
```

3. Соберите образ:

```bash
docker build -t mysite-nginx:dev -f docker/nginx/Dockerfile .
```

4. Запустите контейнер и проверьте сайт:

```bash
docker run --rm -p 8080:80 mysite-nginx:dev
```

Контейнер работает в foreground-режиме. Для проверки из другого терминала откройте второй терминал или запустите контейнер с `-d`:

```bash
docker run -d --name mysite-nginx -p 8080:80 mysite-nginx:dev
curl -fsS "http://localhost:8080/"
docker rm -f mysite-nginx
```

Убедитесь, что порт `8080` свободен после Lab02.

5. Объясните, какие инструкции унаследованы от базового образа.

### Использование `versions.env`

```bash
set -a
. ./versions.env
set +a
docker build --build-arg "NGINX_IMAGE=${NGINX_IMAGE}" \
  -t mysite-nginx:dev -f docker/nginx/Dockerfile .
```

## Индивидуальное задание

Измените каталог размещения сайта или содержимое страницы и пересоберите образ.

## Ожидаемый результат

Собственный образ nginx, содержащий статический сайт.

## Самопроверка

```bash
./check.sh lab03
```

## Критерии завершения

- Dockerfile использует базовый образ;
- образ собирается;
- контейнер отдаёт сайт по HTTP;
- `check.sh lab03` проходит.

## Дополнительные задания

- добавьте `LABEL` с версией;
- сравните размер образа с базовым.

## Заготовка

Исходное состояние и команда получения заготовки описаны в [`starter/README.md`](../../starter/README.md).

## Завершение работы

Зафиксируйте результат в Git:

```bash
git add .
git commit -m "Complete lab03"
git push -u origin work/lab03
```

Создайте Pull Request из `work/lab03` в `main`, выберите **Create a merge commit** и слейте его.

После слияния обновите `main` и создайте тег:

```bash
git switch main
git pull origin main
git tag lab03
git push origin tag lab03
```

Остановите и удалите контейнер, если запускали его в foreground. Образ `mysite-nginx:dev` оставьте для Lab04.
