# Статусы замечаний REVIEW.md

**Назначение:** фиксировать, что произошло с каждым замечанием из раздела 1 `REVIEW.md`.

**Текущий этап:** каркас. Реализация ещё не начата, поэтому все статусы — `не проверено`.

**Допустимые статусы:**

- `подтверждено и исправлено`;
- `устранено в результате переработки`;
- `не подтверждено`;
- `не применимо к новой реализации`;
- `не проверено`.

| № | Где | Замечание | Статус | Способ проверки / ссылка |
|---|---|---|---|---|
| 1 | `01_intro/lab01/readme.md` | Репозиторий называется как логин и содержит профиль GitHub, а не проект | не проверено | Проверить после переписывания Lab01 |
| 2 | `01_intro/lab01/readme.md` | `git add *` не добавляет `.gitignore`; `git push` без `-u` | не проверено | Проверить команды Lab01 |
| 3 | `02_virtual/lab02/readme.md` | Полная установка Debian + LAMP + WordPress + phpMyAdmin не помещается в 60 минут; не описана настройка phpMyAdmin | не проверено | Проверить новую Lab02 с QCOW2 |
| 4 | `03_dockerfile_i/lab03/readme.md` | `FROM debian:latest` + `CMD echo`; веб-сервера нет | не проверено | Проверить новый Lab03 |
| 5 | `04_docker_run/lab04/readme.md` | `apt install apache2` внутри контейнера; артефакт не сохраняется | не проверено | Проверить новый Lab04 |
| 6 | `05_dockerfile_ii/lab05/readme.md` | Жёстко прописан путь `/etc/php/8.2/...` при `debian:latest` | не проверено | Проверить новый Lab05 |
| 7 | `05_dockerfile_ii/lab05/readme.md` | Путь supervisor-конфига не совпадает с `CMD` | не проверено | Проверить сборку/запуск Lab05 |
| 8 | `05_dockerfile_ii/lab05/readme.md` | WordPress распаковывается в подкаталог, а проверяется корень | не проверено | Проверить новый Lab05 |
| 9 | `05_dockerfile_ii/lab05/readme.md` | `ADD` с изменяемым URL без фиксации версии и контрольной суммы | не проверено | Проверить Dockerfile Lab05 |
| 10 | `05_dockerfile_ii/lab05/readme.md` | `VOLUME` до инициализации MariaDB | не проверено | Проверить назначение тома в Lab05 |
| 11 | `06_container_usage/lab06/readme.md` | Требуется сайт с другого предмета; `mounts/site/*` в `.gitignore` | не проверено | Проверить новый Lab06 |
| 12 | `08_docker_compose_ii/lab07/readme.md` | В задании MariaDB, в compose — `mysql:8.0` | не проверено | Проверить compose Lab07 |
| 13 | `08_docker_compose_ii/lab07/readme.md` | Устаревший `version` и `docker-compose` V1 | не проверено | Проверить compose Lab07 |
| 14 | `09_CI_CD/lab08/readme.md` | `$_GET['page']` без проверки | не проверено | Проверить код и тесты Lab06–Lab07 |
| 15 | `09_CI_CD/lab08/readme.md` | `$tests` вместо `$testFramework` | не проверено | Проверить тесты Lab09 |
| 16 | `09_CI_CD/lab08/readme.md` | `tests.php` и `test.php` | не проверено | Проверить тесты Lab09 |
| 17 | `09_CI_CD/lab08/readme.md` | В workflow собирается `containers07` | не проверено | Проверить workflow Lab09 |
| 18 | `10_image_optimization/lab09/readme.md` | `apk add nginx` без `--no-cache` | не проверено | Проверить Dockerfile Lab10 |
| 19 | `10_image_optimization/lab09/readme.md` | Несогласованные имена образов и Dockerfile | не проверено | Проверить Lab10 |
| 20 | `10_image_optimization/lab09/readme.md` | Опечатка `myngin:min` | не проверено | Проверить Lab10 |
| 21 | `11_secrets_management/lab10/readme.md` | `MYSQL_PASSWORD_FILE: userpassword` — не путь | не проверено | Проверить compose Lab11 |
| 22 | `11_secrets_management/lab10/readme.md` | Два сервиса `database` | не проверено | Проверить compose Lab11 |
| 23 | `11_secrets_management/lab10/readme.md` | Секреты не подключены к сервисам | не проверено | Проверить compose Lab11 |
| 24 | `11_secrets_management/lab10/readme.md` | Сломанные блоки кода Markdown | не проверено | Проверить документацию Lab11 |
| 25 | `11_secrets_management/lab10/readme.md` | `get_file_contents` вместо `file_get_contents` | не проверено | Проверить код Lab11 |
| 26 | `README.md`, `curriculum.md` | 12 и 13 занятий | не проверено | Проверить документацию курса |

## Примечания

- Статус `устранено в результате переработки` ставится, если старая лабораторная полностью заменена и дефект исчезает вместе с ней.
- Статус `не применимо` ставится, если конструкция больше не используется в новой реализации.
- Для каждого исправления нужно указать файл, лабораторную и способ проверки.
- Файл обновляется по мере выполнения этапов 3–10 `IMPLEMENTATION_PLAN.md`.
