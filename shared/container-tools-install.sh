#!/usr/bin/env bash
#
# container-tools-install.sh
#
# Runs during an image build. Installs gruntwork-io/fetch, then hands off to
# install-user-local-binaries.sh from mmguero/dotfiles to pull release binaries
# into /usr/local/bin instead of ~/.local/bin. Optionally installs the asdf binary.
#
# _DownloadViaFetch is pulled out of development_setup.sh rather than copied
# here, so the container always uses the same unpack logic as the dotfiles.
#
# Environment (all optional):
#   LOCAL_BIN_PATH               default /usr/local/bin
#   LOCAL_DATA_PATH              default /usr/local/share
#   DOTFILES_DIR                 directory holding development_setup.sh and
#                                install-user-local-binaries.sh (default /tmp/dotfiles)
#   USER_LOCAL_BINARIES_EXCLUDE  space-separated tool names to skip
#   USER_LOCAL_BINARIES_STRICT   "true" to fail the build if any tool fails
#   INSTALL_ASDF                 "true" to also install the asdf-vm/asdf release binary
#   GITHUB_TOKEN                 or a build secret mounted at /run/secrets/GITHUB_TOKEN

set -o nounset
set -o pipefail

export LOCAL_BIN_PATH="${LOCAL_BIN_PATH:-/usr/local/bin}"
export LOCAL_DATA_PATH="${LOCAL_DATA_PATH:-/usr/local/share}"
export LINUX_CPU="$(uname -m)"
DOTFILES_DIR="${DOTFILES_DIR:-/tmp/dotfiles}"
DEV_SETUP="$DOTFILES_DIR/development_setup.sh"
INSTALLER="$DOTFILES_DIR/install-user-local-binaries.sh"
EXCLUDE="${USER_LOCAL_BINARIES_EXCLUDE:-}"
STRICT="${USER_LOCAL_BINARIES_STRICT:-false}"
INSTALL_ASDF="${INSTALL_ASDF:-false}"

# Prefer the build secret so the token never lands in image history.
if [[ -z "${GITHUB_TOKEN:-}" ]] && [[ -s /run/secrets/GITHUB_TOKEN ]]; then
  GITHUB_TOKEN="$(< /run/secrets/GITHUB_TOKEN)"
fi
if [[ -n "${GITHUB_TOKEN:-}" ]]; then
  export GITHUB_TOKEN
  export GITHUB_OAUTH_TOKEN="${GITHUB_OAUTH_TOKEN:-$GITHUB_TOKEN}"
fi

mkdir -p "$LOCAL_BIN_PATH"

# ---- fetch ---------------------------------------------------------------

FETCH="$LOCAL_BIN_PATH/fetch"
FETCH_ALT_URL=
case "$LINUX_CPU" in
  x86_64|amd64)
    GO_ARCH=amd64
    FETCH_URL="https://github.com/gruntwork-io/fetch/releases/latest/download/fetch_linux_amd64"
    FETCH_ALT_URL="https://filedn.com/lqGgqyaOApSjKzN216iPGQf/Software/Linux/fetch_linux_amd64"
    ;;
  aarch64|arm64)
    GO_ARCH=arm64
    FETCH_URL="https://github.com/gruntwork-io/fetch/releases/latest/download/fetch_linux_arm64"
    ;;
  *)
    echo "gruntwork-io/fetch has no build for $LINUX_CPU" >&2
    exit 1
    ;;
esac

_TryFetchUrl() {
  curl -fsSL -o "$FETCH" "$1" && chmod 755 "$FETCH" && "$FETCH" --version >/dev/null 2>&1
}

if ! "$FETCH" --version >/dev/null 2>&1; then
  if ! _TryFetchUrl "$FETCH_URL"; then
    if [[ -z "$FETCH_ALT_URL" ]] || ! _TryFetchUrl "$FETCH_ALT_URL"; then
      echo "Could not download and/or execute fetch" >&2
      rm -f "$FETCH"
      exit 1
    fi
  fi
fi

# ---- _DownloadViaFetch from the dotfiles -----------------------------------

if [[ ! -r "$DEV_SETUP" ]] || [[ ! -r "$INSTALLER" ]]; then
  echo "Missing $DEV_SETUP or $INSTALLER" >&2
  exit 1
fi

# --progress just floods the build log, so drop it (deblive's 0911 hook does the same)
source <(sed -n '/^function _DownloadViaFetch {/,/^}/p' "$DEV_SETUP" | sed 's/ --progress//')
if ! declare -F _DownloadViaFetch >/dev/null; then
  echo "Could not find _DownloadViaFetch in $DEV_SETUP" >&2
  exit 1
fi
export -f _DownloadViaFetch

# ---- pick tools and install ----------------------------------------------

declare -A SKIP=()
for name in $EXCLUDE; do SKIP[$name]=1; done

TOOLS=()
while IFS= read -r name; do
  [[ -n "$name" ]] && [[ -z "${SKIP[$name]:-}" ]] && TOOLS+=("$name")
done < <(bash "$INSTALLER" -l)

RC=0
if (( ${#TOOLS[@]} )); then
  FETCH="$FETCH" bash "$INSTALLER" -y "${TOOLS[@]}" || RC=$?
else
  echo "No tools selected for $LINUX_CPU" >&2
fi

# ---- asdf ------------------------------------------------------------------

# asdf 0.16+ is a single Go binary; each user's data still goes in ASDF_DATA_DIR
# (the dotfiles' rc.d/04_envs.bashrc sets that to ~/.asdf)
if [[ "$INSTALL_ASDF" == "true" ]]; then
  ASDF_TMP="$(mktemp -d)"
  _DownloadViaFetch "https://github.com/asdf-vm/asdf|^asdf-v.+-linux-${GO_ARCH}\.tar\.gz$|$ASDF_TMP/asdf.tar.gz" || RC=1
  rm -rf "$ASDF_TMP"
  "$LOCAL_BIN_PATH"/asdf version >/dev/null 2>&1 || { echo "asdf did not install" >&2; RC=1; }
fi

# tar as root keeps the archive's owner, so tidy that up
find "$LOCAL_BIN_PATH" -mindepth 1 -maxdepth 1 -type f ! -user root -exec chown root:root '{}' +

if (( RC != 0 )); then
  if [[ "$STRICT" == "true" ]]; then
    exit "$RC"
  fi
  echo "Some tools failed (listed above); continuing since USER_LOCAL_BINARIES_STRICT=$STRICT" >&2
fi
exit 0
