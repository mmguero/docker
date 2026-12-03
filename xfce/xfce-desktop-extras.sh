#!/usr/bin/env bash
#
# xfce-desktop-extras.sh
#
# The desktop pieces of deblive's 0911-custom-binaries and 0912-custom-debs hooks
# that the dotfiles' XFCE config expects: Nerd Fonts, the Nordic GTK theme, the
# Zafiro and Nordzy icon themes, and ghostty. Needs fetch in /usr/local/bin, so
# run it after container-tools-install.sh.

set -o nounset
set -o pipefail

FETCH=/usr/local/bin/fetch
DEB_ARCH="$(dpkg --print-architecture)"

if [[ -z "${GITHUB_TOKEN:-}" ]] && [[ -s /run/secrets/GITHUB_TOKEN ]]; then
  GITHUB_TOKEN="$(< /run/secrets/GITHUB_TOKEN)"
fi
if [[ -n "${GITHUB_TOKEN:-}" ]]; then
  export GITHUB_TOKEN
  export GITHUB_OAUTH_TOKEN="${GITHUB_OAUTH_TOKEN:-$GITHUB_TOKEN}"
fi

FAILED=()

# ---- fonts -----------------------------------------------------------------

mkdir -p /usr/local/share/fonts
pushd /usr/local/share/fonts >/dev/null 2>&1
for NERDFONT in DejaVuSansMono Hack LiberationMono; do
  if curl -fsSL -o ./$NERDFONT.zip "https://github.com/ryanoasis/nerd-fonts/releases/latest/download/$NERDFONT.zip"; then
    unzip -q -o ./$NERDFONT.zip || FAILED+=("font $NERDFONT")
  else
    FAILED+=("font $NERDFONT")
  fi
done
rm -f ./*Nerd*Windows*.ttf ./*.zip ./*Nerd*.otf ./*.md ./*.txt
popd >/dev/null 2>&1
chmod 755 /usr/local/share/fonts
find /usr/local/share/fonts -type f -exec chmod 644 '{}' +
fc-cache -f >/dev/null 2>&1 || true

# ---- themes ----------------------------------------------------------------

if [[ -x "$FETCH" ]]; then
  mkdir -p /usr/local/share/themes /usr/local/share/icons

  pushd /usr/local/share/themes >/dev/null 2>&1
  "$FETCH" --log-level warn \
    --repo="https://github.com/EliverLara/Nordic" \
    --tag=">=0.0.0" \
    --release-asset="Nordic(-darker|-Polar)?\.tar\.xz" . || FAILED+=("Nordic theme")
  for FILE in *.tar.xz; do
    [[ -f "$FILE" ]] && tar xf "$FILE" && rm -f "$FILE"
  done
  popd >/dev/null 2>&1

  pushd /usr/local/share/icons >/dev/null 2>&1
  rm -rf Nordzy* Zafiro*
  "$FETCH" --log-level warn \
    --repo="https://github.com/zayronxio/Zafiro-icons" \
    --tag=">=0.0.0" \
    --release-asset="Zafiro-Icons-(Dark|Light)\.tar\.xz" . || FAILED+=("Zafiro icons")
  "$FETCH" --log-level warn \
    --repo="https://github.com/alvatip/Nordzy-icon" \
    --tag=">=0.0.0" \
    --release-asset="Nordzy(-dark)?\.tar\.gz" . || FAILED+=("Nordzy icons")
  for FILE in Zafiro*.tar.*z Nordzy*.tar.*z; do
    [[ -f "$FILE" ]] && tar xf "$FILE" && rm -f "$FILE"
  done
  for DIR in Zafiro* Nordzy*; do
    [[ -d "$DIR" ]] && { gtk-update-icon-cache ./"$DIR" >/dev/null 2>&1 || true; }
  done
  popd >/dev/null 2>&1
else
  FAILED+=("themes (no fetch at $FETCH)")
fi

# ---- ghostty ---------------------------------------------------------------

# The dotfiles' XFCE panel launcher, keyboard shortcut and terminal helper all
# point at ghostty. Same community .deb that deblive's 0912 hook installs.
GH_AUTH=()
[[ -n "${GITHUB_OAUTH_TOKEN:-}" ]] && GH_AUTH=(-H "Authorization: Bearer $GITHUB_OAUTH_TOKEN")
GHOSTTY_URL="$(curl -fsSL ${GH_AUTH[@]+"${GH_AUTH[@]}"} \
                 "https://api.github.com/repos/mkasberg/ghostty-ubuntu/releases/latest" | \
               jq -r --arg re "_${DEB_ARCH}_trixie\\.deb$" \
                 '.assets[].browser_download_url | select(test($re))' | head -n 1)"
if [[ -n "$GHOSTTY_URL" ]]; then
  GHOSTTY_DEB="/tmp/$(basename "$GHOSTTY_URL")"
  if curl -fsSL -o "$GHOSTTY_DEB" "$GHOSTTY_URL"; then
    apt-get -q -y install --no-install-recommends "$GHOSTTY_DEB" || FAILED+=("ghostty")
  else
    FAILED+=("ghostty")
  fi
  rm -f "$GHOSTTY_DEB"
else
  FAILED+=("ghostty (no ${DEB_ARCH} trixie .deb found)")
fi

if (( ${#FAILED[@]} )); then
  printf 'xfce-desktop-extras.sh failed: %s\n' "${FAILED[@]}" >&2
fi
exit 0
