# EBENEZER GANADERÍA V9.2
## Arquitectura y decisiones aprobadas

Este documento registra los requisitos acordados para la evolución multiplataforma. No representa todavía una implementación funcional de backend ni de sincronización.

### Plataformas objetivo
- Aplicación Android instalable (APK).
- Aplicación Windows instalable (EXE).
- Aplicación web publicada mediante HTTPS.

### Usuarios y permisos
- **Administrador:** acceso total; administra usuarios, roles, permisos y configuración. Puede generar, descargar y restaurar respaldos manuales.
- **Técnico:** consulta los registros compartidos y registra/edita clientes, animales, diagnósticos, tratamientos y evaluaciones según permisos definidos.

### Datos y sincronización
- Base de datos centralizada compartida por técnicos autorizados.
- Sincronización bidireccional entre Android, Windows y web cuando exista conectividad.
- Modo sin conexión para consultar datos sincronizados y crear/editar registros localmente.
- Cola local de operaciones pendiente de sincronización al recuperar Internet.
- Identificadores únicos y control de versiones para evitar duplicados.
- Los conflictos de edición deben detectarse, conservar trazabilidad y no sobrescribir cambios silenciosamente.

### Arquitectura técnica propuesta
- Backend central propuesto: Supabase Auth y PostgreSQL, con políticas de acceso en servidor.
- Android: empaquetado con Capacitor; almacenamiento local SQLite.
- Windows: empaquetado con Tauri; almacenamiento local SQLite.
- Web: PWA; almacenamiento local IndexedDB.
- El frontend puede alojarse en GitHub Pages, pero GitHub Pages no sustituye al backend ni a la base de datos central.

### Respaldos y restauración
- **Solo respaldos manuales. No se programarán respaldos automáticos.**
- El administrador tendrá las acciones para generar y descargar un respaldo y para restaurarlo.
- Antes de restaurar se validarán integridad, fecha e identificación del archivo y se solicitará confirmación.
- La restauración debe proteger los datos existentes ante archivos inválidos o incompletos.

### Migración y preservación de datos
El archivo HTML actual utiliza almacenamiento local del navegador/dispositivo. La migración deberá analizar los datos existentes y conservar clientes, animales y evaluaciones sin pérdida.

### Estado
Este archivo documenta decisiones y arquitectura objetivo. La autenticación compartida, la base de datos central, la sincronización offline, las aplicaciones APK/EXE y la publicación HTTPS aún deben implementarse y probarse.