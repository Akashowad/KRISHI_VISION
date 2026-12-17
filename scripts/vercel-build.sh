#!/usr/bin/env bash
set -euo pipefail

FLUTTER_VERSION="3.38.7"
FLUTTER_ARCHIVE="flutter_linux_${FLUTTER_VERSION}-stable.tar.xz"
curl --fail --location --retry 3 \
  "https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/${FLUTTER_ARCHIVE}" \
  --output "/tmp/${FLUTTER_ARCHIVE}"
tar -xJf "/tmp/${FLUTTER_ARCHIVE}" -C /tmp
export PATH="/tmp/flutter/bin:${PATH}"

cd "${VERCEL_PROJECT_ROOT:-$(pwd)}/krishi frontend"
flutter --version
flutter pub get
flutter build web --release \
  --dart-define="API_BASE_URL=${API_BASE_URL:?Set API_BASE_URL in Vercel project environment variables}"
