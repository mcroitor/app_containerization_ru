# Лабораторная работа №1. Инициализация проекта

## Цель

Создать Git-репозиторий и начальную версию сквозного проекта `mysite`.

## Пререквизиты

- базовые навыки работы с файлами и HTML;
- установленный Git;
- аккаунт GitHub.

## Исходное состояние

Проект отсутствует.

## Инструменты

- Git;
- GitHub;
- Visual Studio Code или другой редактор.

## Обязательная часть

1. Создайте публичный репозиторий `mysite`.
2. Склонируйте его на компьютер.
3. Создайте каталог `site/static`.
4. Добавьте `site/static/index.html`, `site/static/styles.css`, `site/static/about.html`, `site/static/contacts.html`.
5. Создайте `README.md` и `.gitignore`.
6. Создайте ветку `lab01`.
7. Выполните коммит и отправьте ветку на GitHub.
8. Создайте Pull Request в `main` и примите его после проверки.

## Команды Git

```bash
git clone <repository-url>
cd mysite
git checkout -B lab01
git add .
git commit -m "Initialize mysite"
git push -u origin lab01
```

Создайте Pull Request из `lab01` в `main` и примите его после проверки. После слияния обновите локальную ветку:

```bash
git checkout main
git pull origin main
```

При создании пустого репозитория добавьте `README.md`, чтобы ветка `main` существовала до первого Pull Request.

## Индивидуальное задание

Измените содержимое или оформление главной страницы и зафиксируйте изменение отдельным коммитом.

## Ожидаемый результат

Git-репозиторий со статическим сайтом и принятым Pull Request.

## Самопроверка

```bash
./check.sh lab01
```

## Критерии завершения

- репозиторий создан;
- основные файлы отслеживаются Git;
- есть коммит с изменениями;
- Pull Request принят;
- `check.sh lab01` завершается с кодом 0.

## Дополнительные задания

- разрешите конфликт слияния;
- настройте GitHub Pages для статической версии.

## Заготовка

Исходное состояние и команда получения заготовки описаны в [`starter/README.md`](../../starter/README.md).

## Завершение работы

Зафиксируйте результат в Git:

```bash
git add .
git commit -m "Complete lab01"
git tag lab01
git push origin main
git push origin lab01
```

Освобождать ресурсы не требуется. Убедитесь, что ветка и Pull Request отправлены на GitHub.