# Лабораторная работа №8. Конфигурация приложения

## Цель

Освоить расширенные возможности конфигурации Compose.

## Пререквизиты

- Lab07;
- синтаксис Compose;
- переменные окружения.

## Исходное состояние

Работоспособное приложение из Lab07.

## Инструменты

- `.env`, `env_file`;
- healthcheck;
- Docker networks.

## Git-процесс

Работа выполняется в ветке `work/lab08`:

```bash
git switch -c work/lab08
```

## Обязательная часть

1. Вынесите параметры в `.env.example` и `.env`.
2. Настройте healthcheck для MariaDB:

```yaml
healthcheck:
  test: ["CMD-SHELL", "mariadb-admin ping -h 127.0.0.1 -u root -p$$MYSQL_ROOT_PASSWORD --silent"]
  interval: 5s
  timeout: 5s
  retries: 20
```

3. Настройте `depends_on` с условием готовности:

```yaml
depends_on:
  database:
    condition: service_healthy
```

Backend запускается после успешного healthcheck MariaDB, а не просто после старта процесса.

4. Разделите сети `frontend` и `backend`:
   - nginx — в `frontend` и `backend`;
   - backend — только в `backend`;
   - MariaDB — только в `backend`.

5. Убедитесь, что MariaDB не публикует порт на хост.
6. Пересоздайте контейнеры и проверьте приложение:

```bash
docker compose up -d --force-recreate
docker compose config
curl -fsS "http://localhost:8080/index.php?page=home"
```

## Индивидуальное задание

Добавьте новый параметр конфигурации или измените проверку готовности.

## Ожидаемый результат

Параметризованное многоконтейнерное приложение с healthcheck и разделением сетей.

## Самопроверка

```bash
./check.sh lab08
```

## Критерии завершения

- конфигурация валидна;
- healthcheck работает;
- сети разделены;
- `check.sh lab08` проходит.

## Дополнительные задания

- ограничьте ресурсы контейнеров;
- настройте ротацию журналов.

## Заготовка

Исходное состояние и команда получения заготовки описаны в [`starter/README.md`](../../starter/README.md).

## Завершение работы

Зафиксируйте результат в Git:

```bash
git add .
git commit -m "Complete lab08"
git push -u origin work/lab08
```

Создайте Pull Request из `work/lab08` в `main`, выберите **Create a merge commit** и слейте его.

После слияния обновите `main` и создайте тег:

```bash
git switch main
git pull origin main
git tag lab08
git push origin tag lab08
```

Перед завершением выполните `docker compose down`, не удаляя том `db_data`.
