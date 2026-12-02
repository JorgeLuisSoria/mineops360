# Arquitectura de integración

> Decisión (2 dic 2026): se descarta el backend Java propio. Los certificados se suben **directo a Azure Blob Storage con un SAS firmado por Apex**. Motivo: desarrollo en solitario, menos infraestructura que mantener, y es un patrón de integración más defendible.

## Vista general

```
LWC ──► Apex (valida acceso y firma SAS) ──► LWC hace PUT directo ──► Azure Blob Storage (contenedor privado)
LWC ──► Apex (confirma subida, guarda Certificate_URL__c en Inspection__c)
LWC ──► Apex (SAS de lectura corto) ──► el navegador descarga el blob

Case crítico cambia de estado ──► Apex Queueable ──► Twilio API (SMS al cliente)

Sistema externo ──GET──► Apex REST (EquipmentRestResource) ──► Equipment__c
```

## 1. Certificados de inspección: Azure Blob con SAS (pendiente de construir)

- **Contenedor privado** `certificados`, sin acceso anónimo.
- **Apex firma el SAS** con HMAC-SHA256 (`Crypto.generateMac`) usando la clave de la storage account. El SAS de escritura dura unos 10 minutos y solo permite crear un blob con nombre fijo. El de lectura es igual de corto.
- **Antes de firmar**, Apex verifica que el usuario tenga acceso a la `Inspection__c` (así un cliente del portal solo sube o descarga lo suyo).
- **El LWC sube directo** con `PUT` y el header `x-ms-blob-type: BlockBlob`. El archivo no pasa por Salesforce.
- **`Certificate_URL__c`** guarda la URL del blob **sin** el SAS. Para descargar siempre se pide un SAS de lectura nuevo.
- **Secreto:** la account key vive en un Custom Setting cargado a mano en cada org. Nunca se commitea.
- **Configuración manual en Azure:** storage account LRS, contenedor privado, regla CORS (orígenes de Salesforce; métodos `GET, PUT, HEAD, OPTIONS`; headers `*`).
- **Configuración en Salesforce:** CSP Trusted Site para `*.blob.core.windows.net` (se versiona como metadata).
- **Limitaciones conocidas:** el SAS no limita tamaño ni contenido, así que se valida extensión y tamaño en Apex y en el LWC. No hay antivirus.
- **Mejora futura:** User Delegation SAS con Entra ID (Named Credential con OAuth client credentials), para no guardar la clave de la cuenta.

## 2. Apex REST (construido, v0.2.0)

`EquipmentRestResource` expone `GET /services/apexrest/mineops/v1/equipment[/{id}]` para que sistemas externos consulten equipos. Corre en `USER_MODE`: el usuario de integración solo ve lo que sus permisos permiten. Detalle en `code-map.md`.

## 3. Twilio (pendiente de construir)

- Apex Queueable con callout a la API REST de Twilio cuando un Case de falla crítica cambia de estado.
- Credenciales (Account SID y Auth Token) en una Named Credential o External Credential configurada a mano en cada org. Nunca en el repo.
- Tests con `HttpCalloutMock`.
