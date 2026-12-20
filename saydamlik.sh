#!/usr/bin/env bash
# Zen Browser, Ghostty ve Nautilus (Dosyalar) için saydamlık ayarlarını kurar.
# Tekrar tekrar çalıştırılabilir: var olan ayarları günceller, çift kayıt üretmez.
#
# Kullanım:  ./saydamlik.sh
# Ayarlanabilir değerler (isteğe bağlı):
#   GHOSTTY_OPACITY=0.85 NAUTILUS_OPACITY=0.68 ./saydamlik.sh

set -euo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
GHOSTTY_OPACITY="${GHOSTTY_OPACITY:-0.85}"
NAUTILUS_OPACITY="${NAUTILUS_OPACITY:-0.68}"
STAMP="$(date +%Y%m%d-%H%M%S)"

yesil() { printf '\033[32m✔ %s\033[0m\n' "$*"; }
sari()  { printf '\033[33m! %s\033[0m\n' "$*"; }
baslik(){ printf '\n\033[1m== %s\033[0m\n' "$*"; }

# Dosya farklıysa yedekleyip yenisini koyar.
kopyala() {
  local kaynak="$1" hedef="$2"
  if [[ -f "$hedef" ]] && ! cmp -s "$kaynak" "$hedef"; then
    cp "$hedef" "$hedef.yedek-$STAMP"
    sari "Eski dosya yedeklendi: $hedef.yedek-$STAMP"
  fi
  cp "$kaynak" "$hedef"
}

# ---------------------------------------------------------------- Zen
zen_profilleri() {
  local kok ini
  for kok in "$HOME/.config/zen" "$HOME/.zen" \
             "$HOME/.var/app/app.zen_browser.zen/.zen" \
             "$HOME/.var/app/app.zen_browser.zen/config/zen"; do
    ini="$kok/profiles.ini"
    [[ -f "$ini" ]] || continue
    # Kullanımdaki profiller: [Install...] bölümlerindeki Default= satırları
    awk -F= '/^\[Install/{i=1;next} /^\[/{i=0} i && $1=="Default"{print $2}' "$ini" |
      while IFS= read -r yol; do
        [[ -n "$yol" && -d "$kok/$yol" ]] && printf '%s\n' "$kok/$yol"
      done
  done | sort -u
}

zen_kur() {
  baslik "Zen Browser"
  local profiller
  profiller="$(zen_profilleri)"
  if [[ -z "$profiller" ]]; then
    sari "Zen profili bulunamadı. Zen'i bir kez açıp kapat, sonra bu scripti tekrar çalıştır."
    return
  fi
  if pgrep -f -i 'zen-bin|/zen/zen$' >/dev/null 2>&1; then
    sari "Zen şu an açık: ayarlar Zen yeniden başlatılınca devreye girer."
  fi

  local p pref
  while IFS= read -r p; do
    # user.js: aynı ayar varsa eski satırını silip yenisini ekle
    touch "$p/user.js"
    while IFS= read -r satir; do
      if [[ "$satir" =~ user_pref\(\"([^\"]+)\" ]]; then
        pref="${BASH_REMATCH[1]}"
        grep -vF "user_pref(\"$pref\"" "$p/user.js" > "$p/user.js.tmp" || true
        mv "$p/user.js.tmp" "$p/user.js"
        printf '%s\n' "$satir" >> "$p/user.js"
      fi
    done < "$DIR/zen/user.js"

    mkdir -p "$p/chrome"
    kopyala "$DIR/zen/userChrome.css"  "$p/chrome/userChrome.css"
    kopyala "$DIR/zen/userContent.css" "$p/chrome/userContent.css"
    yesil "Zen profili ayarlandı: $p"
  done <<< "$profiller"

  # Dark Reader: koyu yazıları açık renge çevirir (saydam arka planlarda okunurluk).
  # Zen kurulum klasöründeki distribution/policies.json ile otomatik kurulur.
  local kurulum
  for kurulum in "$HOME/.tarball-installations/zen" /opt/zen /usr/lib/zen; do
    [[ -x "$kurulum/zen" ]] || continue
    if [[ -w "$kurulum" ]]; then
      mkdir -p "$kurulum/distribution"
      kopyala "$DIR/zen/policies.json" "$kurulum/distribution/policies.json"
    else
      sudo mkdir -p "$kurulum/distribution"
      sudo cp "$DIR/zen/policies.json" "$kurulum/distribution/policies.json"
    fi
    yesil "Dark Reader politikası kuruldu: $kurulum/distribution/policies.json"
  done

  sari "Elle yapılacak: Zen'de çalışma alanı rengini seçtiğin yerdeki saydamlık (opacity) kaydırıcısını ~0.68'e çek."
}

# ---------------------------------------------------------------- Ghostty
ghostty_kur() {
  baslik "Ghostty"
  local conf="$HOME/.config/ghostty/config"
  mkdir -p "$(dirname "$conf")"
  if [[ ! -f "$conf" ]]; then
    cp "$DIR/ghostty/config" "$conf"
    yesil "Ghostty ayarları (tema dahil) kuruldu: $conf"
  else
    yesil "Var olan Ghostty ayarı korunuyor, sadece saydamlık güncelleniyor."
  fi
  if grep -qE '^\s*background-opacity\s*=' "$conf"; then
    sed -i -E "s/^\s*background-opacity\s*=.*/background-opacity = $GHOSTTY_OPACITY/" "$conf"
  else
    printf '\nbackground-opacity = %s\n' "$GHOSTTY_OPACITY" >> "$conf"
  fi
  yesil "Ghostty background-opacity = $GHOSTTY_OPACITY (yeni pencerelerde ya da Ctrl+Shift+F5 ile)"
}

# ---------------------------------------------------------------- Nautilus
nautilus_kur() {
  baslik "Nautilus (Dosyalar)"
  local css="$HOME/.config/gtk-4.0/gtk.css"
  local bas="/* >>> debian-saydamlik nautilus >>> */"
  local son="/* <<< debian-saydamlik nautilus <<< */"
  mkdir -p "$(dirname "$css")"
  touch "$css"

  # Eski bloğu (işaretli) çıkar, yenisini ekle
  awk -v b="$bas" -v s="$son" '$0==b{skip=1} !skip{print} $0==s{skip=0}' "$css" > "$css.tmp"
  {
    cat "$css.tmp"
    printf '%s\n' "$bas"
    sed "s/__OPACITY__/$NAUTILUS_OPACITY/" "$DIR/gtk/nautilus.css"
    printf '%s\n' "$son"
  } > "$css"
  rm -f "$css.tmp"
  yesil "Nautilus saydamlığı = $NAUTILUS_OPACITY ($css)"
  sari "Dosyalar açıksa kapatıp aç:  nautilus -q"
}

zen_kur
ghostty_kur
nautilus_kur
printf '\n\033[1mBitti.\033[0m Zen ve Dosyalar\x27ı yeniden başlatınca saydamlık devreye girer.\n'
