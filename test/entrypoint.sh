#!/bin/sh
nginx -V
mkdir -p /tmp/nginx/client_body \
         /tmp/nginx/proxy \
         /tmp/nginx/fastcgi \
         /tmp/nginx/uwsgi \
         /tmp/nginx/scgi
exec nginx -c /app/njs-test/nginx.conf -e /tmp/nginx/error.log -g 'daemon off;'