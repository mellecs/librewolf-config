#!/usr/bin/env python3
"""Pone el icono a los accesos directos fijados que salen sin el.

LibreWolf guarda el icono en la direccion final de la web (www.ejemplo.com),
pero el acceso puede apuntar a otra (ejemplo.com). Este script asocia ese icono,
que ya esta guardado, a la direccion del acceso. No se conecta a internet y no
cambia los accesos.

El lanzador lo ejecuta solo al abrir LibreWolf. A mano, con LibreWolf cerrado:
  python3 arreglar-iconos.py [RUTA_DEL_PERFIL]
"""
import configparser, json, os, re, shutil, sqlite3, sys, tempfile, time
from pathlib import Path
from urllib.parse import urlsplit

HOME = Path.home()
RAICES = [
    Path(os.environ.get("XDG_CONFIG_HOME") or HOME / ".config") / "librewolf/librewolf",
    HOME / ".librewolf",
    HOME / ".var/app/io.gitlab.librewolf-community/config/librewolf/librewolf",
    HOME / ".var/app/io.gitlab.librewolf-community/.librewolf",
    HOME / "Library/Application Support/librewolf",
    Path(os.environ.get("APPDATA") or HOME) / "librewolf",
]
PREF = "browser.newtabpage.pinned"


def buscar_perfil():
    for raiz in RAICES:
        ini = raiz / "profiles.ini"
        if not ini.is_file():
            continue
        c = configparser.ConfigParser(interpolation=None)
        c.read(ini, encoding="utf-8")
        rutas = [c[s]["Default"] for s in c.sections() if s.startswith("Install") and "Default" in c[s]]
        perfiles = [s for s in c.sections() if s.startswith("Profile") and "Path" in c[s]]
        perfiles.sort(key=lambda s: c[s].get("Default") != "1")
        for r in rutas + [c[s]["Path"] for s in perfiles]:
            if (raiz / r).is_dir():
                return raiz / r
    sys.exit("No encuentro ningun perfil de LibreWolf.")


def sitio(url):
    host = (urlsplit(url).hostname or "").lower()
    return host[4:] if host.startswith("www.") else host


def normal(url):
    return url if urlsplit(url).path else url + "/"


def _hash32(texto):
    h = 0
    for b in texto.encode("utf-8")[:1500]:
        h = (0x9E3779B9 * ((((h << 5) | (h >> 27)) & 0xFFFFFFFF) ^ b)) & 0xFFFFFFFF
    return h


def hash_url(url):
    """La misma funcion hash() que usa Firefox en sus bases de datos."""
    return ((_hash32(url.split(":", 1)[0]) & 0xFFFF) << 32) + _hash32(url)


def destinos(perfil, url):
    """Direcciones a las que ha redirigido `url`, segun el historial."""
    with tempfile.TemporaryDirectory() as tmp:
        for f in perfil.glob("places.sqlite*"):
            shutil.copy(f, tmp)
        bd = sqlite3.connect(Path(tmp) / "places.sqlite")
        try:
            # visit_type 5 y 6: redireccion permanente y temporal
            return [u for (u,) in bd.execute(
                """WITH RECURSIVE camino(id) AS (
                     SELECT v.id FROM moz_historyvisits v
                       JOIN moz_places h ON h.id = v.place_id WHERE h.url = ?
                     UNION
                     SELECT v.id FROM moz_historyvisits v
                       JOIN camino c ON v.from_visit = c.id WHERE v.visit_type IN (5, 6))
                   SELECT h.url FROM moz_historyvisits v
                     JOIN moz_places h ON h.id = v.place_id
                    WHERE v.id IN camino AND h.url <> ? ORDER BY v.id DESC""",
                (url, url))]
        finally:
            bd.close()


def abierto(perfil):
    candado = perfil / "lock"
    if candado.is_symlink():
        pid = os.readlink(candado).rpartition("+")[2]
        try:
            os.kill(int(pid), 0)
            return True
        except (ValueError, ProcessLookupError):
            return False
        except PermissionError:
            return True
    return False


def main():
    perfil = Path(sys.argv[1]) if len(sys.argv) > 1 else buscar_perfil()
    if abierto(perfil):
        sys.exit("Cierra LibreWolf del todo y vuelve a ejecutarlo.")
    archivo = perfil / "favicons.sqlite"
    if not archivo.is_file() or not (perfil / "prefs.js").is_file():
        sys.exit("El perfil aun no tiene datos.")
    texto = (perfil / "prefs.js").read_text(encoding="utf-8")
    m = re.search(r'^user_pref\("%s", (".*")\);$' % re.escape(PREF), texto, re.M)
    if not m:
        sys.exit("No hay accesos directos fijados.")
    fijados = [a["url"] for a in json.loads(json.loads(m.group(1))) if a and a.get("url")]

    bd = sqlite3.connect(archivo, timeout=2)
    try:
        paginas = dict(bd.execute(
            "SELECT DISTINCT p.page_url, p.id FROM moz_pages_w_icons p "
            "JOIN moz_icons_to_pages r ON r.page_id = p.id"))
        # Si una version futura cambia el formato, no tocar nada.
        for url, h in bd.execute("SELECT page_url, page_url_hash FROM moz_pages_w_icons"):
            if hash_url(url) != h:
                sys.exit("Formato de la base de iconos desconocido: no se ha cambiado nada.")
        caduca = int((time.time() + 5 * 365 * 86400) * 1000)
        nuevos = 0
        with bd:
            for original in fijados:
                url = normal(original)
                if url in paginas:
                    print(f"  bien      {original}")
                    continue
                # 1) a donde redirige; 2) otra pagina de la misma web, la mas corta
                candidatas = [u for u in destinos(perfil, url) if u in paginas]
                candidatas += sorted((u for u in paginas if sitio(u) == sitio(url)), key=len)
                if not candidatas:
                    print(f"  sin icono {original} (visita la web una vez)")
                    continue
                fila = bd.execute("SELECT id FROM moz_pages_w_icons WHERE page_url = ?", (url,)).fetchone()
                pagina = fila[0] if fila else bd.execute(
                    "INSERT INTO moz_pages_w_icons (page_url, page_url_hash) VALUES (?, ?)",
                    (url, hash_url(url))).lastrowid
                bd.execute(
                    "INSERT OR IGNORE INTO moz_icons_to_pages (page_id, icon_id, expire_ms) "
                    "SELECT ?, icon_id, ? FROM moz_icons_to_pages WHERE page_id = ?",
                    (pagina, caduca, paginas[candidatas[0]]))
                print(f"  arreglado {original} (icono de {candidatas[0]})")
                nuevos += 1
    finally:
        bd.close()
    print(f"{nuevos} acceso(s) arreglado(s).")


if __name__ == "__main__":
    main()
