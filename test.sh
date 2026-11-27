set -e -x
cd "$(dirname $0)"; source project.properties
TEST_PORT=$(( $RANDOM$RANDOM % 1000 + 8000 ))
CONTEINER_NAME=njs-test-$TEST_PORT

# тест конфига из локальной папки ./test замапленой в образ по пути /app/njs-test
docker run -it --rm \
  -v ./test:/app/njs-test \
  --name "$CONTEINER_NAME" \
  "$BUILD_IMAGE" \
  nginx -c /app/njs-test/nginx.conf \
  -t

# Запуск контейнера ...
docker run -d --rm \
  -v ./test:/app/njs-test \
  -p $TEST_PORT:8080 \
  --name "$CONTEINER_NAME" \
  "$BUILD_IMAGE" \
  nginx -c /app/njs-test/nginx.conf \
  -g 'daemon off;'
# Ждём пока запустится контейтер
sleep 1

# Вход на страницу
curl -f http://localhost:$TEST_PORT

echo OK