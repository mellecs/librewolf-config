# Mi configuración de LibreWolf

Configuración completa de LibreWolf, con instalador: pestañas verticales, tema oscuro sin renunciar a la protección contra fingerprinting, nueva pestaña solo con accesos directos y una interfaz sin lo que no uso.

Hecha y probada con **LibreWolf 162** en Debian 13. Los cambios visuales dependen de la estructura interna del navegador, así que en otra versión alguno puede dejar de funcionar.

- [Instalación](#instalación)
- [Opciones del instalador](#opciones-del-instalador)
- [Cómo cambiar una opción](#cómo-cambiar-una-opción)
- [Opciones de aspecto](#opciones-de-aspecto)
- [Atajos de teclado](#atajos-de-teclado)
- [Todas las opciones de `user.js`](#todas-las-opciones-de-userjs)
- [Iconos de los accesos directos](#iconos-de-los-accesos-directos)
- [Problemas frecuentes](#problemas-frecuentes)
- [Archivos](#archivos)
- [Privacidad del repositorio](#privacidad-del-repositorio)

## Instalación

### Linux y macOS

1. Abre LibreWolf una vez y ciérralo, para que cree su perfil.
2. Descarga el repositorio y entra en su carpeta.
3. Ejecuta el instalador:

   ```bash
   ./instalar.sh
   ```

4. Abre LibreWolf. En Linux, hazlo desde el menú de aplicaciones.

| Sistema | Estado |
|---|---|
| Linux, paquete del sistema (`.deb`) | Probado |
| Linux, Flatpak | Contemplado, sin probar. Sin arreglo automático de iconos |
| macOS | Contemplado, sin probar. Sin arreglo automático de iconos |
| Windows | Manual, sin probar |

### Windows

1. En `about:support`, abre la carpeta del perfil.
2. Cierra LibreWolf.
3. Copia en esa carpeta `user.js`, `customKeys.json` y la carpeta `chrome`, que están en `config`.
4. Copia `config/librewolf.overrides.cfg` en la ubicación que indica la [documentación de LibreWolf](https://librewolf.net/docs/settings/#where-do-i-find-my-librewolfoverridescfg).

### Actualizar

Descarga los cambios y ejecuta otra vez `./instalar.sh`. Sustituye los archivos instalados, pero conserva tu color de acento.

## Opciones del instalador

| Orden | Qué hace |
|---|---|
| `./instalar.sh` | Instala o actualiza la configuración |
| `./instalar.sh --color '#00acff'` | Instala y cambia el color de acento. Formato `#rrggbb`, entre comillas |
| `./instalar.sh --perfil RUTA` | Usa ese perfil en lugar de detectar el predeterminado |
| `./instalar.sh --deshacer` | Restaura lo que había antes. LibreWolf debe estar cerrado |
| `./instalar.sh --help` | Muestra la ayuda |

La primera instalación guarda los archivos que hubiera en `respaldo-librewolf-config`, dentro del perfil. `--deshacer` los recupera, elimina el lanzador y devuelve a sus valores de fábrica las opciones de `user.js`.

## Cómo cambiar una opción

Hay tres sitios, según la opción:

| Dónde | Para qué | Cuándo se aplica |
|---|---|---|
| `config/user.js` | Comportamiento, privacidad y rendimiento | Al reinstalar y reiniciar LibreWolf |
| `config/chrome/*.css` | Aspecto | Al reinstalar y reiniciar LibreWolf |
| `about:config` | Solo `config.contenido.redondeado` y lo que no esté en `user.js` | Normalmente, al momento |

`user.js` se vuelve a aplicar en cada arranque. Si cambias una de sus opciones en los ajustes o en `about:config`, volverá a su valor al reiniciar.

Para cambiarla de verdad:

1. Edita `config/user.js` en este repositorio.
2. Ejecuta `./instalar.sh`.
3. Reinicia LibreWolf.

Borrar una línea de `user.js` no devuelve la opción a su valor de fábrica. Después hay que restablecerla en `about:config`.

## Opciones de aspecto

### Color de acento

```bash
./instalar.sh --color '#00acff'
```

Cambia los botones principales, los enlaces de las páginas internas y los bordes de selección. El icono de encima se vuelve blanco o negro, según cuál se lea mejor.

| Color | Valor |
|---|---|
| Lila (predeterminado) | `#b89cff` |
| Azul LibreWolf | `#00acff` |
| Verde | `#3ddc84` |
| Naranja | `#ff8a3d` |
| Rosa | `#ff5c8a` |

En la nueva pestaña solo se usa si el tema no define sus propios colores (ver abajo). Las webs no pueden ver el color elegido.

### Nueva pestaña con los colores del tema

Con un tema instalado, la nueva pestaña se adapta a él y cambia al cambiar de tema:

| Elemento | Color |
|---|---|
| Fondo de los accesos directos | El de las tarjetas del tema. Si no lo define, su fondo un poco más claro o más oscuro |
| Lápiz y botón **+** | El de resaltado del tema. Si no lo define, un tono más vivo de su fondo |

Si el tema no da colores para esta página, como el predeterminado, se usa el color de acento. Para usar siempre el acento, borra el bloque «Nueva pestana con los colores del tema» de `userContent.css`.

### Bordes redondeados del contenido

Las cuatro esquinas de la página van redondeadas, con un margen de 8 px. A pantalla completa se quitan.

- **Activar o desactivar:** `config.contenido.redondeado` en `about:config`. Se aplica al momento.
- **Curvatura y margen:** `border-radius: 12px` y `padding: 0 8px 8px`, en el último bloque de `userChrome.css`.

### Diseño Nova o clásico

`browser.nova.enabled` en `about:config`: `true` usa el diseño Nova y `false` el anterior. No está en `user.js`, así que se conserva lo que elijas.

Con Nova, las pestañas, los botones y la barra de direcciones usan las esquinas de 8 px del diseño anterior, en vez de 24 px. Se cambia en el bloque «Modo Nova» de `userChrome.css`.

### Cambios en la interfaz

Para quitar cualquiera de estos cambios, borra su bloque. Cada uno lleva un comentario que lo identifica.

| Archivo | Cambio |
|---|---|
| `userChrome.css` | Texto centrado en la barra de direcciones |
| `userChrome.css` | Marcadores ocultos. No se borra ninguno |
| `userChrome.css` | Descargas y uBlock Origin abajo en la barra lateral. Se ocultan con ella |
| `userChrome.css` | Sin botón de ajustes en la barra lateral |
| `userChrome.css` | Sin contraseñas ni cuenta en el menú principal |
| `userChrome.css` | Sin corrector ortográfico en el menú contextual |
| `userContent.css` | Accesos directos sin nombre, centrados en vertical y sin efecto al pasar el ratón |
| `userContent.css` | Solo se ven los accesos fijados, no los sugeridos por el historial |
| `userContent.css` | Ajustes sin las secciones de cuenta, contraseñas y corrector |

LibreWolf abre siempre los ajustes en la página de la cuenta. Como está oculta, en su lugar aparece «Elige una sección en el menú de la izquierda».

## Atajos de teclado

| Atajo | Acción |
|---|---|
| `Ctrl+S` | Oculta o muestra la barra lateral. En macOS, `Cmd+S` |

`Ctrl+S` ya no guarda la página. Para guardarla, usa clic derecho → **Guardar como…**. Las webs que usan ese atajo, como algunos editores, pueden quedárselo.

Los atajos se pueden cambiar en `about:keyboard`, aunque al reinstalar vuelven a los de `config/customKeys.json`. Para recuperar los de fábrica, borra `customKeys.json` del perfil con LibreWolf cerrado.

## Todas las opciones de `user.js`

### Aspecto y arranque

| Opción | Valor | Qué hace |
|---|---|---|
| `toolkit.legacyUserProfileCustomizations.stylesheets` | `true` | Carga los archivos CSS. Sin ella no hay cambios visuales |
| `layout.css.prefers-color-scheme.content-override` | `0` | Tema de las webs: `0` oscuro, `1` claro, `2` el del sistema |
| `browser.startup.page` | `3` | Al abrir: `3` recupera las pestañas, `1` página de inicio, `0` en blanco |
| `layout.spellcheckDefault` | `0` | Corrector: `0` no, `1` en textos largos, `2` en todos los campos |
| `browser.download.autohideButton` | `false` | El icono de descargas se ve aunque no haya ninguna |

### Barra lateral y nueva pestaña

| Opción | Valor | Qué hace |
|---|---|---|
| `sidebar.verticalTabs` | `true` | Pestañas verticales. Con `false`, horizontales |
| `sidebar.visibility` | `hide-sidebar` | `Ctrl+S` la oculta entera. Con `always-show` solo se contrae, y con `expand-on-hover` se expande al pasar el ratón |
| `sidebar.main.tools` | vacío | Herramientas de la barra, por ejemplo `history` |
| `browser.newtabpage.activity-stream.feeds.topsites` | `true` | Muestra los accesos directos |
| `browser.newtabpage.activity-stream.topSitesRows` | `3` | Filas de accesos, hasta 24. Con `4`, el botón **+** puede desaparecer cuando el historial las llena |
| `browser.newtabpage.activity-stream.showSearch` | `false` | Buscador en la nueva pestaña. Si se activa, los accesos dejan de centrarse |
| `browser.newtabpage.activity-stream.hideLogo` | `true` | Oculta el logo |

### Protección contra fingerprinting

El modo completo de LibreWolf (`privacy.resistFingerprinting`) obliga a ver las webs en claro. Aquí se usa su versión configurable, con todas las protecciones menos dos.

| Opción | Valor | Qué hace |
|---|---|---|
| `privacy.resistFingerprinting` | `false` | Modo completo. Con `true` hay más protección, pero las webs vuelven al tema claro |
| `privacy.fingerprintingProtection` | `true` | Modo configurable |
| `privacy.fingerprintingProtection.overrides` | `+AllTargets,`<br>`-CSSPrefersColorScheme,`<br>`-FrameRate` | Todo protegido, salvo el tema oscuro y el límite de 60 fps |

A cambio, el navegador es algo más identificable que con el modo completo.

### DNS cifrado

El operador deja de ver las consultas DNS, aunque sigue viendo a qué servidores te conectas.

| Opción | Valor | Qué hace |
|---|---|---|
| `network.trr.mode` | `2` | `2` cifrado, con el DNS normal como reserva; `3` solo cifrado; `5` desactivado |
| `network.trr.uri` | `https://dns.quad9.net/dns-query` | Servidor. El de Quad9 bloquea dominios maliciosos |
| `network.trr.custom_uri` | `https://dns.quad9.net/dns-query` | El mismo servidor, para la página de ajustes |

Para usar Quad9 sin bloqueo, cambia las dos direcciones por `https://dns10.quad9.net/dns-query`.

### Sesiones y datos al cerrar

LibreWolf borra las cookies y la caché al cerrar. Aquí se conservan, para no tener que iniciar sesión cada vez.

| Opción | Valor | Qué hace |
|---|---|---|
| `privacy.clearOnShutdown_v2.cookiesAndStorage` | `false` | Conserva cookies y datos de las webs |
| `privacy.clearOnShutdown.cookies` | `false` | Lo mismo, con el nombre antiguo |
| `privacy.clearOnShutdown.sessions` | `false` | Conserva las sesiones iniciadas (nombre antiguo) |
| `privacy.clearOnShutdown.offlineApps` | `false` | Conserva los datos sin conexión (nombre antiguo) |
| `browser.sessionstore.privacy_level` | `0` | Al recuperar pestañas, incluye las cookies de sesión. `2` no guarda ninguna |
| `privacy.clearOnShutdown_v2.cache` | `false` | Conserva la caché |
| `privacy.clearOnShutdown.cache` | `false` | Lo mismo, con el nombre antiguo |

Quien use tu sesión del ordenador podrá entrar en tus cuentas, y las webs podrán reconocerte entre visitas. Para volver a borrar todo al cerrar, pon en `true` las opciones `cookiesAndStorage` y `cache`.

### Rendimiento

No se ha medido la mejora. Lo que más se debería notar es la caché en disco, al volver a visitar páginas.

| Opción | Valor | Qué hace |
|---|---|---|
| `browser.cache.disk.enable` | `true` | Caché en disco. LibreWolf la trae desactivada |
| `browser.cache.disk.smart_size.enabled` | `false` | Usa el tamaño indicado abajo, no uno automático |
| `browser.cache.disk.capacity` | `1048576` | Tamaño máximo en disco, en KB (1 GB) |
| `browser.cache.memory.capacity` | `262144` | Caché en memoria, en KB (256 MB). `-1` es automático, mejor con poca RAM |
| `gfx.canvas.accelerated.cache-size` | `512` | Caché para gráficos 2D, en MB |
| `image.mem.decode_bytes_at_a_time` | `32768` | Decodifica las imágenes en bloques más grandes |
| `network.http.max-persistent-connections-per-server` | `10` | Conexiones simultáneas por servidor. De fábrica, 6 |

### Funciones desactivadas

| Opción | Valor | Qué desactiva |
|---|---|---|
| `privacy.userContext.enabled` | `false` | Contenedores |
| `privacy.userContext.ui.enabled` | `false` | Los contenedores en la interfaz |
| `browser.toolbars.bookmarks.visibility` | `never` | Barra de marcadores. También admite `always` y `newtab` |
| `identity.fxaccounts.enabled` | `false` | Cuenta y sincronización |
| `signon.rememberSignons` | `false` | Guardar contraseñas |
| `signon.autofillForms` | `false` | Rellenar contraseñas |
| `browser.contextual-password-manager.enabled` | `false` | Contraseñas en la barra lateral |
| `extensions.formautofill.addresses.enabled` | `false` | Autocompletar direcciones |
| `extensions.formautofill.creditCards.enabled` | `false` | Autocompletar tarjetas |
| `browser.formfill.enable` | `false` | Recordar lo escrito en formularios |

Para recuperar la cuenta o las contraseñas hay que cambiar estas opciones a `true` y borrar también los bloques que las ocultan en `userChrome.css` y `userContent.css`.

### Opcional, desactivada

| Opción | Cuándo activarla |
|---|---|
| `media.peerconnection.ice.default_address_only` | Si usas VPN. Evita que las videollamadas (WebRTC) revelen otra IP |

Para activarla, quita las `//` del principio de su línea, al final de `user.js`.

## Iconos de los accesos directos

LibreWolf guarda el icono en la dirección final de cada web (`www.ejemplo.com`), pero el acceso puede apuntar a otra (`ejemplo.com`) y salir solo con una letra. Aquí se corrige de dos formas:

- **Catálogo de Mozilla:** `librewolf.overrides.cfg` permite descargar `tippytop`, una lista de iconos de webs conocidas. Los demás bloqueos de LibreWolf no cambian.
- **`arreglar-iconos.py`:** asocia al acceso el icono que ya está guardado. No se conecta a internet ni cambia los accesos.

En Linux con el paquete del sistema, el instalador crea un lanzador que ejecuta el script cada vez que abres LibreWolf desde el menú. En los demás casos, con LibreWolf cerrado:

```bash
python3 arreglar-iconos.py
```

Si un acceso nuevo sale sin icono, visita la web una vez y reinicia LibreWolf.

## Problemas frecuentes

**No se aplica ningún cambio.** Cierra todas las ventanas de LibreWolf y vuelve a abrirlo. Si sigue igual, comprueba en `about:support` que el perfil es el que indicó el instalador; si no lo es, usa `--perfil`.

**Una opción vuelve a su valor al reiniciar.** Está en `user.js`. Mira [Cómo cambiar una opción](#cómo-cambiar-una-opción).

**Una web sigue en blanco.** No tiene tema oscuro propio. Hace falta una extensión como Dark Reader.

**Una web me pide iniciar sesión cada vez.** Marca «Recordarme» al entrar. Algunas, como los bancos, cierran la sesión por su cuenta.

**El panel de descargas no se abre.** Depende de su icono, que se oculta con la barra lateral. Pulsa `Ctrl+S` para mostrarla.

**Una web no carga y sospecho del DNS.** Pon `network.trr.mode` en `5` en `about:config` y prueba otra vez.

**Los vídeos con DRM no funcionan.** LibreWolf trae el DRM desactivado y esta configuración no lo cambia. Se activa en los ajustes.

**Algo se ve mal tras actualizar LibreWolf.** Cambia `toolkit.legacyUserProfileCustomizations.stylesheets` a `false` en `user.js` para quitar todo el CSS y comprobar si viene de ahí.

## Archivos

| Archivo | Contenido |
|---|---|
| `instalar.sh` | Instala, actualiza, cambia el color y deshace |
| `arreglar-iconos.py` | Pone los iconos que faltan en los accesos directos |
| `config/user.js` | Opciones del navegador |
| `config/customKeys.json` | Atajos de teclado |
| `config/librewolf.overrides.cfg` | Catálogo de iconos y valor inicial de los bordes redondeados |
| `config/chrome/acento.css` | Color de acento |
| `config/chrome/userChrome.css` | Aspecto de la ventana |
| `config/chrome/userContent.css` | Aspecto de la nueva pestaña y los ajustes |

El instalador crea además, en Linux, `~/.local/share/librewolf-config/` y `~/.local/share/applications/librewolf.desktop`.

## Privacidad del repositorio

No contiene historial, cookies, contraseñas ni accesos directos. No subas nunca la carpeta de tu perfil: ahí sí están.
