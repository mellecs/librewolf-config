// user.js - se aplica en cada arranque de LibreWolf (manda sobre about:config)

// --- CSS personalizado (carpeta chrome/) ---
user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true);

// --- Anti-fingerprinting sin forzar paginas en blanco ---
// RFP siempre impone el tema claro. FPP con todas las protecciones salvo:
//   CSSPrefersColorScheme -> permite tema oscuro
//   FrameRate             -> no limita la web a 60 fps
user_pref("privacy.resistFingerprinting", false);
user_pref("privacy.fingerprintingProtection", true);
user_pref("privacy.fingerprintingProtection.overrides", "+AllTargets,-CSSPrefersColorScheme,-FrameRate");
user_pref("layout.css.prefers-color-scheme.content-override", 0); // 0 = oscuro

// --- Mantener las sesiones iniciadas al cerrar ---
user_pref("privacy.clearOnShutdown_v2.cookiesAndStorage", false);
user_pref("privacy.clearOnShutdown.cookies", false);
user_pref("privacy.clearOnShutdown.sessions", false);
user_pref("privacy.clearOnShutdown.offlineApps", false);
user_pref("browser.sessionstore.privacy_level", 0); // restaura tambien cookies de sesion

// --- Conservar la cache al cerrar ---
user_pref("browser.cache.disk.enable", true);
user_pref("privacy.clearOnShutdown_v2.cache", false);
user_pref("privacy.clearOnShutdown.cache", false);

// --- Continuar donde lo dejaste ---
user_pref("browser.startup.page", 3);

// --- Rendimiento ---
user_pref("gfx.canvas.accelerated.cache-size", 512);
user_pref("browser.cache.disk.smart_size.enabled", false);
user_pref("browser.cache.disk.capacity", 1048576);   // 1 GB
user_pref("browser.cache.memory.capacity", 262144);  // 256 MB
user_pref("image.mem.decode_bytes_at_a_time", 32768);
user_pref("network.http.max-persistent-connections-per-server", 10);

// --- Sin contenedores ni barra de marcadores ---
user_pref("privacy.userContext.enabled", false);
user_pref("privacy.userContext.ui.enabled", false);
user_pref("browser.toolbars.bookmarks.visibility", "never");

// --- Icono de descargas siempre visible ---
user_pref("browser.download.autohideButton", false);

// --- Ctrl+S oculta/muestra la barra lateral entera (atajo en customKeys.json) ---
user_pref("sidebar.visibility", "hide-sidebar");

// --- Sin cuenta/sincronizacion, contrasenas ni autocompletado ---
user_pref("identity.fxaccounts.enabled", false);
user_pref("signon.rememberSignons", false);
user_pref("signon.autofillForms", false);
user_pref("browser.contextual-password-manager.enabled", false);
user_pref("extensions.formautofill.addresses.enabled", false);
user_pref("extensions.formautofill.creditCards.enabled", false);
user_pref("browser.formfill.enable", false);

// --- Sin corrector ortografico ---
user_pref("layout.spellcheckDefault", 0);

// --- Pestanas verticales y nueva pestana solo con accesos directos ---
user_pref("sidebar.verticalTabs", true);
user_pref("sidebar.main.tools", "");
user_pref("browser.newtabpage.activity-stream.feeds.topsites", true);
// 3 filas: con 4 (el maximo), LibreWolf quita el boton + si el historial las llena
user_pref("browser.newtabpage.activity-stream.topSitesRows", 3);
user_pref("browser.newtabpage.activity-stream.showSearch", false);
user_pref("browser.newtabpage.activity-stream.hideLogo", true);

// --- DNS cifrado con Quad9 (bloquea dominios maliciosos) ---
// 2 = si falla, usa el DNS normal · 3 = solo cifrado · 5 = desactivado
user_pref("network.trr.mode", 2);
user_pref("network.trr.uri", "https://dns.quad9.net/dns-query");
user_pref("network.trr.custom_uri", "https://dns.quad9.net/dns-query");

// --- OPCIONAL (quita las // del principio para activarlo) ---
// Si usas VPN: evita que las videollamadas (WebRTC) revelen otra IP.
// user_pref("media.peerconnection.ice.default_address_only", true);
