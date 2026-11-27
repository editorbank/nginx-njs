set -e -x
cd "$(dirname $0)"; source ../project.properties

docker build . -t njs-test --build-arg "FROM_IMAGE=${BUILD_IMAGE}"
