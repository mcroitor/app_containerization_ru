# Лабораторная работа №6. Тест: взаимодействие контейнеров nginx + php-fpm

**Время:** 10 минут. **Вопросов:** 10. **Максимум:** 10 баллов. В шкале лабораторной тест даёт 3 балла (`×0,3`).

**Инструкция.** Выберите один правильный ответ. Тест выполняется в аудитории, без телефонов и интернета. Команды и фрагменты конфигурации приведены в вопросах; отдельный справочный лист не требуется.

## Вопросы

**1.** Какая команда создаёт пользовательскую сеть `internal`?

- a) `docker network connect internal`
- b) `docker network create internal`
- c) `docker create network internal`
- d) `docker run --network internal`

**2.** Какая команда запускает контейнер `backend` на сети `internal` с монтированием `./mounts/site` в `/var/www/html`?

- a) `docker run -d --name backend -p 9000:9000 -v ./mounts/site:/var/www/html php:8.4.27-fpm`
- b) `docker run -d --name backend --network internal -v ./mounts/site:/var/www/html nginx:1.23-alpine`
- c) `docker run -d --name backend --network internal -v ./mounts/site:/var/www/html php:8.4.27-fpm`
- d) `docker run -d --name backend --network internal -v /var/www/html:./mounts/site php:8.4.27-fpm`

**3.** Сайт должен открываться на `http://localhost:8080`. Какой фрагмент нужно добавить в команду запуска `frontend`?

- a) `-p 8080:80`
- b) `-p 80:8080`
- c) `-p 8080`
- d) `--expose 8080`

**4.** Какой `fastcgi_pass` правильно направляет PHP-запросы из nginx в контейнер `backend`?

- a) `fastcgi_pass backend:80;`
- b) `fastcgi_pass 127.0.0.1:9000;`
- c) `fastcgi_pass localhost:80;`
- d) `fastcgi_pass backend:9000;`

**5.** Зачем оба контейнера — `frontend` и `backend` — монтируют одну и ту же директорию `./mounts/site` в `/var/www/html`?

- a) чтобы Docker автоматически собрал образ
- b) nginx отдаёт статику, а php-fpm находит те же скрипты
- c) чтобы nginx мог публиковать порт 80
- d) чтобы php-fpm получил доступ к Docker daemon

**6.** Что показывает команда `docker network inspect internal`?

- a) список образов
- b) историю сборки Dockerfile
- c) контейнеры, подключённые к сети, и её параметры
- d) опубликованные порты хоста

**7.** Какая команда покажет журнал контейнера `frontend`?

- a) `docker logs frontend`
- b) `docker exec frontend logs`
- c) `docker ps frontend`
- d) `docker network logs frontend`

**8.** Что вероятнее всего произойдёт, если `frontend` запустить без флага `--network internal`?

- a) сайт будет работать, потому что порт 80 опубликован
- b) Docker автоматически подключит `frontend` к сети `backend`
- c) php-fpm перезапустится
- d) nginx не сможет разрешить имя `backend`, вернётся 502

**9.** Зачем в nginx используется `try_files $uri $uri/ /index.php?$args;`?

- a) чтобы включить модуль PHP в nginx
- b) чтобы отдать существующий файл, иначе передать запрос в `index.php`
- c) чтобы смонтировать директорию сайта
- d) чтобы перезапустить php-fpm при ошибке

**10.** Какая команда позволяет проверить содержимое `/var/www/html` внутри контейнера `backend`?

- a) `docker run -it backend sh`
- b) `docker attach backend`
- c) `docker exec -it backend sh`
- d) `docker logs -it backend`
