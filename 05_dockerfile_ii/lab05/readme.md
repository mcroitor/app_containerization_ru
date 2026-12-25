# Лабораторная работа №5. Создание backend-образа

## Цель

Освоить расширенные возможности Dockerfile и подготовить PHP-FPM-образ.

## Пререквизиты

- Lab04;
- директивы Dockerfile;
- базовое понимание PHP-FPM.

## Исходное состояние

Проект со статическим сайтом и образом nginx.

## Инструменты

- `php:8.4.27-fpm-bookworm`;
- Docker.

## Обязательная часть

1. Создайте `docker/backend/Dockerfile`:

```dockerfile
ARG PHP_IMAGE=php:8.4.27-fpm-bookworm
FROM ${PHP_IMAGE}
RUN docker-php-ext-install pdo_mysql
WORKDIR /var/www/html
COPY site/app/ /var/www/html/
COPY docker/backend/php.ini /usr/local/etc/php/conf.d/zz-app.ini
EXPOSE 9000
CMD ["php-fpm"]
```

2. Сохраните исходный вариант как `docker/backend/Dockerfile.raw`.
3. Соберите backend-образ:

```bash
docker build -t mysite-backend:dev -f docker/backend/Dockerfile .
```

4. Проверьте PHP и расширение через CLI:

```bash
docker run --rm mysite-backend:dev php -m | grep pdo_mysql
```

5. Объясните различия `ARG`, `ENV`, `ENTRYPOINT` и `CMD`.

## Индивидуальное задание

Добавьте параметр сборки или переменную окружения и проверьте результат.

## Ожидаемый результат

Собственный PHP-FPM-образ с расширением `pdo_mysql`.

## Самопроверка

```bash
./check.sh lab05
```

## Критерии завершения

- backend-образ собирается;
- `pdo_mysql` загружен;
- `check.sh lab05` проходит.

## Дополнительные задания

- добавьте `HEALTHCHECK`;
- сравните размер с `php:8.4-fpm`.
