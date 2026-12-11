# Práctica 4. Investigación y contención en los dispositivos del caso

**Módulo 4. Investigación avanzada y respuesta en dispositivos**

## Objetivo de la práctica:

Al finalizar la práctica, serás capaz de:

- Construir una cronología sustentada del dispositivo con KQL y Device Timeline.
- Ejecutar comandos básicos y avanzados de Live Response y un script de la biblioteca.
- Recopilar el paquete de investigación y verificar la contención del dispositivo.
- Clasificar las alertas con evidencia y contrastar la respuesta manual con la protección automatizada de Defender Antivirus.

**Objetivo del temario:** Producir una cronología sustentada, conservar resultados de comandos, script y paquete de investigación, justificar la clasificación de alertas y verificar la contención y las acciones de remediación disponibles.

**Descripción:** Los equipos `XDR-WS01` y `XDR-WS02` presentan alertas relacionadas con el caso. En esta práctica correlacionarás KQL y Device Timeline con las evidencias previas para construir una cronología, ejecutarás comandos básicos y avanzados de Live Response y un script de biblioteca, recopilarás el paquete de investigación, aislarás el equipo comprometido y clasificarás las alertas con evidencia. También revisarás las acciones de remediación de Action Center y el análisis completo bajo demanda de Microsoft Defender Antivirus. Según el temario, desde el 1 de septiembre de 2026 AIR ya no es una experiencia independiente en Defender for Endpoint: sus capacidades están integradas en la protección predeterminada de Defender Antivirus, por lo que **no se iniciarán investigaciones AIR independientes**.

## Objetivo Visual

Actividades de la práctica y su duración:

```mermaid
flowchart LR
    I(["Inicio"])
    I --> T1["Tarea 1<br/>Construir la cronología con KQL y Device Timeline<br/>⏱️ 18 min"]
    T1 --> T2["Tarea 2<br/>Ejecutar comandos básicos y avanzados de Live Response<br/>⏱️ 15 min"]
    T2 --> T3["Tarea 3<br/>Ejecutar un script de la biblioteca de Live Response<br/>⏱️ 10 min"]
    T3 --> T4["Tarea 4<br/>Recopilar el paquete de investigación y aislar el equipo<br/>⏱️ 15 min"]
    T4 --> T5["Tarea 5<br/>Clasificar las alertas y revisar la remediación disponible<br/>⏱️ 14 min"]
    T5 --> F(["Cronología, evidencias y equipo contenido"])
    classDef t fill:#e8f0fe,stroke:#1f4e79,color:#1f2a44
    classDef f fill:#fff4ce,stroke:#b08900,color:#1f2a44
    class T1,T2,T3,T4,T5 t
    class F f
```

Secuencia de investigación y respuesta en XDR-WS01:

```mermaid
flowchart TD
    K["KQL<br/>procesos, archivos, tareas"] --> TL["Device Timeline<br/>cronología"]
    TL --> LR["Live Response<br/>comandos básicos y avanzados"]
    LR --> SC["Script de biblioteca<br/>Get-XdrLabTriage.ps1"]
    SC --> PK["Paquete de investigación"]
    PK --> IS["Aislamiento del dispositivo"]
    IS --> AC["Action Center<br/>y análisis completo"]
    AC --> CL["Clasificación de alertas<br/>con evidencia"]
    style IS fill:#fff4ce,stroke:#b08900
    style CL fill:#e8f0fe,stroke:#1f4e79
```

## Duración aproximada:

- 72 minutos.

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
| Carpeta de artefactos en el equipo | `C:\XdrLab` (script `update.ps1` y tarea programada `XdrLabUpdater`) |
| Script de biblioteca | `Get-XdrLabTriage.ps1` (modos `Revisar` y `Eliminar`) |
| Live Response | Página del dispositivo > **⋯ > Iniciar sesión de respuesta en vivo** |
| Carpeta local de evidencias | `C:\XdrCurso\P4` en tu equipo |

> Sustituye `[TENANT]` por el nombre del tenant de pruebas que te asigne el instructor. Todos los usuarios, equipos, dominios y mensajes del caso son de laboratorio. No escribas contraseñas, claves ni tokens en la bitácora, en capturas ni en el chat del curso.

## Entorno de laboratorio

| Componente | Versión / licencia | Uso en la práctica | Fuente oficial |
|---|---|---|---|
| Microsoft Defender for Endpoint | Plan 2 | Device Timeline, Live Response, paquete de investigación, aislamiento | https://learn.microsoft.com/es-es/defender-endpoint/ |
| Microsoft Defender Antivirus | Versión de plataforma y motor del dispositivo | Protección automatizada y análisis completo bajo demanda | https://learn.microsoft.com/es-es/defender-endpoint/microsoft-defender-antivirus-windows |
| Microsoft Defender XDR (portal de Microsoft Defender) | Servicio en la nube (versión vigente) | Incidentes, Advanced Hunting, Action Center y respuesta coordinada | https://learn.microsoft.com/es-es/defender-xdr/microsoft-365-defender |
| KQL en Advanced Hunting | Esquema vigente de Advanced Hunting | Correlación de correo, identidades y dispositivos | https://learn.microsoft.com/es-es/defender-xdr/advanced-hunting-overview |
| Dispositivos Windows 11 de laboratorio | Windows 11 Enterprise 23H2 o posterior (por confirmar en el entorno) | Equipos XDR-WS01 y XDR-WS02 incorporados a Defender for Endpoint | https://learn.microsoft.com/es-es/defender-endpoint/minimum-requirements |
| Microsoft 365 E5 | Licencia del tenant de pruebas | Licenciamiento de cuentas y servicios del taller | https://learn.microsoft.com/es-es/office365/servicedescriptions/microsoft-365-service-descriptions/microsoft-365-tenantlevel-services-licensing-guidance/microsoft-365-security-compliance-licensing-guidance |
| Microsoft Edge o Google Chrome | Versión actual | Acceso a los portales | https://www.microsoft.com/es-es/edge |

> Microsoft Defender XDR, Entra ID y Exchange Online son servicios en la nube que se actualizan continuamente: los nombres de menús y botones pueden variar ligeramente. Si una opción no aparece, regístralo en la bitácora como **no disponible en el tenant** y continúa con la alternativa indicada.

## Recursos

| Recurso | Descripción |
|---|---|
| [Get-XdrLabTriage.ps1](recursos/Get-XdrLabTriage.ps1) | Script para la biblioteca de Live Response: revisa y elimina los artefactos del caso. |
| [consultas_p4.kql](recursos/consultas_p4.kql) | Consultas de procesos, archivos, tareas programadas y detecciones. |
| [Bitacora_Caso_XDR.md](../Capitulo01/recursos/Bitacora_Caso_XDR.md) | Bitácora del caso (sección Práctica 4). |

## Instrucciones

### Tarea 1. Construir la cronología con KQL y Device Timeline (18 min)

**Objetivo de la tarea:** Obtener una cronología del equipo comprometido sustentada en eventos.

Paso 1. En Búsqueda avanzada, ejecutar la consulta de procesos (archivo [consultas_p4.kql](recursos/consultas_p4.kql)):

```kql
// Práctica 4 · Procesos relevantes en los equipos del caso
DeviceProcessEvents
| where Timestamp > ago(7d)
| where DeviceName startswith "xdr-ws"
| where FileName in~ ("powershell.exe", "pwsh.exe", "schtasks.exe", "cmd.exe", "wscript.exe")
| project Timestamp, DeviceName, AccountName, FileName, ProcessCommandLine,
          InitiatingProcessFileName, InitiatingProcessCommandLine
| order by Timestamp asc
```

Paso 2. Ejecutar la consulta de archivos, tareas programadas y detecciones:

```kql
// Práctica 4 · Archivos, tareas programadas y detecciones antivirus
union
 (DeviceFileEvents | where Timestamp > ago(7d) and DeviceName startswith "xdr-ws"
    | where FolderPath has_any (@"C:\XdrLab", @"C:\test-MDATP-test")
    | project Timestamp, DeviceName, Evento = ActionType, Detalle = FolderPath),
 (DeviceEvents | where Timestamp > ago(7d) and DeviceName startswith "xdr-ws"
    | where ActionType in ("ScheduledTaskCreated", "ScheduledTaskDeleted", "AntivirusDetection")
    | project Timestamp, DeviceName, Evento = ActionType, Detalle = coalesce(FileName, tostring(AdditionalFields)))
| order by Timestamp asc
```

Paso 3. Identificar el equipo que se conectó a la URL de la campaña (Práctica 3) y los eventos posteriores: ejecución de PowerShell, creación de `C:\XdrLab\update.ps1`, creación de la tarea `XdrLabUpdater` y detecciones antivirus.

Paso 4. Abrir **Activos > Dispositivos > XDR-WS01 > Escala de tiempo** (Timeline). Filtrar el intervalo de los eventos encontrados y localizar los mismos eventos. Marcarlos con la opción **Marcar evento** (flag) para conservarlos.

Paso 5. Completar en la bitácora la **Cronología del dispositivo** con al menos seis eventos: hora, equipo, evento, proceso o archivo, fuente (KQL o Timeline) y relación con el correo o la identidad.

> ✅ **Comprobación:** La cronología tiene al menos seis eventos sustentados y relacionados con las evidencias de correo e identidad.

### Tarea 2. Ejecutar comandos básicos y avanzados de Live Response (15 min)

**Objetivo de la tarea:** Obtener evidencias directamente del equipo mediante una sesión de Live Response.

Paso 1. En la página de `XDR-WS01`, seleccionar **⋯ > Iniciar sesión de respuesta en vivo**. Esperar a que el estado sea **Conectado**.

Paso 2. Ejecutar los comandos básicos y guardar la salida de cada uno (botón **Copiar** o **Descargar**):

```text
help
processes
connections
scheduledtasks
persistence
dir C:\XdrLab
fileinfo C:\XdrLab\update.ps1
```

Si la salida de `processes` es muy extensa, usar `processes -name powershell.exe`.

Paso 3. Ejecutar los comandos avanzados:

```text
findfile update.ps1
getfile C:\XdrLab\update.ps1
analyze file C:\XdrLab\update.ps1
```

`getfile` descarga el archivo a tu equipo; `analyze` lo envía a análisis en la nube. Espera el resultado antes de continuar.

Paso 4. Guardar las salidas en `C:\XdrCurso\P4` y anotar en la bitácora los hallazgos: proceso, conexión o tarea relacionados con el caso.

> ✅ **Comprobación:** Las salidas de los comandos básicos y avanzados están guardadas y la bitácora resume los hallazgos.

### Tarea 3. Ejecutar un script de la biblioteca de Live Response (10 min)

**Objetivo de la tarea:** Revisar y eliminar los artefactos del caso con un script controlado.

Paso 1. Descargar [Get-XdrLabTriage.ps1](recursos/Get-XdrLabTriage.ps1) y revisar su contenido antes de cargarlo.

Paso 2. En la sesión de Live Response, seleccionar **Cargar archivo en la biblioteca** (Upload file to library), elegir el script, escribir la descripción `XDR-LAB triage` y confirmar. Ejecutar `library` para comprobar que aparece.

Paso 3. Ejecutar el script en modo de revisión:

```text
run Get-XdrLabTriage.ps1 -parameters "-Modo Revisar"
```

El script muestra la tarea programada, el archivo, su hash SHA-256 y las conexiones de PowerShell. No modifica nada en este modo.

Paso 4. Ejecutar el script en modo de eliminación y comprobar el resultado:

```text
run Get-XdrLabTriage.ps1 -parameters "-Modo Eliminar"
scheduledtasks
dir C:\XdrLab
```

La tarea `XdrLabUpdater` ya no debe aparecer. El archivo `update.ps1` se conserva para el paquete de investigación.

> ✅ **Comprobación:** La tarea XdrLabUpdater ya no existe en el equipo y la salida del script está guardada.

### Tarea 4. Recopilar el paquete de investigación y aislar el equipo (15 min)

**Objetivo de la tarea:** Conservar el paquete de investigación y contener el dispositivo verificando su estado.

Paso 1. Cerrar la sesión de Live Response. En la página de `XDR-WS01`, seleccionar **⋯ > Recopilar paquete de investigación**, escribir el comentario `XDR-LAB Caso Altavista` y confirmar.

Paso 2. Seleccionar **Aislar dispositivo**, elegir aislamiento **Completo**, escribir el comentario `XDR-LAB contención` y confirmar.

Paso 3. Abrir **Centro de actividades > Historial** y comprobar que ambas acciones aparecen como **Completadas**. Descargar el paquete de investigación (archivo `.zip`) a `C:\XdrCurso\P4`.

Paso 4. Abrir el paquete y revisar las carpetas **Processes**, **Scheduled tasks**, **Network connections** y **Autoruns**. Anotar en la bitácora un hallazgo de cada carpeta.

Paso 5. Comprobar la contención: en la página del dispositivo debe aparecer el estado **Aislado**. Si el instructor lo permite, abrir una sesión remota en `XDR-WS01` y comprobar que no hay acceso a Internet. Iniciar una nueva sesión de Live Response para confirmar que sigue disponible durante el aislamiento.

> ✅ **Comprobación:** El paquete está descargado, el equipo aparece Aislado y Live Response sigue disponible.

### Tarea 5. Clasificar las alertas y revisar la remediación disponible (14 min)

**Objetivo de la tarea:** Clasificar cada alerta del dispositivo con evidencia y contrastar la respuesta manual con la protección automatizada.

Paso 1. En **Centro de actividades > Historial**, filtrar por `XDR-WS01` y `XDR-WS02` y revisar las acciones automáticas de Defender Antivirus (por ejemplo, archivo puesto en cuarentena). Anotar cuáles fueron automáticas y cuáles manuales.

Paso 2. En `XDR-WS02`, seleccionar **⋯ > Ejecutar análisis antivirus > Completo** y escribir el comentario `XDR-LAB análisis bajo demanda`. Comprobar el estado de la acción en Action Center (puede tardar más que la práctica; registrar el estado observado).

Paso 3. Abrir cada alerta del incidente relacionada con los dispositivos y seleccionar **Administrar alerta**. Clasificar con la evidencia de la cronología: **Verdadero positivo** (con su determinación, por ejemplo *Actividad de varias fases*) para la actividad del caso, o **Informativa, actividad esperada > Prueba de seguridad** para la prueba de detección del sensor. Escribir en el comentario la evidencia que justifica la clasificación.

Paso 4. Completar en la bitácora la tabla **Alertas de dispositivo**: alerta, clasificación, determinación, evidencia y acción de remediación (automática, manual o pendiente).

> ✅ **Comprobación:** Todas las alertas de dispositivo están clasificadas con un comentario que cita la evidencia.

### Resultado esperado

Al finalizar la práctica deberás contar con:

- La cronología de `XDR-WS01` con al menos seis eventos sustentados.
- Las salidas de Live Response, del script de biblioteca y el paquete de investigación guardados en `C:\XdrCurso\P4`.
- La tarea `XdrLabUpdater` eliminada y `XDR-WS01` aislado.
- Las alertas de dispositivo clasificadas con evidencia y el análisis completo de `XDR-WS02` solicitado.

<!-- Agregar captura del resultado esperado: ../images/p04-resultado.png -->

## Resumen

Durante esta práctica:

- Construiste una cronología con KQL y Device Timeline relacionada con el correo y la identidad.
- Usaste Live Response con comandos básicos, avanzados y un script de biblioteca.
- Recopilaste el paquete de investigación y contuviste el equipo comprometido.
- Clasificaste alertas con evidencia y distinguiste la remediación automática de la manual.

**Continuidad del caso:** `XDR-WS01` queda aislado; en la Práctica 5 decidirás si se libera, según la comprobación final del caso.

## Solución de problemas frecuentes

| Síntoma | Causa probable | Solución |
|---|---|---|
| La sesión de Live Response no conecta | Live Response no está habilitado o el equipo está apagado | Comprobar **Configuración > Puntos de conexión > Características avanzadas > Live Response** y que el equipo esté encendido. |
| `run` indica que el script no está firmado | La ejecución de scripts sin firmar está deshabilitada | El instructor debe habilitar **Live Response unsigned script execution** (Setup Guide, sección 4). |
| El paquete de investigación tarda en generarse | El paquete se genera en el equipo y se carga en la nube | Continuar con la tarea siguiente y descargarlo después desde Action Center. |
| No se puede aislar el dispositivo | La cuenta no tiene el permiso de respuesta o el equipo ya está aislado | Revisar la página del dispositivo y los roles con el instructor. |

## Recursos opcionales y referencias

- [Escala de tiempo del dispositivo](https://learn.microsoft.com/es-es/defender-endpoint/device-timeline-event-flag)
- [Investigar entidades en dispositivos con Live Response](https://learn.microsoft.com/es-es/defender-endpoint/live-response)
- [Acciones de respuesta en dispositivos](https://learn.microsoft.com/es-es/defender-endpoint/respond-machine-alerts)
- [Centro de actividades](https://learn.microsoft.com/es-es/defender-xdr/m365d-action-center)
- [Clasificar alertas](https://learn.microsoft.com/es-es/defender-xdr/investigate-alerts)

---

[⬅ Anterior: Práctica 3](../Capitulo03/README.md) · [Inicio](../README.md) · [Siguiente: Práctica 5 ➡](../Capitulo05/README.md)
