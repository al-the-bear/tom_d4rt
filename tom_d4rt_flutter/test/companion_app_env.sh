# shellcheck shell=bash
#
# The build environment of the companion app, for the runners that build it
# (run_base_tests.sh, run_issue_analysis_tests.sh, run_harness_tests.sh,
# start_test_profiler.sh). Sourced, not run:
#
#   . "$SCRIPT_DIR/companion_app_env.sh"
#   companion_app_env_setup
#   companion_app_pods_check "$APP_DIR" || exit 1
#
# WHY (corpusenv1). From a shell without a login profile - an agent's, an
# `ssh host cmd` - PATH is minimal and LANG is unset. On macOS the app's
# build then fails in every file, about two minutes each, with nothing but
# `The sandbox is not in sync with the Podfile.lock`:
#   - `pod` lives in /usr/local/bin or /opt/homebrew/bin, not on such a PATH,
#     so `flutter run` skips `pod install` with a warning and Xcode's
#     "[CP] Check Pods Manifest.lock" phase fails the build;
#   - with `pod` on PATH, CocoaPods still refuses an ASCII locale
#     (`Unicode Normalization not appropriate for ASCII-8BIT`).
# This sets a UTF-8 locale, finds `pod`, and stops before the first file when
# the app's Pods are out of date and nothing can install them.

# Run in the runner's own shell (not in a pipeline or `$(...)`: it exports).
# A UTF-8 locale, unless one is set already - CocoaPods reads it through Ruby's
# default external encoding (LC_ALL, then LC_CTYPE, then LANG) - and `pod`'s
# usual directories on PATH when it is not found.
companion_app_env_setup() {
  case "${LANG:-}" in
    *UTF-8* | *utf8* | *UTF8* | *utf-8*) ;;
    *) export LANG=en_US.UTF-8 ;;
  esac
  case "${LC_ALL:-}" in
    '' | *UTF-8* | *utf8* | *UTF8* | *utf-8*) ;;
    *) export LC_ALL=en_US.UTF-8 ;;
  esac
  if [ -z "${LC_ALL:-}" ]; then
    case "${LC_CTYPE:-}" in
      '' | *UTF-8* | *utf8* | *UTF8* | *utf-8*) ;;
      *) export LC_CTYPE=en_US.UTF-8 ;;
    esac
  fi
  if ! command -v pod >/dev/null 2>&1; then
    local dir
    for dir in /opt/homebrew/bin /usr/local/bin; do
      if [ -x "$dir/pod" ]; then
        export PATH="$PATH:$dir"
        break
      fi
    done
  fi
}

# 0 when the app at $1 can be built as far as CocoaPods goes; otherwise prints
# the remedy and returns 1. Reads only, so it may run in a pipeline. Only
# macOS apps with a Podfile need Pods.
companion_app_pods_check() {
  local app="$1"
  local macos="$app/macos"
  [ "$(uname -s)" = "Darwin" ] || return 0
  [ -f "$macos/Podfile" ] || return 0

  # In sync: what Xcode's "[CP] Check Pods Manifest.lock" phase compares.
  if [ -f "$macos/Podfile.lock" ] && [ -f "$macos/Pods/Manifest.lock" ] &&
    cmp -s "$macos/Podfile.lock" "$macos/Pods/Manifest.lock"; then
    return 0
  fi
  # Out of date, but `flutter run` installs them when it finds `pod`.
  if command -v pod >/dev/null 2>&1; then
    echo "== ${macos}: Pods missing or out of date; the build runs pod install ($(command -v pod)) =="
    return 0
  fi
  echo "companion app: ${macos} has no Pods in sync with its Podfile.lock," \
    "and no 'pod' on PATH to install them."
  echo "  remedy: cd ${macos} && LANG=en_US.UTF-8 pod install"
  echo "  (with CocoaPods' directory on PATH; it is not on a non-login shell's)"
  return 1
}
