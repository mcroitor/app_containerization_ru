# Лабораторная работа №12. Подготовка релиза

## Цель

Подготовить воспроизводимую и безопаснее настроенную версию приложения.

## Пререквизиты

- Lab11;
- все предыдущие лабораторные;
- понятия non-root, capabilities и сканирования.

## Исходное состояние

Приложение из Lab11.

## Инструменты

- `compose.prod.yaml`;
- опубликованные образы GHCR;
- Git-тег `v1.0.0`.

## Обязательная часть

1. Настройте backend-контейнер для запуска от `www-data`:

```dockerfile
RUN chown -R www-data:www-data /var/www/html
USER www-data
```

2. Соберите оба образа локально и проверьте приложение.
3. Создайте `compose.prod.yaml` с опубликованными образами:

```yaml
services:
  frontend:
    image: ghcr.io/<owner>/mysite-nginx:v1.0.0
    ports:
      - "8080:80"
    depends_on:
      - backend
    networks: [frontend, backend]

  backend:
    image: ghcr.io/<owner>/mysite-backend:v1.0.0
    environment:
      DB_HOST: database
      DB_NAME: mysite
      DB_USER: app
      DB_PASSWORD_FILE: /run/secrets/db_password
    secrets: [db_password]
    networks: [backend]

  database:
    image: mariadb:11.4.14
    environment:
      MYSQL_DATABASE: mysite
      MYSQL_USER: app
      MYSQL_PASSWORD_FILE: /run/secrets/db_password
      MYSQL_ROOT_PASSWORD_FILE: /run/secrets/db_root_password
    secrets: [db_password, db_root_password]
    volumes:
      - db_data:/var/lib/mysql
    networks: [backend]
```

4. Исключите bind mounts исходного кода и статических файлов.
5. Подготовьте `README.md`, `docs/architecture.md`, `docs/runbook.md`.
6. Зафиксируйте изменения в Git.
7. Создайте и отправьте тег `v1.0.0`:

```bash
git tag v1.0.0
git push origin main
git push origin v1.0.0
```

8. Дождитесь успешной публикации обоих образов в GHCR.
9. Подготовьте секреты и запустите production:

```bash
./scripts/init-secrets.sh
docker compose -f compose.prod.yaml up -d
```

10. Проверьте сайт, MariaDB, сохранность данных и non-root backend.

## Индивидуальное задание

Примените дополнительную меру безопасности к backend и проверьте работоспособность.

## Ожидаемый результат

Воспроизводимый релиз `v1.0.0` с двумя опубликованными образами.

## Самопроверка

```bash
CHECK_RUNTIME=1 ./check.sh lab12
```

Для статической проверки без запуска production:

```bash
CHECK_RUNTIME=0 ./check.sh lab12
```

## Критерии завершения

- production использует два образа GHCR;
- нет bind mounts исходного кода;
- backend не работает от root;
- сайт и MariaDB доступны;
- есть тег `v1.0.0`;
- `check.sh lab12` проходит.

## Дополнительные задания

- `read_only`;
- `cap_drop`;
- `no-new-privileges`;
- сканирование уязвимостей (`docker scout` или `trivy`);
- фиксация digest базовых образов.

## Заготовка

Исходное состояние и команда получения заготовки описаны в [`starter/README.md`](../../starter/README.md).

## Завершение работы

```bash
git add .
git commit -m "Complete lab12"
git push origin main
git push origin v1.0.0
```

После проверки остановите production через `docker compose -f compose.prod.yaml down`, не удаляя том `db_data`.
