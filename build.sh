set -xueo pipefail
cd "$(dirname $0)"; source project.properties

[ -f "${1:-}" ] && { DOCKERFILE=$1; shift 1; } || DOCKERFILE="./Dockerfile"

$docker build . \
  -t "$BUILD_IMAGE" \
  -f $DOCKERFILE \
  --build-arg "FROM_IMAGE=${FROM_IMAGE}" \
  --build-arg "NGINX_VERSION=${NGINX_VERSION}" \
  --build-arg "NJS_VERSION=${NJS_VERSION}" \
  --progress=plain $@ 2>&1 | tee build.log #-$(date +%y%m%d-%H%M%S).log

echo OK