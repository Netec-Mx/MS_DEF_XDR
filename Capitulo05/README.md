# Práctica 5. Investigación, contención y remediación integral guiada del mismo caso

**Módulo 5. Remediación y respuesta integrada con Defender XDR**

## Objetivo de la práctica:

Al finalizar la práctica, serás capaz de:

- Consolidar las relaciones entre identidades, correo y dispositivos del incidente.
- Investigar los asuntos pendientes del caso con Advanced Hunting.
- Coordinar las decisiones de contención y remediación pendientes.
- Verificar los resultados por superficie sin confundir acciones realizadas con resolución comprobada.

**Objetivo del temario:** Demostrar una respuesta integral trazable que reutilice las evidencias y configuraciones anteriores y diferencie remediación comprobada de acciones o resultados pendientes.

**Descripción:** Con la orientación del instructor, consolidarás los resultados de las prácticas 1 a 4, investigarás los asuntos pendientes, coordinarás las acciones de contención y remediación que falten y comprobarás el estado posterior por superficie: identidad, correo y dispositivo. El objetivo no es cerrar el incidente a cualquier costo, sino sostener con evidencia qué resultados se consiguieron y qué limitaciones siguen abiertas.

## Objetivo Visual

Actividades de la práctica y su duración:

```mermaid
flowchart LR
    I(["Inicio"])
    I --> T1["Tarea 1<br/>Consolidar las evidencias del caso<br/>⏱️ 12 min"]
    T1 --> T2["Tarea 2<br/>Investigar los asuntos pendientes<br/>⏱️ 15 min"]
    T2 --> T3["Tarea 3<br/>Coordinar la contención y remediación pendientes<br/>⏱️ 15 min"]
    T3 --> T4["Tarea 4<br/>Verificar el estado posterior por superficie<br/>⏱️ 18 min"]
    T4 --> T5["Tarea 5<br/>Cerrar o mantener el incidente y entregar el informe<br/>⏱️ 12 min"]
    T5 --> F(["Informe final con estado comprobado y pendientes"])
    classDef t fill:#e8f0fe,stroke:#1f4e79,color:#1f2a44
    classDef f fill:#fff4ce,stroke:#b08900,color:#1f2a44
    class T1,T2,T3,T4,T5 t
    class F f
```

Respuesta integral del caso:

```mermaid
flowchart LR
    B["Bitácora<br/>prácticas 1 a 4"] --> C["Consolidación<br/>identidad, correo, dispositivo"]
    C --> P["Asuntos pendientes<br/>Advanced Hunting"]
    P --> D["Decisiones de contención<br/>y remediación"]
    D --> V1["Identidad<br/>riesgo, CA, sesiones"]
    D --> V2["Correo<br/>purga, excepciones, reenvío"]
    D --> V3["Dispositivo<br/>tarea, análisis, aislamiento"]
    V1 --> I["Informe final<br/>comprobado y pendiente"]
    V2 --> I
    V3 --> I
    style D fill:#fff4ce,stroke:#b08900
    style I fill:#e8f0fe,stroke:#1f4e79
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
| Hora de activación de CA01 | La registrada en la bitácora en la Práctica 2 |
| Indicador que crearás | Dominio de la URL de la campaña (acción **Bloquear**) |
| Plantilla del informe | [Informe_Final_Caso.md](recursos/Informe_Final_Caso.md) |

> Sustituye `[TENANT]` por el nombre del tenant de pruebas que te asigne el instructor. Todos los usuarios, equipos, dominios y mensajes del caso son de laboratorio. No escribas contraseñas, claves ni tokens en la bitácora, en capturas ni en el chat del curso.

## Entorno de laboratorio

| Componente | Versión / licencia | Uso en la práctica | Fuente oficial |
|---|---|---|---|
| Microsoft Defender XDR (portal de Microsoft Defender) | Servicio en la nube (versión vigente) | Incidentes, Advanced Hunting, Action Center y respuesta coordinada | https://learn.microsoft.com/es-es/defender-xdr/microsoft-365-defender |
| Microsoft Defender for Endpoint | Plan 2 | Device Timeline, Live Response, paquete de investigación, aislamiento | https://learn.microsoft.com/es-es/defender-endpoint/ |
| Microsoft Defender for Office 365 | Plan 2 | Threat Explorer, purga de mensajes y políticas de protección | https://learn.microsoft.com/es-es/defender-office-365/ |
| Microsoft Entra ID P2 | Identity Protection y acceso condicional | Usuarios en riesgo y directivas basadas en riesgo | https://learn.microsoft.com/es-es/entra/id-protection/ |
| KQL en Advanced Hunting | Esquema vigente de Advanced Hunting | Correlación de correo, identidades y dispositivos | https://learn.microsoft.com/es-es/defender-xdr/advanced-hunting-overview |
| Microsoft 365 E5 | Licencia del tenant de pruebas | Licenciamiento de cuentas y servicios del taller | https://learn.microsoft.com/es-es/office365/servicedescriptions/microsoft-365-service-descriptions/microsoft-365-tenantlevel-services-licensing-guidance/microsoft-365-security-compliance-licensing-guidance |
| Microsoft Edge o Google Chrome | Versión actual | Acceso a los portales | https://www.microsoft.com/es-es/edge |

> Microsoft Defender XDR, Entra ID y Exchange Online son servicios en la nube que se actualizan continuamente: los nombres de menús y botones pueden variar ligeramente. Si una opción no aparece, regístralo en la bitácora como **no disponible en el tenant** y continúa con la alternativa indicada.

## Recursos

| Recurso | Descripción |
|---|---|
| [Informe_Final_Caso.md](recursos/Informe_Final_Caso.md) | Plantilla del informe final por superficie. |
| [consultas_p5.kql](recursos/consultas_p5.kql) | Consulta de comprobación posterior por superficie. |
| [Bitacora_Caso_XDR.md](../Capitulo01/recursos/Bitacora_Caso_XDR.md) | Bitácora del caso con los resultados de las prácticas 1 a 4. |

## Instrucciones

### Tarea 1. Consolidar las evidencias del caso (12 min)

**Objetivo de la tarea:** Tener en una sola vista las relaciones entre identidades, correo y dispositivos y la lista de asuntos pendientes.

Paso 1. Abrir la bitácora y la plantilla [Informe_Final_Caso.md](recursos/Informe_Final_Caso.md). Copiar a la plantilla, por superficie, las acciones ejecutadas en las prácticas 2, 3 y 4.

Paso 2. Abrir el incidente `XDR-LAB · Caso Altavista` y revisar la pestaña **Evidencia y respuesta**: comprobar que cada entidad tiene un estado de corrección (por ejemplo, *Corregido*, *Pendiente* o *Sin acción*).

Paso 3. Completar en el informe la tabla **Relaciones del caso**: para cada cuenta del lote, el mensaje que recibió, si hizo clic, el equipo que usa y las alertas asociadas.

Paso 4. Listar en el informe los **asuntos pendientes** (al menos tres). Ejemplos: si `XDR-WS02` también se conectó a la URL, si el reenvío de `carla.rios` envió mensajes antes de eliminarse, si `XDR-LAB-CA02` sigue en Report-only.

> ✅ **Comprobación:** El informe contiene las relaciones del caso y al menos tres asuntos pendientes.

### Tarea 2. Investigar los asuntos pendientes (15 min)

**Objetivo de la tarea:** Responder con evidencia cada asunto pendiente.

Paso 1. Comprobar si otros dispositivos o usuarios contactaron la URL de la campaña después de la purga (sustituir `[DOMINIO-URL]` por el dominio de la URL registrado en la Práctica 3):

```kql
union UrlClickEvents, DeviceNetworkEvents
| where Timestamp > ago(7d)
| where Url has "[DOMINIO-URL]" or RemoteUrl has "[DOMINIO-URL]"
| project Timestamp, AccountUpn, DeviceName, ActionType, Url, RemoteUrl
| order by Timestamp desc
```

Paso 2. Comprobar en Exchange Online si se reenviaron mensajes de `carla.rios` al exterior antes de eliminar la regla:

```powershell
Get-MessageTraceV2 -SenderAddress carla.rios@[TENANT].onmicrosoft.com -StartDate (Get-Date).AddDays(-7) -EndDate (Get-Date) |
    Where-Object { $_.RecipientAddress -notlike "*@[TENANT].onmicrosoft.com" } |
    Format-Table Received, RecipientAddress, Subject, Status
```

Si `Get-MessageTraceV2` no está disponible, usar el **Seguimiento de mensajes** del Centro de administración de Exchange.

Paso 3. En Entra, revisar **Registros de inicio de sesión** de las cuentas del lote desde la hora de activación de `XDR-LAB-CA01`. Anotar si hubo intentos bloqueados o desafíos de MFA.

Paso 4. Registrar en el informe la respuesta y la evidencia de cada asunto pendiente.

> ✅ **Comprobación:** Cada asunto pendiente tiene una respuesta y una evidencia en el informe.

### Tarea 3. Coordinar la contención y remediación pendientes (15 min)

**Objetivo de la tarea:** Ejecutar las acciones que faltan, con el visto bueno del instructor.

Paso 1. Presentar al instructor la lista de acciones propuestas, ordenadas por superficie, y esperar su visto bueno antes de ejecutarlas.

Paso 2. Correo: en **Directivas de amenazas > Listas de permitidos y bloqueados del inquilino**, crear una entrada **Bloquear** para el dominio remitente `[TENANT-EXT].onmicrosoft.com` y otra para la URL de la campaña, con una caducidad de 30 días y la nota `XDR-LAB Caso Altavista`.

Paso 3. Dispositivo: en **Configuración > Puntos de conexión > Indicadores > Direcciones URL o dominios**, crear un indicador para `[DOMINIO-URL]` con acción **Bloquear ejecución**, título `XDR-LAB campaña nómina` y ámbito **Todos los dispositivos** (o el grupo de laboratorio indicado por el instructor).

Paso 4. Dispositivo: si el análisis completo de `XDR-WS02` terminó sin amenazas y la tarea `XdrLabUpdater` ya no existe en `XDR-WS01`, seleccionar en `XDR-WS01` **Liberar del aislamiento** con el comentario `XDR-LAB liberación tras verificación`. Si alguna condición no se cumple, **mantener el aislamiento** y registrarlo como pendiente.

Paso 5. Identidad: si el instructor confirma el cambio de contraseña de `ana.mora`, volver a habilitar la cuenta en Entra (**Usuarios > ana.mora > Editar propiedades > Cuenta habilitada**). Si no, mantenerla bloqueada.

> ✅ **Comprobación:** Las acciones aprobadas aparecen en Action Center o en la configuración correspondiente y las no ejecutadas están justificadas.

### Tarea 4. Verificar el estado posterior por superficie (18 min)

**Objetivo de la tarea:** Comprobar con evidencia el resultado efectivo de cada acción.

Paso 1. Ejecutar la consulta de comprobación posterior (archivo [consultas_p5.kql](recursos/consultas_p5.kql)). Ajustar `Corte` a la hora en que terminaste la Tarea 3:

```kql
// Práctica 5 · Comprobación posterior por superficie (ejecutar tras la remediación)
let Usuarios = dynamic(["ana.mora", "bruno.diaz", "carla.rios", "diego.luna"]);
let Corte = ago(2h);   // ajusta al momento en que terminaste la contención
union
 (EntraIdSignInEvents | where Timestamp > Corte and AccountUpn has_any (Usuarios)
    | summarize Valor = strcat(count(), " inicios; fallidos: ", countif(ErrorCode != 0)) by Objeto = AccountUpn
    | extend Superficie = "Identidad"),
 (EmailEvents | where Timestamp > Corte and Subject has "Actualización de nómina"
    | summarize Valor = strcat(count(), " mensajes nuevos de la campaña") by Objeto = SenderFromAddress
    | extend Superficie = "Correo"),
 (DeviceEvents | where Timestamp > Corte and DeviceName startswith "xdr-ws"
    | where ActionType in ("ScheduledTaskCreated", "AntivirusDetection")
    | summarize Valor = strcat(count(), " eventos: ", strcat_array(make_set(ActionType), ", ")) by Objeto = DeviceName
    | extend Superficie = "Dispositivo")
| project Superficie, Objeto, Valor
```

Paso 2. Identidad: en **Identity Protection > Usuarios en riesgo**, anotar el estado final de cada cuenta del lote. En **Acceso condicional**, confirmar el estado de `XDR-LAB-CA01` y `XDR-LAB-CA02`.

Paso 3. Correo: volver a ejecutar en Exchange Online `Get-TransportRule | Where-Object { $_.SetSCL -eq -1 }` y `Get-InboxRule -Mailbox carla.rios@[TENANT].onmicrosoft.com`, y confirmar en Threat Explorer que no hay mensajes nuevos de la campaña en bandejas de entrada.

Paso 4. Dispositivo: confirmar en la página de cada equipo el estado de aislamiento, el resultado del análisis completo y que no hay alertas activas nuevas.

Paso 5. Completar en el informe la tabla **Estado posterior por superficie** con tres columnas distintas: **Acción ejecutada**, **Resultado comprobado** (con su evidencia) y **Pendiente o limitación**. No marcar como comprobado nada que solo se haya ejecutado.

> ✅ **Comprobación:** La tabla de estado posterior distingue para cada superficie lo ejecutado, lo comprobado y lo pendiente.

### Tarea 5. Cerrar o mantener el incidente y entregar el informe (12 min)

**Objetivo de la tarea:** Decidir el estado final del incidente de forma trazable.

Paso 1. Con la tabla de estado posterior, decidir con el instructor si el incidente puede resolverse. Criterio: solo se resuelve si las tres superficies tienen resultado comprobado y no quedan pendientes críticos.

Paso 2. Si se resuelve: en **Administrar incidente**, cambiar el estado a **Resuelto**, elegir la clasificación **Verdadero positivo** con la determinación que corresponda y escribir un comentario con el resumen del informe.

Paso 3. Si no se resuelve: mantener el estado **En curso**, agregar la etiqueta `Pendiente-Verificacion` y escribir en el comentario los pendientes y su responsable.

Paso 4. Si en la Práctica 1 creaste un caso en **Cases**, actualizar su estado con el mismo criterio.

Paso 5. Guardar el informe final y la bitácora en `C:\XdrCurso` y entregarlos al instructor por el canal indicado.

> ✅ **Comprobación:** El incidente tiene un estado final coherente con el informe y el informe está entregado.

### Resultado esperado

Al finalizar la práctica deberás contar con:

- El informe final con las relaciones del caso, los asuntos pendientes investigados y el estado posterior por superficie.
- Las entradas de bloqueo del dominio y la URL de la campaña y el indicador de dominio en Defender for Endpoint.
- `XDR-WS01` liberado o mantenido en aislamiento con su justificación.
- El incidente `XDR-LAB · Caso Altavista` resuelto o en curso, con un comentario que refleja lo comprobado y lo pendiente.

<!-- Agregar captura del resultado esperado: ../images/p05-resultado.png -->

## Resumen

Durante esta práctica:

- Consolidaste las evidencias de identidad, correo y dispositivo del mismo caso.
- Investigaste los asuntos pendientes con Advanced Hunting y Exchange Online.
- Coordinaste las acciones de contención y remediación con aprobación del instructor.
- Diferenciaste las acciones ejecutadas de los resultados comprobados y documentaste las limitaciones.

**Continuidad del caso:** con esta práctica se cierra el caso del taller. Conserva la bitácora y el informe como referencia para tus propios procedimientos de respuesta.

## Solución de problemas frecuentes

| Síntoma | Causa probable | Solución |
|---|---|---|
| No se puede crear la entrada Bloquear en la lista de inquilino | La entrada ya existe o falta el rol | Buscar la entrada existente y ampliar su caducidad; comprobar el rol Security Administrator. |
| El indicador de URL no se aplica | Falta habilitar **Indicadores de red personalizados** y la protección de red | El instructor debe revisar **Características avanzadas** (Setup Guide, sección 4). |
| `Get-MessageTraceV2` no existe | Versión anterior del módulo ExchangeOnlineManagement | Actualizar con `Update-Module ExchangeOnlineManagement` o usar el seguimiento de mensajes del portal. |
| No se puede liberar el aislamiento | Otra acción está en curso en el equipo | Esperar a que termine en Action Center y volver a intentarlo. |

## Recursos opcionales y referencias

- [Respuesta a incidentes en Microsoft Defender XDR](https://learn.microsoft.com/es-es/defender-xdr/incidents-overview)
- [Lista de permitidos y bloqueados del inquilino](https://learn.microsoft.com/es-es/defender-office-365/tenant-allow-block-list-about)
- [Indicadores de dirección URL y dominio](https://learn.microsoft.com/es-es/defender-endpoint/indicator-ip-domain)
- [Seguimiento de mensajes en Exchange Online](https://learn.microsoft.com/es-es/exchange/monitoring/trace-an-email-message/message-trace-modern-eac)
- [Resolver incidentes](https://learn.microsoft.com/es-es/defender-xdr/manage-incidents#resolve-an-incident)

---

[⬅ Anterior: Práctica 4](../Capitulo04/README.md) · [Inicio](../README.md)
