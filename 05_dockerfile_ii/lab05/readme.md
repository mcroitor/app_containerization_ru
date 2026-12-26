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

## Git-процесс

Работа выполняется в ветке `work/lab05`:

```bash
git switch -c work/lab05
```

## Обязательная часть

1. Создайте `docker/backend/Dockerfile`:

```dockerfile
ARG PHP_IMAGE=php:8.4.27-fpm-bookworm
FROM ${PHP_IMAGE}
RUN docker-php-ext-install pdo_mysql
WORKDIR /var/www/html
COPY site/app/ /var/www/html/
COPY docker/backend/php.ini /usr/local/etc/php/conf.d/zz-app.ini
ENV APP_ENV=development
EXPOSE 9000
CMD ["php-fpm"]
```

`site/app/index.php` и `docker/backend/php.ini` поставляются в заготовке. Если этих файлов нет, получите заготовку по `starter/README.md` и скопируйте каталоги `site/app` и `docker/backend`.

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

## Заготовка

Исходное состояние и команда получения заготовки описаны в [`starter/README.md`](../../starter/README.md).

## Завершение работы

Зафиксируйте результат в Git:

```bash
git add .
git commit -m "Complete lab05"
git push -u origin work/lab05
```

Создайте Pull Request из `work/lab05` в `main`, выберите **Create a merge commit** и слейте его.

После слияния обновите `main` и создайте тег:

```bash
git switch main
git pull origin main
git tag lab05
git push origin tag lab05
```

Остановите временные контейнеры. Образ `mysite-backend:dev` оставьте для Lab06.
