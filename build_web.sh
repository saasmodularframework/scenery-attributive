#!/usr/bin/env bash
set -euo pipefail

FLUTTER_DIR="${PWD}/_flutter"

if [ ! -d "${FLUTTER_DIR}/.git" ]; then
  rm -rf "${FLUTTER_DIR}"
  git clone --depth 1 -b stable https://github.com/flutter/flutter.git "${FLUTTER_DIR}"
else
  git -C "${FLUTTER_DIR}" fetch --depth 1 origin stable
  git -C "${FLUTTER_DIR}" reset --hard FETCH_HEAD
fi

export PATH="${FLUTTER_DIR}/bin:${PATH}"

flutter config --no-analytics --enable-web
flutter precache --web
flutter pub get
flutter build web --release \
  --dart-define=PARALLEL_API_KEY="${PARALLEL_API_KEY:-}" \
  --dart-define=EMAILJS_SERVICE_ID="${EMAILJS_SERVICE_ID:-}" \
  --dart-define=EMAILJS_TEMPLATE_ID="${EMAILJS_TEMPLATE_ID:-}" \
  --dart-define=EMAILJS_PUBLIC_KEY="${EMAILJS_PUBLIC_KEY:-}"