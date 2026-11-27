# syntax=docker/dockerfile:1
ARG NGINX_NJS_IMAGE=nginx-njs:1.26.3-0.8.9

FROM $NGINX_NJS_IMAGE

ARG NGINX_HOME

COPY . /app/njs-test
WORKDIR /app/njs-test
EXPOSE 8080

# тестовое приложение в контейнере запускаем на переднем плане
CMD ["sh", "/app/njs-test/entrypoint.sh"]
