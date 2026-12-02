# Modelo de seguridad

Se modelan 4 roles de negocio reales, cada uno con visibilidad distinta:

| Rol | Ve | No ve |
|---|---|---|
| Vendedor | Sus propias Opportunities y Accounts asignadas | Contratos/equipos de otros vendedores |
| Técnico de mantenimiento | `Equipment__c` e `Inspection__c` de su zona/queue | Datos comerciales (Opportunities, montos) |
| Supervisor | Todo lo de su equipo, vía jerarquía | Datos de otras regiones |
| Cliente externo (Experience Cloud) | Solo sus propios equipos y contratos | Datos de otras empresas mineras |

## Capas usadas para lograrlo

- **Nivel objeto/campo:** Profiles, Permission Sets y Permission Set Groups; Field-Level Security (ej. el Técnico no ve el monto del contrato).
- **Nivel registro:** Organization-Wide Defaults en Private para `Equipment__c` y `Rental_Contract__c`; Role Hierarchy (Supervisor ve lo de su Técnico); Sharing Rules por dueño y por criterio (ej. compartir por zona); Manual Sharing puntual.
- **Nivel externo (Experience Cloud):** Sharing Sets y Share Groups para que cada empresa minera vea solo lo suyo; distinción entre licencia Customer Community y Customer Community Plus; acceso de Guest User vs usuario autenticado.

## Apex y modo de ejecución

- Todo el Apex corre en **modo usuario** (`WITH USER_MODE`, `insert as user`): respeta CRUD, FLS y sharing del usuario que ejecuta. No se usan supresiones `NOPMD` para evadir el gate de Code Analyzer.
- **Consecuencia para los roles:** el trigger de `Equipment__c` crea una `Inspection__c` cuando el estado pasa a "En Alquiler". Todo rol que pueda hacer ese cambio (probablemente Vendedor) necesita `create` sobre `Inspection__c` en su permission set. Si no lo tiene, el cambio de estado se bloquea (test `blocksStatusChangeWhenUserCannotCreateInspections`).
- **Apex REST:** `EquipmentRestResource` lee en `USER_MODE`; el usuario de integración debe tener un permission set con lectura de `Equipment__c`.
- **Certificados (Azure Blob):** antes de firmar cualquier SAS, Apex comprueba acceso del usuario a la `Inspection__c`. El contenedor es privado y los SAS son de corta duración.

## Estado de implementación

Hoy existen solo `MineOps_Internal_User` y `MineOps_Portal_Customer`. Los perfiles/roles Vendedor, Técnico y Supervisor, la Role Hierarchy, las Sharing Rules y el FLS por rol **no están construidos** (ver `ROADMAP.md`, semana 19).
