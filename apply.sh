#!/usr/bin/env bash
set -euo pipefail

if [[ "${EUID}" -ne 0 ]]; then
    echo "ERROR: apply.sh must be run as root (try: sudo ./apply.sh)." >&2
    exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OVERLAY_DIR="${SCRIPT_DIR}/overlay"
VERSION="unknown"
if [[ -f "${SCRIPT_DIR}/VERSION" ]]; then
    VERSION="$(tr -d '\r\n' < "${SCRIPT_DIR}/VERSION")"
fi

if [[ ! -d "${OVERLAY_DIR}" ]]; then
    echo "ERROR: Overlay directory not found: ${OVERLAY_DIR}" >&2
    exit 1
fi

echo "Applying Cinder OS update overlay v${VERSION}..."

while IFS= read -r -d '' src_file; do
    rel_path="${src_file#"${OVERLAY_DIR}"/}"

    # Safety guard: never touch /home/
    if [[ "${rel_path}" == home/* || "${rel_path}" == "home" ]]; then
        echo "Skipping protected path: /${rel_path}"
        continue
    fi

    dest_file="/${rel_path}"
    if [[ "${rel_path}" == usr/local/bin/* ]]; then
        install -Dm755 "${src_file}" "${dest_file}"
    else
        install -Dm644 "${src_file}" "${dest_file}"
    fi
    echo "  Installed ${dest_file}"
done < <(find "${OVERLAY_DIR}" -type f -print0 | sort -z)

echo "Cinder OS update overlay v${VERSION} applied successfully."
