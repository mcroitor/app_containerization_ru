# Runbook

## Требования

- Docker Desktop с Linux-контейнерами;
- Docker Compose V2;
- Git Bash или Bash для скриптов;
- свободный порт `8080`.

## Локальный запуск

```bash
cp .env.example .env
docker compose up -d --build
```

Сайт: `http://localhost:8080`.

## Проверка

```bash
./check.sh lab07
```

## Остановка

```bash
docker compose down
```

Удаление данных:

```bash
docker compose down -v
```

## Production

```bash
./scripts/init-secrets.sh
docker compose -f compose.prod.yaml up -d
```

`compose.prod.yaml` использует опубликованные образы GHCR и тот же том `db_data`.

## Диагностика

| Симптом | Что проверить |
|---|---|
| 502 Bad Gateway | запущен ли `backend`, совпадает ли имя в `fastcgi_pass` |
| 503 Service Unavailable | запущена ли `database`, доступны ли секреты и параметры подключения |
| 404 | существует ли страница с указанным `slug` |
| Порт занят | изменить `ports` в `compose.yaml` или остановить старый контейнер |
| Секреты не найдены | выполнить `./scripts/init-secrets.sh` |

## Логи

```bash
docker compose logs -f frontend
docker compose logs -f backend
docker compose logs -f database
```
