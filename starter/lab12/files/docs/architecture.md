# Архитектура mysite

## Компоненты

| Компонент | Назначение |
|---|---|
| `frontend` | nginx, отдаёт статические файлы и передаёт `/index.php` в PHP-FPM |
| `backend` | PHP-FPM 8.4, выполняет приложение и работает с MariaDB через PDO |
| `database` | MariaDB, хранит страницы в таблице `pages` |
| `db_data` | именованный том MariaDB |

## Сети

- `frontend` — внешняя сеть для доступа к nginx;
- `backend` — внутренняя сеть для nginx, PHP-FPM и MariaDB.

MariaDB не публикует порт на хост.

## Пути

- nginx: `/var/www/html` — статические файлы;
- backend: `/var/www/html/index.php` — точка входа PHP;
- nginx передаёт запросы к `/index.php` в `backend:9000`;
- `SCRIPT_FILENAME` фиксирован как `/var/www/html/index.php`.

## Поток запроса

1. Браузер открывает `/` или `/index.php?page=...`.
2. `/` перенаправляется на `/index.php?page=home`.
3. nginx передаёт `/index.php` в PHP-FPM.
4. PHP-FPM выбирает страницу из MariaDB через PDO.
5. При отсутствии страницы возвращается HTTP 404.
6. При ошибке подключения к MariaDB возвращается HTTP 503 без технических деталей.

## Production

`compose.prod.yaml` использует опубликованные образы `mysite-nginx` и `mysite-backend` из GHCR. Исходный код и статические файлы не монтируются с хоста. Секреты передаются через `/run/secrets`.
