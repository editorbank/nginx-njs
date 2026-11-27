# syntax=docker/dockerfile:1

ARG NGINX_HOME=/app/nginx
ARG NGINX_VERSION=1.26.3
ARG NJS_VERSION=0.8.9
ARG FROM_IMAGE=registry.astralinux.ru/library/astra/ubi18:1.8.6

# ---------- Этап 1: сборка ----------
FROM $FROM_IMAGE AS builder

ARG NGINX_HOME
ARG NGINX_VERSION
ARG NJS_VERSION

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
        build-essential wget ca-certificates git \
        libpcre2-dev libpcre3-dev zlib1g-dev libssl-dev \
        libxml2-dev libxslt1-dev \
    && rm -rf /var/lib/apt/lists/*

# Исходники nginx и njs (на теге, чтобы сборка была воспроизводимой)

# Сразу из Инета
#RUN cd /usr/src \
#    && wget -q https://nginx.org/download/nginx-${NGINX_VERSION}.tar.gz \
#    && tar -xzf nginx-${NGINX_VERSION}.tar.gz \
#    && git clone --branch ${NJS_VERSION} --depth 1 https://github.com/nginx/njs

# из локальной папки
COPY ./src/njs /usr/src/njs
COPY ./src/nginx-${NGINX_VERSION} /usr/src/nginx-${NGINX_VERSION}

# Сборка Nginx + динамический модуль njs + обычный набор флагов
WORKDIR /usr/src/nginx-${NGINX_VERSION}
RUN ./configure \
        --prefix=${NGINX_HOME} \
        --with-http_ssl_module \
        --with-http_v2_module \
        --with-stream \
        --with-http_stub_status_module \
        --add-dynamic-module=/usr/src/njs/nginx \
        \
        --with-http_realip_module \
        --with-http_sub_module \
        --with-http_gzip_static_module --with-http_gunzip_module \
        --with-http_slice_module \
        --with-stream_ssl_module \
        --with-stream_realip_module \
        --with-http_auth_request_module \
        --with-http_dav_module \
        --with-pcre-jit \
        \
    && make -j"$(nproc)" \
    && make install \
    && find ${NGINX_HOME} -type f

# ---------- Этап 2: рантайм ----------
FROM $FROM_IMAGE
ARG NGINX_HOME
# Установка Nginx и рантаймовых версий нужных ему библиотек.
COPY --from=builder ${NGINX_HOME} ${NGINX_HOME}
RUN ln ${NGINX_HOME}/sbin/nginx /usr/local/sbin/nginx \
    && apt-get update && apt-get install -y --no-install-recommends \
        libxml2 libpcre2-8-0 libpcre3 zlib1g libssl3 \
    && rm -rf /var/lib/apt/lists/*

WORKDIR ${NGINX_HOME}
EXPOSE 80

# nginx в контейнере запускаем на переднем плане
CMD ["nginx", "-g", "daemon off;"]
