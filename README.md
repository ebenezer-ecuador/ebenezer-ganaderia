# EBENEZER GANADERÍA V9.2

Sistema profesional de gestión ganadera. Este repositorio contiene la documentación técnica y la base inicial para la evolución multiplataforma.

## Plataformas objetivo
- Android instalable (APK).
- Windows instalable (EXE).
- Aplicación web mediante HTTPS.

## Decisiones aprobadas
- Base de datos centralizada compartida entre técnicos autorizados.
- Sincronización bidireccional cuando exista Internet.
- Modo de trabajo sin conexión con sincronización posterior.
- Perfiles de Administrador y Técnico.
- Respaldo y restauración exclusivamente manual, bajo control del Administrador. No se programarán respaldos automáticos.

## Documentación
- [Arquitectura aprobada](docs/ARQUITECTURA_V9_2.md)
- [Mapeo y preservación de datos V9.2](docs/MAPEO_MIGRACION_V9_2.md)
- [Esquema inicial de base de datos Supabase](supabase/migrations/001_initial_schema.sql)

## Estado actual
Se ha documentado la arquitectura, creado el esquema SQL inicial y definido el mapeo de los campos del formulario local V9.2. Todavía no están configurados el proyecto Supabase, la autenticación central, el cliente de sincronización offline ni los paquetes APK/EXE.

## Seguridad
No subir contraseñas, datos reales de clientes o animales, claves privadas ni la clave `service_role` de Supabase a este repositorio público.
