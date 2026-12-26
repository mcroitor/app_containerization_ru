# Лабораторная работа №2. Развёртывание в виртуальной машине

## Цель

Освоить создание и настройку виртуальной машины QEMU.

## Пререквизиты

- Lab01;
- базовые команды Linux;
- понятия IP-адреса и порта.

## Исходное состояние

Статический сайт из Lab01.

## Инструменты

- QEMU;
- подготовленный QCOW2-образ Alpine Linux;
- SSH-клиент;
- `scp`.

## Git-процесс

Работа выполняется в ветке `work/lab02`:

```bash
git switch -c work/lab02
```

## Обязательная часть

1. Получите подготовленный `alpine-base.qcow2` у преподавателя.
2. Создайте overlay-диск:
3. Настройте 2 vCPU и 1 ГБ RAM.
4. Настройте проброс портов `127.0.0.1:8080:80` и `127.0.0.1:2222:22`.
5. Запустите VM и подключитесь по SSH:

```bash
qemu-img create -f qcow2 -b alpine-base.qcow2 -F qcow2 lab02.qcow2
qemu-system-x86_64 -m 1G -smp 2 \
  -drive file=lab02.qcow2,if=virtio \
  -netdev user,id=net0,hostfwd=tcp:127.0.0.1:8080-:80,hostfwd=tcp:127.0.0.1:2222-:22 \
  -device virtio-net-pci,netdev=net0
```

```bash
ssh -p 2222 student@127.0.0.1
```

6. Установите nginx в Alpine:

```bash
sudo apk add nginx
sudo rc-update add nginx default
sudo rc-service nginx start
```

7. Скопируйте сайт с хоста (команду `scp` выполняйте в терминале хоста, а не внутри SSH-сеанса):

```bash
scp -P 2222 -r site/static student@127.0.0.1:/tmp/site
ssh -p 2222 student@127.0.0.1
sudo rm -rf /var/www/html/*
sudo cp -r /tmp/site/* /var/www/html/
```

8. Проверьте, что nginx обслуживает `/var/www/html`:

```bash
sudo nginx -T | grep root
```

9. Откройте `http://localhost:8080` и убедитесь, что страница отображается.

## Индивидуальное задание

Измените пробрасываемый порт или параметры VM и проверьте доступность сайта.

## Ожидаемый результат

Сайт доступен через проброшенный порт виртуальной машины.

## Самопроверка

```bash
VM_URL=http://localhost:8080 ./check.sh lab02
```

## Критерии завершения

- VM создана и запускается;
- nginx установлен;
- сайт доступен через проброшенный порт;
- `check.sh lab02` проходит.

## Дополнительные задания

- настройте SSH-ключ вместо пароля;
- ограничьте ресурсы VM.

## Заготовка

Исходное состояние и команда получения заготовки описаны в [`starter/README.md`](../../starter/README.md).

## Завершение работы

Зафиксируйте результат в Git:

```bash
git add .
git commit -m "Complete lab02"
git push -u origin work/lab02
```

Создайте Pull Request из `work/lab02` в `main`, выберите **Create a merge commit** и слейте его.

После слияния обновите `main` и создайте тег:

```bash
git switch main
git pull origin main
git tag lab02
git push origin tag lab02
```

Перед завершением остановите VM командой `poweroff` и освободите порты `8080` и `2222`.
