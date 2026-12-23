set -euo pipefail
source "$(dirname "$0")/common.sh"
source "$(dirname "$0")/install-common.sh"

type=tar.gz
source "$(dirname "$0")/archive-checks.sh"

finish
