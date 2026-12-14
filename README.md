# EBENEZER GANADERÍA V9.2

Aplicación de gestión ganadera y evaluación nutricional bovina. El proyecto conserva el HTML maestro V9.2 y prepara empaquetados para web, Android y Windows.

## Plataformas en preparación
- **Web HTTPS / PWA:** despliegue mediante GitHub Pages.
- **Android:** APK de depuración generado por GitHub Actions.
- **Windows:** instaladores NSIS (.exe) y MSI mediante Tauri 2.

## Decisiones funcionales aprobadas
- Usuarios con perfiles Administrador y Técnico.
- Datos compartidos mediante Supabase.
- Registros locales y sincronización cuando vuelve Internet.
- Respaldos y restauración exclusivamente manuales, solo para Administrador.
- No se programan respaldos automáticos.

## Fuente y configuración
- HTML maestro: [app/EBENEZER_GANADERIA_V9_2_SYNC.html](app/EBENEZER_GANADERIA_V9_2_SYNC.html)
- Construcción web/PWA: `npm run build:web`
- Capacitor Android: `capacitor.config.json`
- Tauri Windows: `src-tauri/`
- Migraciones Supabase: `supabase/migrations/`
- Mapeo de datos: [docs/MAPEO_MIGRACION_V9_2.md](docs/MAPEO_MIGRACION_V9_2.md)

## Construcción automatizada
GitHub Actions contiene flujos para:
1. Publicar `www/` en GitHub Pages (requiere habilitar Pages con origen **GitHub Actions** en Settings > Pages).
2. Generar un APK Android de depuración como artefacto descargable.
3. Generar instaladores Windows (.exe NSIS y .msi) como artefactos descargables.

Los artefactos aparecen en la pestaña **Actions**, dentro de cada ejecución completada. El APK de depuración no es un APK firmado para distribución pública. Para distribución de producción se debe configurar una firma Android privada y protegerla como secreto del repositorio. No subir keystores ni contraseñas al repositorio.

## Estado y limitaciones conocidas
- El HTML maestro de prueba usa Supabase Auth y la tabla `livestock_records`.
- La sincronización debe probarse con dos dispositivos y cambios concurrentes antes de cargar datos productivos.
- El código actual oculta la administración de usuarios; el alta segura de usuarios requiere una función de servidor (Edge Function) y todavía no está habilitada.
- La restauración manual combina registros, no reemplaza la base completa.
- El borrado definitivo debe permanecer reservado al Administrador. La migración 003 restringe el borrado en la base de datos.
- La PWA puede conservar la interfaz para abrirla con conectividad limitada; el inicio de sesión y la sincronización con Supabase requieren Internet. No se debe considerar aún una aplicación completamente offline.
- El proyecto no se declara listo para producción hasta completar pruebas de permisos, edición, eliminación, respaldo/restauración y builds instalables.

## Seguridad
En cliente solo debe usarse Project URL y publishable/anon key. Nunca incluir claves `service_role`, contraseñas, datos reales de clientes ni cédulas en el repositorio.
