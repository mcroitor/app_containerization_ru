# Лабораторная работа №7. Оркестрация приложения

## Цель

Освоить Docker Compose и подключение MariaDB.

## Пререквизиты

- Lab06;
- базовое понимание YAML;
- готовые SQL-скрипты и PHP-код БД.

## Исходное состояние

nginx и PHP-FPM, взаимодействующие через сеть Docker.

## Инструменты

- Docker Compose V2;
- MariaDB 11.4;
- `compose.yaml`;
- `sql/schema.sql`, `sql/seed.sql`.

## Git-процесс

Работа выполняется в ветке `work/lab07`:

```bash
git switch -c work/lab07
```

## Обязательная часть

1. Создайте `compose.yaml`.
2. Опишите сервисы `frontend`, `backend`, `database`.
3. Добавьте том `db_data`.
4. Подключите SQL-скрипты инициализации.
5. Подключите PHP-приложение к MariaDB через PDO.
6. Запустите приложение:

```bash
cp .env.example .env
docker compose up -d --build
```

7. Добавьте страницу, отсутствующую в `seed.sql`, выполните `docker compose down` и `up` и убедитесь, что страница сохранилась.

### Пример структуры `compose.yaml`

```yaml
name: mysite

services:
  frontend:
    build:
      context: .
      dockerfile: docker/nginx/Dockerfile
    ports:
      - "8080:80"
    depends_on:
      - backend
    networks:
      - internal

  backend:
    build:
      context: .
      dockerfile: docker/backend/Dockerfile
    environment:
      DB_HOST: database
      DB_NAME: mysite
      DB_USER: app
      DB_PASSWORD: app_password
    volumes:
      - ./site/app:/var/www/html:ro
    depends_on:
      - database
    networks:
      - internal

  database:
    image: ${MARIADB_IMAGE:-mariadb:11.4.14}
    environment:
      MYSQL_DATABASE: mysite
      MYSQL_USER: app
      MYSQL_PASSWORD: app_password
      MYSQL_ROOT_PASSWORD: root_password
    volumes:
      - db_data:/var/lib/mysql
      - ./sql/schema.sql:/docker-entrypoint-initdb.d/01-schema.sql:ro
      - ./sql/seed.sql:/docker-entrypoint-initdb.d/02-seed.sql:ro
    networks:
      - internal

networks:
  internal: {}

volumes:
  db_data: {}
```

`db_data` — именованный том MariaDB. `depends_on` задаёт порядок запуска, но не гарантирует готовность SQL-сервера; полноценная проверка готовности появится в Lab08.

### Проверка сохранности данных

```bash
docker compose up -d
until docker compose exec -T database mariadb-admin ping -h 127.0.0.1 -uroot -proot_password --silent; do sleep 2; done
docker compose exec -T database mariadb -uapp -papp_password mysite \
  -e "INSERT INTO pages (slug, title, content) VALUES ('persistence', 'Persistence', 'Saved') ON DUPLICATE KEY UPDATE title = VALUES(title), content = VALUES(content);"

docker compose down
docker compose up -d
curl -fsS "http://localhost:8080/index.php?page=persistence"
```

Страница должна остаться после перезапуска. Не используйте `docker compose down -v` при этой проверке.

## Индивидуальное задание

Измените имя сервиса, базы данных или параметры подключения с сохранением работоспособности.

При изменении имени базы на существующем томе MariaDB не создаст новую базу автоматически. Для чистой проверки можно использовать новый том или отдельный Compose-проект.

## Ожидаемый результат

Приложение из трёх сервисов с постоянным хранением данных.

## Самопроверка

```bash
./check.sh lab07
```

## Критерии завершения

- Compose поднимает три сервиса;
- сайт читает страницы из MariaDB;
- данные сохраняются после `down`/`up`;
- `check.sh lab07` проходит.

## Дополнительные задания

- добавьте Adminer;
- настройте резервное копирование MariaDB.

## Заготовка

Исходное состояние и команда получения заготовки описаны в [`starter/README.md`](../../starter/README.md).

## Завершение работы

Зафиксируйте результат в Git:

```bash
git add .
git commit -m "Complete lab07"
git push -u origin work/lab07
```

Создайте Pull Request из `work/lab07` в `main`, выберите **Create a merge commit** и слейте его.

После слияния обновите `main` и создайте тег:

```bash
git switch main
git pull origin main
git tag lab07
git push origin tag lab07
```

Перед завершением выполните `docker compose down`, не удаляя том `db_data`.
