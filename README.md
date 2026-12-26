# Виртуализация и контейнеризация

Конспект курса "Виртуализация и контейнеризация". Рассчитан на 12 теоретических занятий. Для понимания материала необходимо предварительно изучить курсы "Операционные системы", "Компьютерные сети", "Базы данных".

В рамках данного курса рассматриваются основные технологии виртуализации (на базе Qemu) и контейнеризация приложений (на базе Docker). Рассматриваются основные понятия, создание виртуальных машин, создание образов, запуск контейнеров, взаимодействие с контейнерами, оркестрация контейнеров, CI / CD процессы, оптимизация образов.

По окончании курса студенты смогут:

- Понимать основные понятия виртуализации и контейнеризации;
- Создавать и настраивать виртуальные машины с использованием Qemu;
- Создавать и настраивать контейнеры с использованием Docker;
- Использовать Dockerfile для создания образов контейнеров;
- Создавать и управлять многоконтейнерными приложениями с использованием docker-compose;
- Интегрировать контейнеры в CI / CD процессы;
- Оптимизировать образы контейнеров.

Репозиторий с материалами курса доступен на [GitHub](https://github.com/mcroitor/app_containerization_ru).

- [словарь терминов](glossary.md)

## Практическая часть

Лабораторные работы образуют один сквозной проект `mysite` — сайт, показывающий страницы из MariaDB. Проект последовательно проходит путь от статического сайта и виртуальной машины до Docker, Compose, CI/CD, оптимизации, секретов и production-релиза.

- 12 лабораторных работ соответствуют 12 темам;
- каждая работа рассчитана на одно занятие 60 минут;
- исходные состояния и контрольные точки описаны в [`starter/README.md`](starter/README.md);
- самопроверка выполняется через `check.sh labNN`;
- итоговый продукт — релиз `v1.0.1` с двумя опубликованными образами.

## Git-процесс

Каждая лабораторная выполняется в отдельной ветке `work/labNN`. После слияния Pull Request создаётся тег `labNN`; тег отправляется командой `git push origin tag labNN`. Слияние выполняется через **Create a merge commit**.

Все команды в лабораторных работах рассчитаны на Bash. Пользователи Windows могут использовать Git Bash или WSL. Для `git switch` нужен Git 2.23 или новее.

## Темы

1. [Введение / История](01_intro/README.md) — [lab01](01_intro/lab01/readme.md)
2. [Виртуализация](02_virtual/README.md) — [lab02](02_virtual/lab02/readme.md)
3. [Синтаксис Dockerfile](03_dockerfile_i/README.md) — [lab03](03_dockerfile_i/lab03/readme.md)
4. [Запуск контейнеризированных приложений](04_docker_run/README.md) — [lab04](04_docker_run/lab04/readme.md)
5. [Дополнительные директивы Dockerfile](05_dockerfile_ii/README.md) — [lab05](05_dockerfile_ii/lab05/readme.md)
6. [Взаимодействие с контейнером](06_container_usage/README.md) — [lab06](06_container_usage/lab06/readme.md)
7. [Создание кластера контейнеров при помощи Docker Compose](07_docker_compose_i/README.md) — [lab07](07_docker_compose_i/lab07/readme.md)
8. [Особенности настройки кластера контейнеров](08_docker_compose_ii/README.md) — [lab08](08_docker_compose_ii/lab08/readme.md)
9. [Непрерывные интеграция и доставка (CI / CD)](09_CI_CD/README.md) — [lab09](09_CI_CD/lab09/readme.md)
10. [Оптимизация образа контейнера](10_image_optimization/README.md) — [lab10](10_image_optimization/lab10/readme.md)
11. [Управление секретами](11_secrets_management/README.md) — [lab11](11_secrets_management/lab11/readme.md)
12. [Рекомендации при разработке контейнеров](12_best_practicies/README.md) — [lab12](12_best_practicies/lab12/readme.md)

## Дополнительные материалы

- [Дополнительные материалы](additional/readme.md)

## Примеры

- [Примеры](examples/README.md)

## Библиография

1. Маркелов А. А., __Введение в технологии контейнеров и Kubernetes__ Москва: ДМКб Пресс, 2019.
2. [Finnix, __50 вопросов по Docker, которые задают на собеседованиях, и ответы на них__, Habr.com, 2020](https://habr.com/ru/companies/southbridge/articles/528206/)
3. [1shaman, __Лучшие альтернативы для Docker__, Habr.com, 2022](https://habr.com/ru/companies/first/articles/598337/)
4. [simust, __Основы контейнеризации (обзор Docker и Podman)__, Habr.com, 2022](https://habr.com/ru/articles/659049/)
5. [Bibin Wilson, Shishir Khandelwal, __How to Reduce Docker Image Size: 6 Optimization Methods__, devopscube.com, 2022](https://devopscube.com/reduce-docker-image-size/)
6. Vaibhav Kohli, Rajdeep Dua, John Wooten, __Troubleshooting Docker__, Packt, 2017
7. [Что такое виртуализация?, AWS, aws.amazon.com](https://aws.amazon.com/ru/what-is/virtualization/)
8. [simust, Основы виртуализации (обзор), habr.com, 2022-03-28](https://habr.com/ru/articles/657677/)
9. [Система виртуализации QEMU, calculate-linux.org, 2020-01-24](https://wiki.calculate-linux.org/ru/qemu)
10. [Compose Spec, docker.com](https://github.com/compose-spec/compose-spec)
