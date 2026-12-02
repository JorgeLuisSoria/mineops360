# MineOps360

Plataforma de gestión de alquiler y mantenimiento de equipos y maquinaria para proyectos mineros, construida sobre Salesforce (Sales Cloud + Service Cloud + Experience Cloud) con integraciones a Azure Blob Storage y Twilio.

Proyecto de portafolio construido en sprints semanales simulados con GitHub por Jorge Soria. Nació como proyecto compartido con Carlos Soria (experto de mantenimiento de maquinaria minera y ventas de andamios Doka & Layher), quien aportó el modelo de negocio; desde diciembre 2026 el desarrollo continúa en solitario.

## 📋 De qué trata

Una empresa minera alquila equipos y maquinaria (andamios, maquinaria pesada, equipos de izaje, vehículos, generadores) a distintas compañías mineras clientes. MineOps360 cubre todo el ciclo:

- **Venta y alquiler** del equipo (Sales Cloud): oportunidades, contratos de alquiler, aprobaciones de descuento.
- **Mantenimiento y soporte** (Service Cloud): reporte de fallas, asignación a técnicos por especialidad, SLA de respuesta, base de conocimiento, consola de atención con dial.
- **Autogestión del cliente** (Experience Cloud): un portal donde cada empresa minera ve solo sus propios equipos y contratos, reporta incidencias y descarga certificados de inspección.
- **Integraciones**: los certificados de inspección se suben y descargan directo a Azure Blob Storage mediante un SAS firmado desde Apex, y las notificaciones críticas de servicio se envían por SMS vía Twilio.

El proyecto está pensado para reflejar el día a día real de un equipo de implementación Salesforce — modelado de datos, seguridad, automatización declarativa, Apex, integraciones — construido en sprints semanales con Pull Requests, revisiones cruzadas, y un pipeline de CI/CD real sobre 3 orgs (CI, QA, PROD).

## 🏗️ Arquitectura

La documentación técnica profunda vive en [`architecture/`](architecture/) para no inflar este README:

- [Modelo de datos](architecture/data-model.md) — objetos, relaciones y diagrama ER
- [Modelo de seguridad](architecture/security-model.md) — roles, OWD, sharing
- [Alcance por nube](architecture/cloud-scope.md) — Sales / Service / Experience Cloud y stack tecnológico
- [Integraciones](architecture/integrations.md) — Azure Blob con SAS, Apex REST, Twilio
- [Mapa de código](architecture/code-map.md) — clases Apex, trigger y LWC
- [Pipeline CI/CD](architecture/ci-cd.md) — workflows, orgs, branch protection
- [Experience Cloud](architecture/experience-cloud.md) — portal del cliente: qué va en el repo y qué se configura a mano

El plan de trabajo semana a semana está en [`ROADMAP.md`](ROADMAP.md).

## 👥 Roles del equipo

- **Tech Lead / Integraciones:** revisa y aprueba PRs hacia `qa`/`main`, crea los Releases, construye la capa de Apex/integraciones.
- **Desarrollador Junior:** construye cada feature declarativa primero (modelo de datos, automatización, seguridad), abre PRs contra `develop`.
