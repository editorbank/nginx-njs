# nginx + njs из исходников в Docker

Проект собирает **nginx из исходников** внутри Docker и подключает к нему **динамический модуль njs** (JavaScript в конфиге nginx). База — `registry.astralinux.ru/library/astra/ubi18` (Astra Linux), поэтому результат пригоден для окружений на её основе.

Версии и параметры задаются в `project.properties`: nginx `1.26.3`, njs `0.8.9`, итоговый образ `nginx-njs:1.26.3-0.8.9`, префикс установки `/app/nginx`.

## Что где

- `project.properties` — версии nginx/njs, базовый образ, имя собираемого образа.
- `init.sh` — скачивает базовый образ и исходники в `src/` (архив nginx и git-репозиторий njs на нужном теге).
- `Dockerfile` — двухэтапная сборка: `builder` компилирует nginx с флагами `--with-http_ssl_module`, `--with-http_v2_module`, `--with-stream`, `--with-http_stub_status_module` и `--add-dynamic-module=/usr/src/njs/nginx`; второй этап копирует только `/app/nginx` и рантайм-библиотеки. nginx доступен как `/usr/local/sbin/nginx`, контейнер по умолчанию слушает 80.
- `build.sh` — обёртка над `docker build` с аргументами из `project.properties`, пишет лог `build-<дата>.log`.
- `test/` — тестовое приложение: `nginx.conf` с `load_module modules/ngx_http_js_module.so` и обработчиком `hello.js` (отвечает `Hello from njs!`), плюс `Dockerfile` и `entrypoint.sh` для запуска на порту 8080.
- `test.sh` — проверяет конфиг (`nginx -t`), поднимает контейнер на случайном порту 8000–8999 и делает `curl`.
- `src/`, `*.log`, `*.bak` игнорируются git.

## Как работать

Нужны Docker с BuildKit (`docker buildx`), `curl`, `git` и доступ к реестру `registry.astralinux.ru`.

```sh
./init.sh          # один раз: скачать исходники в src/ и базовый образ
./build.sh         # собрать nginx-njs:1.26.3-0.8.9
./test.sh          # проверить конфиг и ответ njs-обработчика
```

`init.sh` можно не запускать, если `src/nginx-1.26.3` и `src/njs` уже есть: Dockerfile берёт исходники именно из локальной папки `src/`, а не из интернета (соответствующий вариант закомментирован в `Dockerfile`).

Дополнительные аргументы `docker build` передаются через `./build.sh`, альтернативный Dockerfile — первым аргументом:

```sh
./build.sh .bak/1loc.Dockerfile --no-cache
```

Ручной запуск тестового приложения поверх собранного образа:

```sh
(cd test && ./build.sh)             # образ njs-test
docker run --rm -p 8080:8080 njs-test
curl http://localhost:8080           # Hello from njs!
```

Образ со сборкой по умолчанию запускает nginx на 80 порту (`CMD ["nginx", "-g", "daemon off;"]`) и использует конфиг `/app/nginx/conf/nginx.conf`. Свой конфиг можно подключить монтированием, как это делает `test.sh`: `nginx -c /path/to/nginx.conf`.

## Как изменить версии

Отредактируйте `project.properties`, затем снова выполните `./init.sh` (удалите старые `src/nginx-<старая версия>` и архив, если версия nginx изменилась) и `./build.sh`. Имя образа пересчитается автоматически из `NGINX_VERSION` и `NJS_VERSION`; `test/Dockerfile` содержит `ARG NGINX_NJS_IMAGE` с конкретным тегом — при смене версий обновите и его, либо передайте свой тег при сборке теста.
