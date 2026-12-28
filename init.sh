set -e -x
cd "$(dirname $0)"; source project.properties

# Качаем образ ОС локально для ускорения сборки
#docker pull $FROM_IMAGE


# Качаем исходники nginx и njs (на теге, чтобы сборка была воспроизводимой)
mkdir -p src && cd src
curl -O https://nginx.org/download/nginx-${NGINX_VERSION}.tar.gz
tar -xzf nginx-${NGINX_VERSION}.tar.gz
[ -d njs ] || git clone --branch ${NJS_VERSION} --depth 1 https://github.com/nginx/njs

echo OK