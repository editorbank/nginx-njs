# Changelog

Все значимые изменения проекта фиксируются здесь.

## [2] — 2026-11-27

### Добавлено

- Дополнительные модули nginx: `realip`, `sub`, `gzip_static`, `gunzip`, `slice`, `stream_ssl`, `stream_realip`, `auth_request`, `dav`, а также `--with-pcre-jit`.
- Проверка версии собранного nginx (`nginx -V`) в `test.sh`.

### Изменено

- Тег итогового образа задаётся через `BUILD_VERSION` (`nginx-njs:2`) вместо комбинации версий nginx и njs.
- `test/build.sh` читает `project.properties` и передаёт тег базового образа через `FROM_IMAGE`.
- Имена логов сборки используют формат `build-YYmmdd-HHMMSS.log`.
- Тестовый конфиг использует временные файлы в `/tmp` вместо `/tmp/nginx`.
- Исправлена опечатка `CONTEINER_NAME` → `CONTAINER_NAME` в `test.sh`.

## [1] — 2026-11-27

### Добавлено

- Первоначальная версия проекта: сборка nginx `1.26.3` из исходников в Docker с динамическим модулем njs `0.8.9` на базе Astra Linux UBI `1.8.6`.
- Скрипты `init.sh`, `build.sh`, `test.sh` и тестовое приложение в `test/` с обработчиком `hello.js`.
- `README.md` с описанием структуры проекта и порядка сборки.
