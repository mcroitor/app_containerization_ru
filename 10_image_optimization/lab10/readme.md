# Лабораторная работа №10. Оптимизация образа

## Цель

Освоить методы уменьшения размера образа и повышения эффективности сборки.

## Пререквизиты

- Lab05 и Lab09;
- понимание слоёв, кэша и базовых образов.

## Исходное состояние

Backend-образ из Lab05 и CI/CD из Lab09.

## Инструменты

- `docker/backend/Dockerfile.raw`;
- `docker/backend/Dockerfile`;
- `.dockerignore`.

## Git-процесс

Работа выполняется в ветке `work/lab10`:

```bash
git switch -c work/lab10
```

## Обязательная часть

1. Сохраните исходный Dockerfile как `Dockerfile.raw`.
2. Создайте оптимизированный `Dockerfile` на Alpine.
3. Исключите ненужные файлы через `.dockerignore`.
4. Оптимизируйте установку зависимостей и порядок инструкций.
5. Соберите оба образа:

```bash
docker build -t mysite-backend:raw -f docker/backend/Dockerfile.raw .
docker build -t mysite-backend:dev -f docker/backend/Dockerfile .
```

6. Сравните размеры, слои и время сборки.
7. Проверьте, что `pdo_mysql` и приложение работают.

Сравните образы:

```bash
docker image inspect --format '{{.Size}}' mysite-backend:raw
docker image inspect --format '{{.Size}}' mysite-backend:dev
docker history mysite-backend:raw
docker history mysite-backend:dev
```

Для сравнения времени сборки используйте:

```bash
time docker build -t mysite-backend:dev -f docker/backend/Dockerfile .
```

Проверьте функциональность:

```bash
docker run --rm mysite-backend:dev php -r 'exit(extension_loaded("pdo_mysql") ? 0 : 1);'
```

## Индивидуальное задание

Выполните дополнительную обоснованную оптимизацию образа.

## Ожидаемый результат

Оптимизированный backend-образ меньше исходного и сохраняет функциональность.

## Самопроверка

```bash
./check.sh lab10
```

## Критерии завершения

- оба образа собираются;
- optimized меньше raw;
- `pdo_mysql` загружен;
- `check.sh lab10` проходит.

## Дополнительные задания

- примените multi-stage сборку;
- зафиксируйте digest базового образа.

## Заготовка

Исходное состояние и команда получения заготовки описаны в [`starter/README.md`](../../starter/README.md).

## Завершение работы

Зафиксируйте результат в Git:

```bash
git add .
git commit -m "Complete lab10"
git push -u origin work/lab10
```

Создайте Pull Request из `work/lab10` в `main`, выберите **Create a merge commit** и слейте его.

После слияния обновите `main` и создайте тег:

```bash
git switch main
git pull origin main
git tag lab10
git push origin tag lab10
```

Остановите временные контейнеры. Образы `mysite-backend:raw` и `mysite-backend:dev` оставьте для сравнения.
