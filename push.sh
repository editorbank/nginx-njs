set -xueo pipefail
cd "$(dirname $0)"; source project.properties

$docker push "$BUILD_IMAGE"

echo OK