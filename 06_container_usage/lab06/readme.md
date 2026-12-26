# Лабораторная работа №6. Взаимодействие контейнеров

## Цель

Освоить сетевое взаимодействие nginx и PHP-FPM.

## Пререквизиты

- Lab05;
- образы nginx и backend;
- понятие HTTP-запроса.

## Исходное состояние

Образ nginx и backend-образ из предыдущих работ.

## Инструменты

- Docker network;
- готовое PHP-приложение из `site/app`;
- `docker/nginx/default.conf`.

## Git-процесс

Работа выполняется в ветке `work/lab06`:

```bash
git switch -c work/lab06
```

## Обязательная часть

1. Создайте пользовательскую сеть:

```bash
docker network create internal
```

2. Запустите backend в сети `internal`:

```bash
docker run -d --name backend --network internal \
  -v "$PWD/site/app:/var/www/html:ro" \
  mysite-backend:dev
```

3. Настройте `docker/nginx/default.conf`:

```nginx
server {
    listen 80;
    server_name _;
    absolute_redirect off;

    root /var/www/html;
    index index.html;

    location = / {
        return 302 /index.php?page=home;
    }

    location = /index.php {
        include fastcgi_params;
        fastcgi_pass backend:9000;
        fastcgi_param SCRIPT_FILENAME /var/www/html/index.php;
        fastcgi_param SCRIPT_NAME /index.php;
    }

    location / {
        try_files $uri $uri/ =404;
    }
}
```

`fastcgi_pass backend:9000` использует имя контейнера backend и внутренний порт PHP-FPM. Путь `/var/www/html/index.php` должен существовать в backend-контейнере.

4. Запустите frontend в сети `internal`:

```bash
docker run -d --name frontend --network internal -p 8080:80 \
  -v "$PWD/site/static:/var/www/html:ro" \
  -v "$PWD/docker/nginx/default.conf:/etc/nginx/conf.d/default.conf:ro" \
  mysite-nginx:dev
```

5. Проверьте динамические страницы и журналы обоих контейнеров:

```bash
curl -fsS "http://localhost:8080/index.php?page=home"
docker logs frontend
docker logs backend
```

6. Убедитесь, что `/` перенаправляется на `/index.php?page=home`.

## Индивидуальное задание

Переименуйте backend-контейнер и измените `fastcgi_pass` так, чтобы сайт продолжил работать.

## Ожидаемый результат

Работающий динамический сайт из двух взаимодействующих контейнеров.

## Самопроверка

```bash
./check.sh lab06
```

## Критерии завершения

- контейнеры находятся в одной сети;
- nginx обращается к backend по имени;
- сайт отдаёт динамические страницы;
- `check.sh lab06` проходит.

## Дополнительные задания

- настройте `fastcgi_read_timeout`;
- ограничьте сеть только backend-сервисами.

## Заготовка

Исходное состояние и команда получения заготовки описаны в [`starter/README.md`](../../starter/README.md).

## Завершение работы

Зафиксируйте результат в Git:

```bash
git add .
git commit -m "Complete lab06"
git push -u origin work/lab06
```

Создайте Pull Request из `work/lab06` в `main`, выберите **Create a merge commit** и слейте его.

После слияния обновите `main` и создайте тег:

```bash
git switch main
git pull origin main
git tag lab06
git push origin tag lab06
```

Остановите и удалите контейнеры `frontend` и `backend`, затем удалите сеть `internal`.
