# Mapa de código: Apex y LWC

Estado al 2 dic 2026 (release `v0.2.0`). Cada fila indica qué hace la pieza y cómo se prueba.

## Apex

| Clase / trigger | Tipo | Qué hace | Modo de ejecución | Test |
| --- | --- | --- | --- | --- |
| `EquipmentController` | Controller `@AuraEnabled` | `getEquipment(status)`: devuelve hasta 200 equipos visibles, con filtro por estado. Lo usa el LWC `equipmentList` | `with sharing` + `WITH USER_MODE` | `EquipmentControllerTest` |
| `EquipmentTrigger` | Trigger `after update` en `Equipment__c` | Sin lógica: delega en el handler | n/a | vía handler |
| `EquipmentTriggerHandler` | Handler | Si `Status__c` pasa a "En Alquiler", crea una `Inspection__c` (fecha de hoy). Bulkificado, una sola DML, no duplica | `with sharing`, `insert as user` | `EquipmentTriggerHandlerTest` |
| `EquipmentRestResource` | Apex REST | `GET /services/apexrest/mineops/v1/equipment[/{id}]`, filtro `?status=`. Responde JSON (`EquipmentDto`), 400 si el Id es inválido, 404 si no existe, 403 si no hay acceso | `with sharing` + `WITH USER_MODE` | `EquipmentRestResourceTest` |
| `MineOpsTestUtils` | Utilidad de tests | Crea usuarios de prueba, con o sin `MineOps_Internal_User` | `@IsTest` | n/a |

### Relación entre trigger y REST
No se llaman entre sí. Solo comparten el objeto `Equipment__c`:

```
Sistema externo ──GET──► EquipmentRestResource ──lee──► Equipment__c
                                                            ▲
Usuario cambia Status__c ──► EquipmentTrigger ──► Handler ──┘ (crea Inspection__c)
```

El REST es de solo lectura, así que nunca dispara el trigger.

### Reglas del proyecto para Apex
- Toda DML y SOQL va en **modo usuario** (`WITH USER_MODE`, `insert as user`). No se usan supresiones `NOPMD` para saltarse el gate de Code Analyzer.
- Consecuencia: todo rol que pueda poner un equipo "En Alquiler" necesita `create` sobre `Inspection__c` en su permission set. Sin eso el cambio de estado falla (hay un test que lo documenta).
- Los tests de datos custom corren con `System.runAs(MineOpsTestUtils.createInternalUser(...))`, porque el admin no tiene FLS sobre los campos custom. Los campos obligatorios (ej. `Category__c`) no admiten FLS.
- Un trigger por objeto, sin lógica dentro: la lógica vive en el handler.

## LWC

| Componente | Dónde se expone | Datos | Qué hace |
| --- | --- | --- | --- |
| `equipmentList` | App Page, Home Page, Experience Cloud | Apex `EquipmentController.getEquipment` + `uiObjectInfoApi` para el picklist de estado | Lista de equipos con filtro por estado y navegación al registro |
| `equipmentInspections` | Record Page de equipo, Experience Cloud | UI API (`getRelatedListRecords`), sin Apex | Inspecciones de un equipo, con resultado y enlace al certificado |
| `reportEquipmentIssue` | Record Page, App Page, Experience Cloud | `lightning-record-edit-form` sobre `Case` | Formulario para reportar una falla; crea un Case con el equipo precargado desde `recordId` |

Tests Jest: `equipmentList` y `equipmentInspections` tienen `__tests__`. `reportEquipmentIssue` aún no tiene tests (pendiente).

## Pendiente de construir
- `BlobSasService`, `InspectionDocumentController` y el LWC `inspectionCertificateUploader` (flujo de certificados con SAS, ver `integrations.md`).
- Cliente de Twilio (Queueable) para SMS por Case crítico.
- Tests Jest de `reportEquipmentIssue`.
