# EBENEZER GANADERÍA V9.2

Sistema de gestión ganadera con evolución multiplataforma.

## Plataformas objetivo
- Android instalable (APK).
- Windows instalable (EXE).
- Aplicación web mediante HTTPS.

## Decisiones aprobadas
- Datos compartidos entre Administrador y Técnicos activos.
- Sincronización con Supabase cuando exista Internet.
- Conservación local de registros para continuidad temporal sin conexión.
- Respaldo y restauración exclusivamente manual, bajo control del Administrador.
- No se programarán respaldos automáticos.

## Migraciones Supabase
1. `supabase/migrations/001_initial_schema.sql`: perfiles, clientes, fincas, animales, evaluaciones y auditoría.
2. `supabase/migrations/002_shared_records.sql`: tabla de snapshots completos compartidos `livestock_records`, políticas RLS y auditoría.

Ejecutar las migraciones en orden desde Supabase SQL Editor. La segunda migración requiere que la primera ya haya creado `profiles`, `write_audit_log()` y `set_updated_at()`.

## Documentación
- [Mapeo y preservación de datos V9.2](docs/MAPEO_MIGRACION_V9_2.md)
- [Esquema inicial](supabase/migrations/001_initial_schema.sql)
- [Sincronización compartida](supabase/migrations/002_shared_records.sql)

## Estado de implementación
- Inicio de sesión Supabase: configurado y probado por el propietario.
- Perfil de administrador: creado y reconocido.
- Sincronización de registros: cliente HTML de integración preparado; requiere aplicar la migración 002 y probar con registros de prueba.
- Gestión de altas de usuarios Auth: pendiente de función segura de servidor; no crear usuarios desde el navegador con privilegios administrativos.
- Cola offline con resolución de conflictos: pendiente de endurecimiento y pruebas.
- APK, EXE y publicación HTTPS: pendientes.

## Seguridad
Usar únicamente Project URL y publishable/anon key en el cliente. Nunca incluir `service_role`, contraseñas ni datos reales de clientes/animales en HTML distribuido o repositorios públicos.
