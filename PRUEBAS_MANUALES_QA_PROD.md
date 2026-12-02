# Instructivo: usuarios, sites y permisos para pruebas manuales (QA y PROD)

> Estado al 2026-11-06: el release `v0.1.0` ya está desplegado en QA y PROD (objetos, permission sets, LWC). **Falta todo lo manual**: usuarios, permission sets asignados, sitio de Experience Cloud y datos de prueba.
> Fuente: `architecture/experience-cloud.md`, `architecture/security-model.md` y `ROADMAP.md`. Si algo de aquí contradice esos docs, mandan los docs.
> Este archivo NO está commiteado (el repo es público). No escribas contraseñas ni auth URLs aquí.

Para retomar mañana: abre Claude Code en el repo y di _"Lee PRUEBAS_MANUALES_QA_PROD.md y continuemos desde la sección 'Checklist'"_.

---

## 1. Qué existe hoy y qué no (importante para no esperar de más)

| Existe (en el repo, ya desplegado)                                                                      | NO existe todavía                                                                                               |
| ------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------- |
| Permission sets `MineOps_Internal_User` y `MineOps_Portal_Customer`                                     | Perfiles/roles diferenciados Vendedor, Técnico, Supervisor (Fase 1, semanas 3-4 del ROADMAP)                    |
| OWD `Private` en `Equipment__c` y `Rental_Contract__c`                                                  | Role Hierarchy, Sharing Rules, Queues por especialidad                                                          |
| LWC `equipmentList`, `equipmentInspections`, `reportEquipmentIssue` y `EquipmentController` (USER_MODE) | El sitio de Experience Cloud, el perfil `MineOps Cliente`, los Sharing Sets                                     |
| App Lightning `MineOps360` y tabs de Equipo y Contrato                                                  | Field-Level Security por rol (hoy el permission set interno no incluye ningún campo de monto del contrato)      |

Consecuencia práctica: hoy solo se pueden probar **dos personas reales**: _usuario interno_ y _cliente del portal_. Vendedor/Técnico/Supervisor se prueban recién cuando se construya su perfil/rol; mientras tanto, créalos solo si quieres dejar los usuarios listos (sección 3, opcional).

---

## 2. Usuarios a crear

### 2.1 Obligatorios

| Usuario                    | Org          | Licencia / perfil                                                                | Permission set                         | Para qué sirve                                                                 |
| -------------------------- | ------------ | -------------------------------------------------------------------------------- | -------------------------------------- | ------------------------------------------------------------------------------ |
| **Tú (admin de la org)**   | QA y PROD    | Ya existe (System Administrator)                                                 | `MineOps_Internal_User`                | Ver la app MineOps360, cargar datos y probar como interno                      |
| **Portal: Minera Demo**    | QA y PROD    | Customer Community (o Plus), perfil `MineOps Cliente` (clon de Customer Community User) | `MineOps_Portal_Customer`       | La persona principal de la prueba: ve solo sus equipos y reporta fallas        |
| **Portal: otra minera**    | solo QA      | Igual que el anterior, otra cuenta (ej. `Minera Rival`)                          | `MineOps_Portal_Customer`              | Demostrar aislamiento: no debe ver nada de `Minera Demo`                       |

Notas:

- El permission set de portal **no se asigna al perfil de invitado (Guest)**. Si se lo das, rompes la regla del paso 8 del doc de portal.
- Asignar un permission set a un usuario de portal exige que su licencia lo permita. Si falla al asignar, revisa Setup → Company Information que haya licencias Customer Community libres.
- Un usuario de portal se crea **desde un Contacto** (Contact → Enable Customer User), nunca desde Users. Por eso primero hay Cuenta y Contacto.

### 2.2 Opcionales (dejarlos listos para la Fase 1)

Solo si hay licencias internas libres (revisa Company Information; las orgs gratuitas tienen pocas). Perfil base Standard User por ahora, con `MineOps_Internal_User`:

| Usuario sugerido | Rol de negocio (security-model.md)           | Qué se podrá validar cuando exista su perfil/rol          |
| ---------------- | -------------------------------------------- | --------------------------------------------------------- |
| `vendedor.demo`  | Vendedor                                     | Ve solo sus Opportunities/Accounts, no equipos de otros   |
| `tecnico.demo`   | Técnico de mantenimiento                     | Ve `Equipment__c`/`Inspection__c` de su zona, sin montos  |
| `supervisor.demo`| Supervisor                                   | Ve lo de su equipo vía Role Hierarchy                     |

Con OWD Private, un usuario interno que no es admin **solo ve los registros que es dueño de** (o que se le compartan). Para pruebas internas, crea los registros de prueba con ese usuario como Owner, o usa Manual Sharing.

### 2.3 Credenciales

Las contraseñas y usuarios de prueba van como secretos de **GitHub Environments** (`qa`, `prod`), nunca en el repo ni en este archivo. El repo es público, así que logs, traces y screenshots de Actions también lo son.

---

## 3. Datos de prueba (mismos nombres en QA y PROD)

Cuentas y contactos (antes de crear usuarios de portal):

| Cuenta         | Contacto           | Usuario de portal                |
| -------------- | ------------------ | -------------------------------- |
| `Minera Demo`  | `Contacto Demo`    | sí (obligatorio)                 |
| `Minera Rival` | `Contacto Rival`   | sí (solo QA)                     |

Equipos (`Equipment__c`; los valores de `Category__c`/`Status__c` deben coincidir con las picklists del repo, revísalas antes de cargar):

| Equipo                 | Cuenta         | Para probar                           |
| ---------------------- | -------------- | ------------------------------------- |
| `Andamio Layher 01`    | `Minera Demo`  | Aparece en el portal de Demo          |
| `Generador 02`         | `Minera Demo`  | Aparece en el portal de Demo          |
| `Excavadora 03`        | `Minera Rival` | **No** debe aparecer para Demo        |

Además: un `Rental_Contract__c` para `Minera Demo` y al menos una `Inspection__c` ligada a `Andamio Layher 01`.

Ejemplo por CLI (ajusta valores a las picklists reales):

```bash
sf data create record -o QA -s Account -v "Name='Minera Demo'"
sf data create record -o QA -s Account -v "Name='Minera Rival'"
sf data create record -o QA -s Equipment__c -v "Name='Andamio Layher 01' Category__c='Andamio' Status__c='Disponible' Account__c=<ID_MINERA_DEMO>"
```

En PROD usa solo `Minera Demo` y datos claramente ficticios.

---

## 4. Sites (Experience Cloud)

| Org      | Sitio                                                              | Cuándo                                               |
| -------- | ------------------------------------------------------------------ | ---------------------------------------------------- |
| **QA**   | `Portal MineOps`, URL `/portal`, plantilla Customer Account Portal (o Build Your Own LWR si quieres parecerte al portal de referencia del POC) | **Primero. Hoy/mañana.** |
| **PROD** | Mismo nombre y URL                                                 | Solo cuando QA esté probado y publicado              |

Reglas:

- Es **un solo sitio por org**. No crees uno de prueba y otro "definitivo".
- Activar Digital Experiences **no se puede deshacer** y exige elegir dominio. Hazlo primero en QA; en PROD solo después de validar.
- Si más adelante versionas el sitio (Paso 2 del doc de portal), la org CI también necesitará Digital Experiences activado.

### Orden exacto en QA

1. Setup → Company Information → User Licenses: confirmar licencias Customer Community libres.
2. Setup → Digital Experiences → Settings → Enable Digital Experiences (elegir dominio).
3. Setup → All Sites → New → crear `Portal MineOps` (`/portal`).
4. Clonar `Customer Community User` como `MineOps Cliente`; agregarlo en Administration → Members del sitio.
5. Sharing Sets para `MineOps Cliente` (Setup → Digital Experiences → Settings → Sharing Sets):
   - `Equipment__c`: `Account__c` = `User.Contact.AccountId`, Read Only.
   - `Rental_Contract__c`: `Account__c` = `User.Contact.AccountId`, Read Only.
   - `Case`: `AccountId` = `User.Contact.AccountId`, Read Only.
   - `Inspection__c` y `Contract_Line__c` no necesitan Sharing Set (hereda del padre).
6. Experience Builder:
   - Home: componente **Lista de equipos** (`equipmentList`).
   - Detalle de `Equipment__c`: **Inspecciones del equipo** y **Reportar falla de equipo**.
   - Navegación: "Mis equipos" y "Mis casos".
7. Guest: sin acceso a estos objetos.
8. Crear cuentas, contactos, equipos (sección 3); desde cada Contacto, **Enable Customer User** con perfil `MineOps Cliente`.
9. Asignar `MineOps_Portal_Customer` a cada usuario de portal.
10. **Publicar** el sitio.

---

## 5. Asignación de permisos (comandos)

Las orgs se autentican con login interactivo (los alias locales son `CI`, `QA`, `PROD`). Si no existe el alias:

```bash
sf org login web --alias QA
sf org login web --alias PROD
```

Usuario interno (tú). Primero consulta tu username exacto:

```bash
sf org display user -o QA
sf org assign permset -o QA   -n MineOps_Internal_User
sf org assign permset -o PROD -n MineOps_Internal_User
```

Usuarios de portal (el flag `-b` indica el username del usuario destino; sustituye por el real tras crearlo):

```bash
sf org assign permset -o QA   -n MineOps_Portal_Customer -b <username_portal_demo>
sf org assign permset -o QA   -n MineOps_Portal_Customer -b <username_portal_rival>
sf org assign permset -o PROD -n MineOps_Portal_Customer -b <username_portal_demo>
```

Verificar asignaciones:

```bash
sf data query -o QA -q "SELECT Assignee.Username, PermissionSet.Name FROM PermissionSetAssignment WHERE PermissionSet.Name LIKE 'MineOps%'"
```

Resumen de a quién va cada uno:

| Permission set             | Asignar a                                                         | NUNCA a                          |
| -------------------------- | ----------------------------------------------------------------- | -------------------------------- |
| `MineOps_Internal_User`    | Tú (admin) y, si los creas, vendedor/técnico/supervisor de prueba | Usuarios de portal, Guest        |
| `MineOps_Portal_Customer`  | Usuarios de portal (Minera Demo, Minera Rival)                    | Usuarios internos, Guest         |

Qué otorga cada uno (según el XML del repo): el interno tiene CRUD en los 4 objetos propios y en `Case` (sin borrar Case), y acceso a `EquipmentController`; el de portal es **solo lectura** en Equipo, Contrato, Línea e Inspección, puede **crear** `Case` (no editarlo) y tiene acceso a `EquipmentController`.

---

## 6. Pruebas manuales a ejecutar (cuando todo esté listo)

| #  | Como                  | Acción                                                         | Resultado esperado                                                  |
| -- | --------------------- | -------------------------------------------------------------- | ------------------------------------------------------------------- |
| 1  | Tú (interno)          | Abrir app `MineOps360`, tabs Equipo y Contrato                 | Aparecen y se pueden crear registros                                |
| 2  | Tú (interno)          | Contrato con fecha fin anterior al inicio                      | Bloqueado por la validation rule `End_Date_After_Start`             |
| 3  | Tú (interno)          | Contrato `Active` sin fecha fin                                | Bloqueado por `Active_Requires_End_Date`                            |
| 4  | Tú (interno)          | Revisar `Days_Remaining__c` y `Equipment_Count__c`             | Fórmula y roll-up correctos                                         |
| 5  | Portal Demo           | Entrar a `/portal`, ver Home                                   | Solo `Andamio Layher 01` y `Generador 02`                           |
| 6  | Portal Demo           | Abrir detalle de un equipo                                     | Se ven las inspecciones; no hay botón de editar                     |
| 7  | Portal Demo           | Reportar falla desde el equipo                                 | Se crea un `Case` con `Equipment__c` informado                      |
| 8  | Portal Rival          | Entrar a `/portal`                                             | Solo `Excavadora 03`; nada de `Minera Demo` (solo QA)               |
| 9  | Visitante sin login   | Abrir `/portal`                                                | No ve equipos ni contratos                                          |

Si 5 u 8 fallan, lo primero que hay que revisar son los Sharing Sets (paso 5 de la sección 4).

---

## 7. Checklist para retomar mañana

QA:

- [ ] Licencias Customer Community confirmadas
- [ ] Digital Experiences activado
- [ ] Sitio `Portal MineOps` (`/portal`) creado
- [ ] Perfil `MineOps Cliente` y miembro del sitio
- [ ] Sharing Sets (Equipo, Contrato, Case)
- [ ] Páginas con los 3 LWC
- [ ] Cuentas, contactos y datos de prueba cargados
- [ ] Usuarios de portal (Demo y Rival) creados
- [ ] `MineOps_Internal_User` asignado a ti
- [ ] `MineOps_Portal_Customer` asignado a Demo y Rival
- [ ] Sitio publicado y pruebas 1-9 ejecutadas

PROD (solo si QA pasó todo):

- [ ] Digital Experiences activado
- [ ] Sitio, perfil, Sharing Sets y páginas replicados
- [ ] `Minera Demo` + usuario de portal Demo
- [ ] Permission sets asignados
- [ ] Pruebas 1-7 ejecutadas

Después: guardar credenciales de los usuarios de prueba en GitHub Environments (`qa`, `prod`) y, cuando el sitio esté estable en QA, versionarlo (Paso 2 de `architecture/experience-cloud.md`).
