# Práctica 1. Análisis inicial de señales e integraciones del caso empresarial

**Módulo 1. Novedades e integraciones de Microsoft Defender XDR**

## Objetivo de la práctica:

Al finalizar la práctica, serás capaz de:

- Relacionar las señales del caso con el servicio de Defender que las aporta (Endpoint, Office 365, Identity, Entra ID Protection).
- Correlacionar entidades del incidente mediante Advanced Hunting sin repetir fundamentos de KQL.
- Establecer la prioridad del incidente y definir las acciones iniciales de investigación y respuesta.
- Documentar qué capacidades nuevas e integraciones están disponibles, en vista previa o pendientes en el tenant.

**Objetivo del temario:** Correlacionar las evidencias del incidente multidominio, establecer su prioridad y definir las acciones iniciales de investigación y respuesta utilizando las capacidades operativas del portal de Microsoft Defender.

**Descripción:** Altavista Servicios Financieros (empresa ficticia) recibió una campaña de correo con el asunto *Actualización de nómina – acción requerida*. Poco después, Identity Protection marcó varias cuentas como en riesgo y Defender for Endpoint generó alertas en dos equipos. El instructor agrupó las alertas en el incidente `XDR-LAB · Caso Altavista`. En esta práctica analizarás el incidente en el portal de Microsoft Defender, correlacionarás las evidencias de identidades, correo y dispositivos con Advanced Hunting, establecerás su prioridad y dejarás documentadas las acciones iniciales en la bitácora que usarás en todo el taller. También comprobarás qué novedades e integraciones (Cases, Automations, Microsoft Sentinel/ISOC) están realmente disponibles en tu tenant.

## Objetivo Visual

Actividades de la práctica y su duración:

```mermaid
flowchart LR
    I(["Inicio"])
    I --> T1["Tarea 1<br/>Preparar la bitácora y revisar el panel de inicio<br/>⏱️ 7 min"]
    T1 --> T2["Tarea 2<br/>Correlacionar el incidente y sus entidades<br/>⏱️ 11 min"]
    T2 --> T3["Tarea 3<br/>Establecer la prioridad y las acciones iniciales<br/>⏱️ 10 min"]
    T3 --> T4["Tarea 4<br/>Documentar novedades, servicios e integraciones<br/>⏱️ 8 min"]
    T4 --> F(["Incidente priorizado y matriz de capacidades documentada"])
    classDef t fill:#e8f0fe,stroke:#1f4e79,color:#1f2a44
    classDef f fill:#fff4ce,stroke:#b08900,color:#1f2a44
    class T1,T2,T3,T4 t
    class F f
```

Origen de las señales del caso que se analiza en esta práctica:

```mermaid
flowchart LR
    C["Campaña de correo<br/>Actualización de nómina"] --> MDO["Defender for Office 365"]
    R["Cuentas en riesgo<br/>ana, bruno, carla, diego"] --> IDP["Entra ID Protection<br/>y Defender for Identity"]
    D["Equipos XDR-WS01<br/>y XDR-WS02"] --> MDE["Defender for Endpoint"]
    MDO --> X(("Incidente<br/>XDR-LAB · Caso Altavista"))
    IDP --> X
    MDE --> X
    X --> AH["Advanced Hunting<br/>correlación"]
    X --> CA["Cases y Automations<br/>si están habilitados"]
    X --> B["Bitácora del caso<br/>prioridad y acciones iniciales"]
    style X fill:#fff4ce,stroke:#b08900
    style B fill:#e8f0fe,stroke:#1f4e79
```

## Duración aproximada:

- 36 minutos.

## Tabla de ayuda:

Utiliza esta información durante el laboratorio.

| Elemento | Valor |
|---|---|
| Portal de Microsoft Defender | [https://security.microsoft.com](https://security.microsoft.com) |
| Centro de administración de Microsoft Entra | [https://entra.microsoft.com](https://entra.microsoft.com) |
| Incidente del caso | `XDR-LAB · Caso Altavista` |
| Cuenta del participante | `analista.xdr@[TENANT].onmicrosoft.com` (Security Administrator, Conditional Access Administrator, Exchange Administrator y User Administrator en el tenant de pruebas) |
| Cuentas para comprobar roles | `operador.soc@[TENANT].onmicrosoft.com` (Security Operator) y `lector.soc@[TENANT].onmicrosoft.com` (Security Reader) |
| Usuarios del caso | `ana.mora`, `bruno.diaz`, `carla.rios`, `diego.luna` (lote) y `elena.vega` (fuera del lote) |
| Dispositivos del caso | `XDR-WS01` (usuaria ana.mora) y `XDR-WS02` (usuario bruno.diaz) |
| Bitácora del caso | [Bitacora_Caso_XDR.md](../Capitulo01/recursos/Bitacora_Caso_XDR.md) |
| Novedades del portal | [What's new in Microsoft Defender XDR](https://learn.microsoft.com/es-es/defender-xdr/whats-new) |
| Advanced Hunting | Portal de Defender > **Investigación y respuesta > Búsqueda > Búsqueda avanzada** |

> Sustituye `[TENANT]` por el nombre del tenant de pruebas que te asigne el instructor. Todos los usuarios, equipos, dominios y mensajes del caso son de laboratorio. No escribas contraseñas, claves ni tokens en la bitácora, en capturas ni en el chat del curso.

## Entorno de laboratorio

| Componente | Versión / licencia | Uso en la práctica | Fuente oficial |
|---|---|---|---|
| Microsoft Defender XDR (portal de Microsoft Defender) | Servicio en la nube (versión vigente) | Incidentes, Advanced Hunting, Action Center y respuesta coordinada | https://learn.microsoft.com/es-es/defender-xdr/microsoft-365-defender |
| Microsoft 365 E5 | Licencia del tenant de pruebas | Licenciamiento de cuentas y servicios del taller | https://learn.microsoft.com/es-es/office365/servicedescriptions/microsoft-365-service-descriptions/microsoft-365-tenantlevel-services-licensing-guidance/microsoft-365-security-compliance-licensing-guidance |
| Microsoft Defender for Endpoint | Plan 2 | Device Timeline, Live Response, paquete de investigación, aislamiento | https://learn.microsoft.com/es-es/defender-endpoint/ |
| Microsoft Defender for Office 365 | Plan 2 | Threat Explorer, purga de mensajes y políticas de protección | https://learn.microsoft.com/es-es/defender-office-365/ |
| Microsoft Defender for Identity | Servicio en la nube (sensor si existe AD DS) | Señales de identidad del incidente | https://learn.microsoft.com/es-es/defender-for-identity/ |
| Microsoft Entra ID P2 | Identity Protection y acceso condicional | Usuarios en riesgo y directivas basadas en riesgo | https://learn.microsoft.com/es-es/entra/id-protection/ |
| KQL en Advanced Hunting | Esquema vigente de Advanced Hunting | Correlación de correo, identidades y dispositivos | https://learn.microsoft.com/es-es/defender-xdr/advanced-hunting-overview |
| Microsoft Sentinel / ISOC | Vista previa pública (si el tenant es elegible) | Revisión de Cases, Automations e integración SIEM/XDR | https://learn.microsoft.com/es-es/azure/sentinel/microsoft-sentinel-defender-portal |
| Microsoft Edge o Google Chrome | Versión actual | Acceso a los portales | https://www.microsoft.com/es-es/edge |

> Microsoft Defender XDR, Entra ID y Exchange Online son servicios en la nube que se actualizan continuamente: los nombres de menús y botones pueden variar ligeramente. Si una opción no aparece, regístralo en la bitácora como **no disponible en el tenant** y continúa con la alternativa indicada.

## Recursos

| Recurso | Descripción |
|---|---|
| [Bitacora_Caso_XDR.md](recursos/Bitacora_Caso_XDR.md) | Plantilla de bitácora que se completa en las cinco prácticas. |
| [consultas_p1.kql](recursos/consultas_p1.kql) | Consultas de correlación de entidades y línea de tiempo de alertas. |
| [Setup Guide](../SETUP_GUIDE.md) | Preparación del tenant y de los datos del caso que realiza el instructor. |

## Instrucciones

### Tarea 1. Preparar la bitácora y revisar el panel de inicio (7 min)

**Objetivo de la tarea:** Tener la bitácora del caso abierta y registrar qué tarjetas del panel de inicio aportan información útil al incidente.

Paso 1. Descargar [Bitacora_Caso_XDR.md](recursos/Bitacora_Caso_XDR.md) y abrirla en un editor de texto (por ejemplo, Visual Studio Code o el Bloc de notas). Completar la sección **Datos generales** con tu nombre, el tenant asignado y la fecha.

Paso 2. Iniciar sesión en el [portal de Microsoft Defender](https://security.microsoft.com) con `analista.xdr@[TENANT].onmicrosoft.com`.

Paso 3. En **Inicio**, identificar las tarjetas relacionadas con incidentes activos, identidades en riesgo, dispositivos y amenazas de correo. Seleccionar cada tarjeta relevante para comprobar a qué vista lleva.

Paso 4. Registrar en la bitácora, sección **Práctica 1 > Panel de inicio**, al menos tres tarjetas, la pregunta del incidente que ayudan a responder y el servicio que aporta sus datos.

> ✅ **Comprobación:** La bitácora tiene los datos generales y al menos tres tarjetas del panel de inicio con su servicio de origen.

### Tarea 2. Correlacionar el incidente y sus entidades (11 min)

**Objetivo de la tarea:** Identificar alertas, entidades afectadas y servicios de origen del incidente del caso.

Paso 1. Abrir **Investigación y respuesta > Incidentes y alertas > Incidentes** y buscar `XDR-LAB · Caso Altavista`. Abrir el incidente.

Paso 2. En la pestaña **Historia del ataque** (Attack story), revisar el gráfico del incidente y las alertas en orden cronológico. Anotar la primera y la última alerta.

Paso 3. Abrir las pestañas **Alertas**, **Recursos** (Assets: dispositivos, usuarios y buzones) y **Evidencia y respuesta**. Anotar las entidades afectadas por superficie: identidades, buzones/mensajes y dispositivos.

Paso 4. Abrir **Búsqueda avanzada** en una pestaña nueva y ejecutar la siguiente consulta (también está en [consultas_p1.kql](recursos/consultas_p1.kql)):

```kql
// Práctica 1 · Entidades del caso por servicio de origen (últimos 7 días)
let Usuarios = dynamic(["ana.mora", "bruno.diaz", "carla.rios", "diego.luna", "elena.vega"]);
let Equipos = dynamic(["xdr-ws01", "xdr-ws02"]);
AlertEvidence
| where Timestamp > ago(7d)
| where AccountUpn has_any (Usuarios) or AccountName has_any (Usuarios)
    or DeviceName has_any (Equipos) or EntityType in ("MailMessage", "Mailbox", "Url")
| summarize Alertas = dcount(AlertId), Titulos = make_set(Title, 10),
            Entidades = make_set(coalesce(AccountUpn, DeviceName, EmailSubject, RemoteUrl, FileName), 15)
    by ServiceSource, EntityType
| order by ServiceSource asc, Alertas desc
```

La consulta agrupa la evidencia por servicio de origen (`ServiceSource`) y tipo de entidad. No es necesario modificarla.

Paso 5. Ejecutar la segunda consulta para obtener la secuencia temporal de las alertas:

```kql
// Práctica 1 · Línea de tiempo resumida de alertas por servicio
let Usuarios = dynamic(["ana.mora", "bruno.diaz", "carla.rios", "diego.luna", "elena.vega"]);
let Equipos = dynamic(["xdr-ws01", "xdr-ws02"]);
AlertEvidence
| where Timestamp > ago(7d)
| where AccountUpn has_any (Usuarios) or DeviceName has_any (Equipos) or EntityType == "MailMessage"
| summarize PrimeraEvidencia = min(Timestamp), UltimaEvidencia = max(Timestamp) by AlertId, Title, ServiceSource
| order by PrimeraEvidencia asc
```

Paso 6. Comparar los resultados con lo observado en el incidente. Registrar en la bitácora qué entidades aparecen en más de un servicio (por ejemplo, una usuaria que recibió el correo y además usa un equipo con alertas).

> ✅ **Comprobación:** La bitácora contiene las entidades por superficie y al menos una relación entre dos servicios distintos.

### Tarea 3. Establecer la prioridad y las acciones iniciales (10 min)

**Objetivo de la tarea:** Dejar el incidente asignado, etiquetado y con una prioridad justificada, junto con las primeras acciones de investigación y respuesta.

Paso 1. En el incidente, seleccionar **Administrar incidente** (Manage incident). Asignarte el incidente, cambiar el estado a **En curso** (In progress) y agregar las etiquetas `XDR-LAB` y `Caso-Altavista`.

Paso 2. Revisar la gravedad del incidente y, si aparece, la **puntuación de prioridad** (priority score). Comparar con lo que encontraste: número de superficies afectadas, cuentas en riesgo y alertas de dispositivo.

Paso 3. Escribir en el campo de comentarios del incidente una justificación breve de la prioridad (2 a 3 líneas). No incluir contraseñas ni datos personales.

Paso 4. En la bitácora, completar la tabla **Acciones iniciales** con 4 a 6 acciones ordenadas por urgencia. Por cada acción indicar superficie (identidad, correo o dispositivo), responsable y práctica del taller en la que se ejecutará (2, 3, 4 o 5).

Paso 5. Comprobar si en el menú de navegación aparecen **Cases** (Casos) y **Automations** (Automatizaciones). Si aparecen, crear un caso llamado `Caso Altavista [TU NOMBRE]`, vincularle el incidente y revisar qué automatizaciones están asociadas. Si no aparecen, registrar en la bitácora que la capacidad **no está habilitada en el tenant**.

> ✅ **Comprobación:** El incidente está asignado a ti, en curso y etiquetado; la bitácora tiene la prioridad justificada y las acciones iniciales.

### Tarea 4. Documentar novedades, servicios e integraciones (8 min)

**Objetivo de la tarea:** Completar la matriz de capacidades distinguiendo lo comprobado, lo que está en vista previa y lo pendiente.

Paso 1. Abrir la página [What's new in Microsoft Defender XDR](https://learn.microsoft.com/es-es/defender-xdr/whats-new) y localizar las entradas de septiembre y noviembre de 2026 sobre Cases, Automations, Advanced Hunting, detecciones personalizadas e integración SIEM/XDR (Microsoft Sentinel e ISOC).

Paso 2. En el portal, abrir **Configuración > Microsoft Defender XDR** y **Configuración > Puntos de conexión > Características avanzadas** para comprobar qué servicios e integraciones están conectados (por ejemplo, Defender for Identity, Defender for Office 365, Microsoft Sentinel).

Paso 3. Comprobar si **Microsoft Sentinel** aparece en el menú del portal. No crear un área de trabajo ni ejecutar playbooks: si no está disponible, limitarse a la revisión documental.

Paso 4. Completar en la bitácora la **Matriz de capacidades** con al menos cinco filas: capacidad, servicio de origen de la señal, estado (**Disponibilidad general**, **Vista previa**, **No habilitada en el tenant**), pregunta del incidente que ayuda a responder y evidencia (pantalla o resultado de consulta).

> ✅ **Comprobación:** La matriz tiene al menos cinco capacidades con su estado real en el tenant y la evidencia que lo comprueba.

### Resultado esperado

Al finalizar la práctica deberás contar con:

- El incidente `XDR-LAB · Caso Altavista` asignado a tu cuenta, en estado En curso y con las etiquetas `XDR-LAB` y `Caso-Altavista`.
- La bitácora con las entidades por superficie, la prioridad justificada y 4 a 6 acciones iniciales.
- La matriz de capacidades con el estado real de Cases, Automations, Advanced Hunting, detecciones personalizadas y Sentinel/ISOC en el tenant.

<!-- Agregar captura del resultado esperado: ../images/p01-resultado.png -->

## Resumen

Durante esta práctica:

- Relacionaste cada señal del caso con el servicio de Defender que la origina.
- Correlacionaste entidades de identidad, correo y dispositivo con Advanced Hunting.
- Priorizaste el incidente y definiste las acciones iniciales para las siguientes prácticas.
- Distinguiste entre capacidades disponibles, en vista previa y no habilitadas en el tenant.

**Continuidad del caso:** la lista de cuentas afectadas y las acciones iniciales de identidad que registraste se usan en la Práctica 2.

## Solución de problemas frecuentes

| Síntoma | Causa probable | Solución |
|---|---|---|
| No aparece el incidente `XDR-LAB · Caso Altavista` | El incidente se creó con otro nombre o los filtros ocultan incidentes resueltos | Quitar los filtros de estado y buscar por la etiqueta `XDR-LAB`; si no existe, avisar al instructor (Setup Guide, sección 6). |
| La consulta devuelve 0 filas | El intervalo de tiempo no cubre la preparación del caso | Cambiar `ago(7d)` por `ago(30d)` y volver a ejecutar. |
| Error de tabla o columna en Advanced Hunting | El esquema cambió o el servicio no está conectado | Revisar el panel **Esquema** de Búsqueda avanzada y registrar el servicio como no disponible. |
| No se puede asignar el incidente | La cuenta no tiene permisos de respuesta | Cerrar sesión e iniciar con `analista.xdr`; comprobar los roles con el instructor. |

## Recursos opcionales y referencias

- [Investigar incidentes en el portal de Microsoft Defender](https://learn.microsoft.com/es-es/defender-xdr/investigate-incidents)
- [Administrar incidentes](https://learn.microsoft.com/es-es/defender-xdr/manage-incidents)
- [Esquema de Advanced Hunting](https://learn.microsoft.com/es-es/defender-xdr/advanced-hunting-schema-tables)
- [Microsoft Sentinel en el portal de Defender](https://learn.microsoft.com/es-es/azure/sentinel/microsoft-sentinel-defender-portal)
- [Novedades de Microsoft Defender XDR](https://learn.microsoft.com/es-es/defender-xdr/whats-new)

---

[Inicio](../README.md) · [Siguiente: Práctica 2 ➡](../Capitulo02/README.md)
