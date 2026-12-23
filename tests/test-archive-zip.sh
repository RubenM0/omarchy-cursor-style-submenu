set -euo pipefail
source "$(dirname "$0")/common.sh"
source "$(dirname "$0")/install-common.sh"

type=zip
source "$(dirname "$0")/archive-checks.sh"

finish
