# Лабораторная работа №4. Управление контейнерами

## Цель

Освоить управление жизненным циклом и параметрами запуска контейнеров.

## Пререквизиты

- Lab03;
- образ `mysite-nginx:dev`.

## Исходное состояние

Образ nginx со статическим сайтом.

## Инструменты

- Docker;
- `scripts/run-nginx.sh`.

## Git-процесс

Работа выполняется в ветке `work/lab04`:

```bash
git switch -c work/lab04
```

## Обязательная часть

1. Запустите именованный контейнер с публикацией порта и переменной окружения:

```bash
docker run -d --name mysite-nginx -p 8080:80 \
  -e APP_ENV=lab04 \
  -v "$PWD/site/static:/usr/share/nginx/html:ro" \
  mysite-nginx:dev
```

2. Проверьте порт и монтирование.
3. Посмотрите журналы:

```bash
docker logs mysite-nginx
```

4. Выполните команду внутри контейнера:

```bash
docker exec -it mysite-nginx sh
```

5. Остановите, запустите и удалите контейнер:

```bash
docker stop mysite-nginx
docker start mysite-nginx
docker rm -f mysite-nginx
```

6. Оформите повторяемую команду в `scripts/run-nginx.sh`.
7. Запустите контейнер через сценарий и убедитесь, что он работает:

```bash
./scripts/run-nginx.sh
docker ps --filter name=mysite-nginx
```

## Индивидуальное задание

Измените порт, имя контейнера или параметры запуска и проверьте результат.

## Ожидаемый результат

Контейнер nginx с настраиваемыми параметрами и воспроизводимой командой запуска.

## Самопроверка

```bash
./check.sh lab04
```

## Критерии завершения

- контейнер запущен;
- порт опубликован;
- bind mount указывает на `/usr/share/nginx/html`;
- `check.sh lab04` проходит.

## Дополнительные задания

- настройте ограничение памяти;
- добавьте `HEALTHCHECK`.

## Заготовка

Исходное состояние и команда получения заготовки описаны в [`starter/README.md`](../../starter/README.md).

## Завершение работы

Зафиксируйте результат в Git:

```bash
git add .
git commit -m "Complete lab04"
git push -u origin work/lab04
```

Создайте Pull Request из `work/lab04` в `main`, выберите **Create a merge commit** и слейте его.

После слияния обновите `main` и создайте тег:

```bash
git switch main
git pull origin main
git tag lab04
git push origin tag lab04
```

Перед завершением остановите и удалите контейнер `mysite-nginx`; образ оставьте для следующих работ.
