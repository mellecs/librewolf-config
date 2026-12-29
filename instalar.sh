#!/usr/bin/env bash
# Instala esta configuracion en LibreWolf (Linux y macOS).
set -euo pipefail

AQUI="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONF="$AQUI/config"
RESPALDO="respaldo-librewolf-config"
ARCHIVOS="user.js customKeys.json chrome/acento.css chrome/userChrome.css chrome/userContent.css"

uso() {
  cat <<'FIN'
Uso:
  ./instalar.sh                     instala o actualiza la configuracion
  ./instalar.sh --color '#00acff'   instala y cambia el color de acento
  ./instalar.sh --deshacer          restaura lo que habia antes
  ./instalar.sh --perfil RUTA       usa ese perfil en vez de detectarlo
FIN
}
error() { echo "Error: $*" >&2; exit 1; }

COLOR=""; PERFIL=""; DESHACER=0
while [ $# -gt 0 ]; do
  case "$1" in
    --color)    [ $# -ge 2 ] || error "falta el color"; COLOR="$2"; shift 2 ;;
    --perfil)   [ $# -ge 2 ] || error "falta la ruta"; PERFIL="$2"; shift 2 ;;
    --deshacer) DESHACER=1; shift ;;
    -h|--help)  uso; exit 0 ;;
    *)          uso >&2; exit 1 ;;
  esac
done
if [ -n "$COLOR" ] && ! printf '%s' "$COLOR" | grep -qE '^#[0-9a-fA-F]{6}$'; then
  error "el color debe tener la forma #rrggbb, por ejemplo '#00acff'"
fi

# Imprime el perfil que LibreWolf abre por defecto dentro de la carpeta $1.
perfil_de() {
  local raiz="$1" rel=""
  [ -f "$raiz/profiles.ini" ] || return 1
  rel="$(awk -F= '/^\[/{s=$0} s ~ /^\[Install/ && $1=="Default"{sub(/^[^=]*=/,""); print; exit}' "$raiz/profiles.ini" | tr -d '\r')"
  if [ -z "$rel" ]; then
    rel="$(awk -F= '/^\[/{p=""} $1=="Path"{sub(/^[^=]*=/,""); p=$0; if(!u)u=p} $1=="Default"&&$2+0==1&&p{d=p} END{print d?d:u}' "$raiz/profiles.ini" | tr -d '\r')"
  fi
  [ -n "$rel" ] || return 1
  case "$rel" in /*) ;; *) rel="$raiz/$rel" ;; esac
  [ -d "$rel" ] && printf '%s\n' "$rel"
}

RAIZ=""
if [ -n "$PERFIL" ]; then
  [ -d "$PERFIL" ] || error "no existe el perfil $PERFIL"
  PERFIL="$(cd "$PERFIL" && pwd)"
  RAIZ="$(dirname "$PERFIL")"
  [ "$(basename "$RAIZ")" = "Profiles" ] && RAIZ="$(dirname "$RAIZ")"
else
  for r in \
    "${XDG_CONFIG_HOME:-$HOME/.config}/librewolf/librewolf" \
    "$HOME/.librewolf" \
    "$HOME/.var/app/io.gitlab.librewolf-community/config/librewolf/librewolf" \
    "$HOME/.var/app/io.gitlab.librewolf-community/.librewolf" \
    "$HOME/Library/Application Support/librewolf"; do
    if PERFIL="$(perfil_de "$r")"; then RAIZ="$r"; break; fi
  done
  [ -n "$RAIZ" ] || error "no encuentro ningun perfil. Abre LibreWolf una vez, cierralo y repite."
fi

abierto() {
  if [ -L "$PERFIL/lock" ]; then
    local pid; pid="$(readlink "$PERFIL/lock")"; pid="${pid##*+}"
    case "$pid" in ''|*[!0-9]*) return 1 ;; esac
    kill -0 "$pid" 2>/dev/null
  elif [ "$(uname)" = "Darwin" ]; then
    pgrep -xi librewolf >/dev/null
  else
    return 1
  fi
}

B="$PERFIL/$RESPALDO"
CFG="librewolf.overrides.cfg"

# Lanzador (solo Linux con LibreWolf del sistema): arregla los iconos y abre
DATOS="${XDG_DATA_HOME:-$HOME/.local/share}"
APP="$DATOS/librewolf-config"
MENU="$DATOS/applications/librewolf.desktop"
SISTEMA="/usr/share/applications/librewolf.desktop"
MARCA="X-Librewolf-Config=true"

if [ "$DESHACER" = 1 ]; then
  [ -d "$B" ] || error "no hay respaldo en $PERFIL"
  if abierto; then error "cierra LibreWolf antes de deshacer"; fi
  # Quitar de prefs.js los valores que puso user.js
  if [ -f "$PERFIL/user.js" ] && [ -f "$PERFIL/prefs.js" ]; then
    awk -F'"' 'NR==FNR{if(/^user_pref\(/)n[$2]=1; next} !(/^user_pref\(/ && ($2 in n))' \
      "$PERFIL/user.js" "$PERFIL/prefs.js" > "$PERFIL/prefs.js.nuevo"
    mv "$PERFIL/prefs.js.nuevo" "$PERFIL/prefs.js"
  fi
  for a in $ARCHIVOS; do
    rm -f "$PERFIL/$a"
    if [ -f "$B/$a" ]; then cp "$B/$a" "$PERFIL/$a"; fi
  done
  rm -f "$RAIZ/$CFG"
  if [ -f "$B/$CFG" ]; then cp "$B/$CFG" "$RAIZ/$CFG"; fi
  mv "$B" "$B-usado-$(date +%Y%m%d-%H%M%S)"
  if [ -f "$MENU" ] && grep -q "^$MARCA" "$MENU"; then rm -f "$MENU"; fi
  rm -f "$APP/abrir.sh" "$APP/arreglar-iconos.py"
  rmdir "$APP" 2>/dev/null || true
  echo "Restaurado: $PERFIL"
  exit 0
fi

# Respaldo de lo que hubiera, solo la primera vez
if [ ! -d "$B" ]; then
  mkdir -p "$B/chrome"
  for a in $ARCHIVOS; do
    if [ -f "$PERFIL/$a" ]; then cp "$PERFIL/$a" "$B/$a"; fi
  done
  if [ -f "$RAIZ/$CFG" ]; then cp "$RAIZ/$CFG" "$B/$CFG"; fi
fi

# Conservar el color elegido antes en este equipo
if [ -z "$COLOR" ] && [ -f "$PERFIL/chrome/acento.css" ]; then
  COLOR="$(sed -nE 's/^[[:space:]]*--acento:[[:space:]]*(#[0-9a-fA-F]{6});.*/\1/p' "$PERFIL/chrome/acento.css" | head -n 1)"
fi

mkdir -p "$PERFIL/chrome"
for a in $ARCHIVOS; do cp "$CONF/$a" "$PERFIL/$a"; done
cp "$CONF/$CFG" "$RAIZ/$CFG"
if [ -n "$COLOR" ]; then
  sed -E "s/^([[:space:]]*--acento:[[:space:]]*)#[0-9a-fA-F]{6};/\1$COLOR;/" \
    "$CONF/chrome/acento.css" > "$PERFIL/chrome/acento.css"
fi

if [ -f "$SISTEMA" ] && command -v python3 >/dev/null; then
  if [ -f "$MENU" ] && ! grep -q "^$MARCA" "$MENU"; then
    echo "Aviso: ya tienes un lanzador propio ($MENU); no lo cambio."
  else
    REAL="$(sed -nE 's/^Exec=([^ ]+).*/\1/p' "$SISTEMA" | head -n 1)"
    mkdir -p "$APP" "$(dirname "$MENU")"
    cp "$AQUI/arreglar-iconos.py" "$APP/"
    cat > "$APP/abrir.sh" <<FIN
#!/bin/sh
# Pone los iconos que falten en los accesos directos y abre LibreWolf.
timeout 5 python3 "$APP/arreglar-iconos.py" >/dev/null 2>&1
exec "$REAL" "\$@"
FIN
    chmod +x "$APP/abrir.sh"
    awk -v app="$APP/abrir.sh" -v marca="$MARCA" '
      /^Exec=/ { sub(/^Exec=[^ ]+/, ""); print "Exec=\"" app "\"" $0; next }
      { print } /^\[Desktop Entry\]/ { print marca }' "$SISTEMA" > "$MENU"
  fi
fi

echo "Instalado en: $PERFIL"
if [ -n "$COLOR" ]; then echo "Color de acento: $COLOR"; fi
if abierto; then echo "Cierra LibreWolf del todo y vuelve a abrirlo para aplicarlo."; fi
