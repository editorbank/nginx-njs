# syntax=docker/dockerfile:1
ARG FROM_IMAGE=nginx-njs:2

FROM $FROM_IMAGE

ARG NGINX_HOME

COPY . /app/njs-test
WORKDIR /app/njs-test
EXPOSE 8080

# тестовое приложение в контейнере запускаем на переднем плане
CMD ["sh", "/app/njs-test/entrypoint.sh"]
