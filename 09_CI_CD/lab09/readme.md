# Лабораторная работа №9. Автоматизация CI/CD

## Цель

Освоить сборку, тестирование и публикацию контейнерных образов.

## Пререквизиты

- Lab08;
- Git и GitHub;
- базовое понимание CI/CD;
- готовые smoke- и PHP-тесты.

## Исходное состояние

Приложение из Lab08.

## Инструменты

- GitHub Actions;
- GHCR;
- `tests/smoke.sh`, `tests/tests.php`.

## Git-процесс

Работа выполняется в ветке `work/lab09`:

```bash
git switch -c work/lab09
```

## Обязательная часть

1. Создайте `.github/workflows/ci.yml`.
2. Настройте триггеры `push` и `pull_request`.
3. Соберите оба образа.
4. Запустите smoke- и PHP-тесты.
5. Останавливайте workflow при ошибке тестов.
6. Публикуйте проверенные образы в GHCR только для `main` и релизных тегов.
7. После выполнения работы откройте Pull Request и убедитесь, что job `test` проходит.

### Заготовка workflow

```yaml
name: CI

on:
  push:
    branches: [main]
    tags: ["v*"]
  pull_request:

permissions:
  contents: read

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - run: cp .env.example .env
      - run: docker compose up -d --build
      - run: bash tests/smoke.sh
      - run: docker compose exec -T backend php /var/www/tests/tests.php
      - if: always()
        run: docker compose down -v

  publish:
    if: github.ref == 'refs/heads/main' || startsWith(github.ref, 'refs/tags/v')
    needs: test
    runs-on: ubuntu-latest
    permissions:
      contents: read
      packages: write
    steps:
      - uses: actions/checkout@v4
      - run: cat versions.env >> "$GITHUB_ENV"
      - uses: docker/setup-buildx-action@v3
      - uses: docker/login-action@v3
        with:
          registry: ghcr.io
          username: ${{ github.actor }}
          password: ${{ secrets.GITHUB_TOKEN }}
      - uses: docker/build-push-action@v6
        with:
          context: .
          file: docker/nginx/Dockerfile
          push: true
          tags: ghcr.io/${{ github.repository_owner }}/mysite-nginx:${{ github.sha }}
      # TODO: аналогичный шаг для mysite-backend
      # TODO: добавить semver-тег для релизного тега
```

Для публикации используйте `docker/build-push-action@v6` и имена пакетов:

```text
ghcr.io/<owner>/mysite-nginx
ghcr.io/<owner>/mysite-backend
```

Оба образа должны иметь одинаковый тег версии. В `main` используйте тег по SHA, для релизного тега — semver и SHA.

На этом этапе файловые секреты ещё не используются. Шаг подготовки секретов появится в Lab11; в Lab09 достаточно `.env`.

Job `publish` собирает образы повторно после `test`. Это допустимое учебное упрощение, но проверенные и опубликованные образы не гарантируют побайтовую идентичность. Версии зависимостей фиксируются в `versions.env`.

### Ветка и Pull Request

Работа выполняется в ветке `work/lab09`, она создаётся в разделе «Git-процесс». Pull Request в `main` создаётся после выполнения работы. При создании PR GitHub Actions запускает job `test`; слияние выполняется через **Create a merge commit**.

Публикация в GHCR выполняется только для `main` или релизного тега, не для PR.

### Авторизация и permissions

- `GITHUB_TOKEN` доступен workflow автоматически;
- для GHCR нужен `packages: write`;
- не выводите токены и пароли в журналы;
- публикуйте только после успешных тестов.

### Локальный резервный сценарий

Если GitHub Actions отвечает медленно, выполните эквивалентные шаги локально:

```bash
docker compose up -d --build
bash tests/smoke.sh
docker compose exec -T backend php /var/www/tests/tests.php
```

## Индивидуальное задание

Измените тест или исправьте подготовленную ошибку workflow.

## Ожидаемый результат

Работающий CI/CD workflow и опубликованные образы `mysite-nginx`, `mysite-backend`.

## Самопроверка

```bash
./check.sh lab09
```

## Критерии завершения

- workflow запускается;
- тесты выполняются;
- ошибка теста блокирует публикацию;
- образы публикуются в GHCR;
- `check.sh lab09` проходит.

## Дополнительные задания

- добавьте кэширование слоёв;
- проверьте публикацию по релизному тегу.

## Заготовка

Исходное состояние и команда получения заготовки описаны в [`starter/README.md`](../../starter/README.md).

## Завершение работы

```bash
git add .
git commit -m "Complete lab09"
git push -u origin work/lab09
```

Создайте Pull Request из `work/lab09` в `main`, выберите **Create a merge commit** и слейте его.

После слияния обновите `main` и создайте тег:

```bash
git switch main
git pull origin main
git tag lab09
git push origin tag lab09
```

Перед завершением остановите локальный стек: `docker compose down`, не удаляя том `db_data`.
