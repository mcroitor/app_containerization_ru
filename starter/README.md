# Заготовки лабораторных работ

Заготовка — это состояние проекта перед выполнением текущей лабораторной работы.

## Получение заготовки

Из корня курса:

```bash
./starter/bootstrap.sh lab07 ../mysite
```

Скрипт экспортирует контрольную точку `checkpoint-lab06` в указанный каталог. Для Lab01 заготовка не нужна: проект создаётся с нуля.

## Таблица соответствия

| Лабораторная | Контрольная точка |
|---|---|
| lab01 | проект создаётся с нуля |
| lab02 | `checkpoint-lab01` |
| lab03 | `checkpoint-lab02` |
| lab04 | `checkpoint-lab03` |
| lab05 | `checkpoint-lab04` |
| lab06 | `checkpoint-lab05` |
| lab07 | `checkpoint-lab06` |
| lab08 | `checkpoint-lab07` |
| lab09 | `checkpoint-lab08` |
| lab10 | `checkpoint-lab09` |
| lab11 | `checkpoint-lab10` |
| lab12 | `checkpoint-lab11` |

## Если пропущена лабораторная

1. Получите ближайшую предыдущую контрольную точку.
2. Перенесите свои изменения в новый каталог.
3. Выполните текущую лабораторную.
4. Зафиксируйте результат отдельным коммитом и тегом.

## Завершение лабораторной

```bash
git add .
git commit -m "Complete labNN"
git tag labNN
git push origin main
git push origin labNN
```

Перед завершением освободите ресурсы:

- Lab02: остановите VM и освободите порт `8080`;
- Lab04: удалите временный контейнер `mysite-nginx`;
- Lab06: остановите контейнеры и удалите сеть `internal`;
- Lab07–Lab09, Lab11–Lab12: выполните `docker compose down`, не удаляя том `db_data`;
- Lab10: оставьте образы `mysite-backend:raw` и `mysite-backend:dev` для сравнения.
