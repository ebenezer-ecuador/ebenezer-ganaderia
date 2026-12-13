# Mapeo de datos V9.2 hacia la base central

## Fuente revisada
Archivo: `EBENEZER_Ganaderia_Calculadora_Nutricional_V9_2.html`.

La versión actual conserva una colección local de snapshots. El formulario reúne datos del cliente, finca, animal, condiciones de manejo, mediciones y seguimiento en un mismo objeto. El esquema nuevo separa las entidades, pero mantiene `legacy_payload` para preservar el snapshot completo durante la migración.

## Correspondencia de campos

| Campos de la fuente V9.2 | Destino central |
|---|---|
| `client`, `cedula`, `phone`, `community` | `clients` |
| `farm` | `farms.name` |
| `tag`, `animal`, `breed`, `parity`, `stage`, `weight` | `animals` |
| `date`, `waterAccess`, `forage`, `quality`, `minAccess` | `nutritional_evaluations` |
| `measWater`, `offered`, `refused`, `dm`, `measMin`, `otherMS` | `nutritional_evaluations` |
| `evalInterval`, `weighInterval`, `visitIntervalInput`, `followup` | `nutritional_evaluations` |
| Valores calculados de consumo, producción y cobertura | columnas numéricas y `estimated_coverage`, cuando estén presentes en el snapshot |
| Snapshot original completo | `nutritional_evaluations.legacy_payload` |

## Categorías y valores existentes
- Categoría: `milk`, `dry`, `heifer`, `steer`, `bull`.
- Raza/cruce: `mixed`, `holstein`, `jersey`, `brown`, `cross`.
- Paridad: `first`, `multi`, `unknown`.
- Etapa: `early`, `mid`, `late`, `dry`, `growth`.

## Reglas obligatorias antes de migrar
1. No borrar ni sobrescribir el almacenamiento local original.
2. Exportar y conservar una copia íntegra de los registros del dispositivo antes de cualquier migración.
3. Identificar duplicados con una clave de conciliación; no usar solo el nombre del cliente.
4. No asumir que una persona equivale a un solo animal ni que un animal tiene una sola evaluación.
5. No migrar contraseñas ni hashes del sistema local V9.2. Crear las cuentas en Supabase Auth y asignar los perfiles mediante un proceso administrativo seguro.
6. Conservar el snapshot íntegro en `legacy_payload` hasta validar la correspondencia de cada campo.
7. Registrar el origen del dispositivo y el resultado de cada lote de importación.

## Pendiente
Este documento define el mapeo, no ejecuta una migración. La importación real requiere exportar los datos desde cada navegador/dispositivo que tenga registros, validar el archivo exportado y ejecutar un importador con reporte de filas aceptadas, duplicadas y rechazadas.
