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
- Git-теги `lab12` и `v1.0.1`.

## Git-процесс

Работа выполняется в ветке `work/lab12`:

```bash
git switch -c work/lab12
```

## Обязательная часть

1. Настройте backend-контейнер для запуска от `www-data`:

```dockerfile
RUN mkdir -p /var/www/html/uploads \
    && chown -R www-data:www-data /var/www/html/uploads
USER www-data
```

Дайте пользователю права только на каталоги, которые действительно должны быть записываемыми. Исходный код приложения должен оставаться доступным только для чтения.

Проверьте, что `www-data` может читать `/run/secrets`, писать в необходимые временные каталоги и что PHP-FPM запускается без root. Если конкретная конфигурация требует root для master-процесса, задокументируйте исключение.

2. Соберите оба образа локально и проверьте приложение.
3. Создайте `compose.prod.yaml` с опубликованными образами:

```yaml
name: mysite

services:
  frontend:
    image: ghcr.io/<owner>/mysite-nginx:v1.0.1
    ports:
      - "8080:80"
    depends_on:
      - backend
    networks: [frontend, backend]

  backend:
    image: ghcr.io/<owner>/mysite-backend:v1.0.1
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
      - ./sql/schema.sql:/docker-entrypoint-initdb.d/01-schema.sql:ro
      - ./sql/seed.sql:/docker-entrypoint-initdb.d/02-seed.sql:ro
    networks: [backend]

secrets:
  db_password:
    file: ./secrets/db_password.txt
  db_root_password:
    file: ./secrets/db_root_password.txt

networks:
  frontend: {}
  backend: {}

volumes:
  db_data: {}
```

SQL-скрипты инициализации не являются bind mount исходного кода приложения и нужны для чистого развёртывания. Без них на новом томе не появится таблица `pages`.

4. Исключите bind mounts исходного кода и статических файлов.
5. Подготовьте `README.md`, `docs/architecture.md`, `docs/runbook.md`.
6. Зафиксируйте изменения в Git.
7. Создайте Pull Request из `work/lab12` в `main`, дождитесь успешного `test` и слейте его через **Create a merge commit**. После слияния создайте учебный тег `lab12` и релизный тег `v1.0.1`:

```bash
git switch main
git pull origin main
git tag lab12
git push origin tag lab12
git tag v1.0.1
git push origin tag v1.0.1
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

Воспроизводимый релиз `v1.0.1` с двумя опубликованными образами и учебным тегом `lab12`.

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
- есть теги `lab12` и `v1.0.1`;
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

Все изменения должны быть зафиксированы и включены в тег `v1.0.1` до публикации. Если после создания тега появились новые изменения, создайте новый тег версии.

```bash
docker compose -f compose.prod.yaml down
```

Том `db_data` при этом сохраняется.
