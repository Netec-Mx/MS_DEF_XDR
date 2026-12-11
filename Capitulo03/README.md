# Práctica 3. Corrección de excepciones e investigación y purga de la campaña del caso

**Módulo 3. Protección avanzada e investigación de amenazas en correo**

## Objetivo de la práctica:

Al finalizar la práctica, serás capaz de:

- Delimitar el alcance de la campaña con Threat Explorer y KQL y relacionarlo con identidades y dispositivos.
- Identificar y retirar las excepciones que omiten el filtrado de correo.
- Comprobar SPF, DKIM y DMARC, las directivas de protección por perfil y el control del reenvío automático externo.
- Purgar los mensajes de la campaña y verificar su estado posterior.

**Objetivo del temario:** Documentar la retirada de excepciones, comprobar autenticación y controles de protección y reenvío, delimitar la campaña con resultados de Threat Explorer y KQL y verificar el estado posterior de los mensajes purgados.

**Descripción:** La campaña *Actualización de nómina – acción requerida* llegó a las bandejas de entrada porque existen excepciones que omiten el filtrado: una regla de flujo de correo que asigna SCL -1 al dominio remitente y un dominio permitido en la directiva antispam. Además, el buzón de `carla.rios` reenvía correo a una cuenta externa. En esta práctica delimitarás la campaña con Threat Explorer y KQL, la relacionarás con las identidades de la Práctica 2, retirarás las excepciones, comprobarás SPF, DKIM y DMARC, revisarás la protección por perfil y el control del reenvío automático externo, y purgarás solo los mensajes seleccionados por evidencia.

## Objetivo Visual

Actividades de la práctica y su duración:

```mermaid
flowchart LR
    I(["Inicio"])
    I --> T1["Tarea 1<br/>Delimitar la campaña con Threat Explorer<br/>⏱️ 15 min"]
    T1 --> T2["Tarea 2<br/>Confirmar el alcance con KQL y relacionarlo con identidades y dispositivos<br/>⏱️ 12 min"]
    T2 --> T3["Tarea 3<br/>Retirar las excepciones que omiten el filtrado<br/>⏱️ 15 min"]
    T3 --> T4["Tarea 4<br/>Comprobar SPF, DKIM y DMARC<br/>⏱️ 10 min"]
    T4 --> T5["Tarea 5<br/>Revisar la protección por perfil y bloquear el reenvío automático externo<br/>⏱️ 14 min"]
    T5 --> T6["Tarea 6<br/>Purgar los mensajes de la campaña y verificar el estado posterior<br/>⏱️ 18 min"]
    T6 --> F(["Campaña purgada y excepciones retiradas"])
    classDef t fill:#e8f0fe,stroke:#1f4e79,color:#1f2a44
    classDef f fill:#fff4ce,stroke:#b08900,color:#1f2a44
    class T1,T2,T3,T4,T5,T6 t
    class F f
```

Decisiones operativas independientes en el correo del caso:

```mermaid
flowchart LR
    TE["Threat Explorer<br/>y KQL"] --> AL["Alcance de la campaña<br/>destinatarios, URL, clics"]
    AL --> ID["Relación con cuentas<br/>de la Práctica 2"]
    EX["Excepciones<br/>SCL -1 y dominio permitido"] --> RET["Retirada documentada"]
    AU["SPF, DKIM, DMARC"] --> RET
    PF["Protección por perfil<br/>y reenvío externo"] --> RET
    AL --> PU["Purga de mensajes<br/>seleccionados por evidencia"]
    PU --> VE["Verificación<br/>Action Center y KQL"]
    RET --> VE
    style PU fill:#fff4ce,stroke:#b08900
    style VE fill:#e8f0fe,stroke:#1f4e79
```

## Duración aproximada:

- 84 minutos.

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
| Threat Explorer | Portal de Defender > **Correo y colaboración > Explorador** |
| Asunto de la campaña | `Actualización de nómina – acción requerida` |
| Dominio remitente | `[TENANT-EXT].onmicrosoft.com` (tenant externo de laboratorio) |
| Excepciones sembradas | Regla de flujo `XDR-LAB Proveedor prioritario` y dominio permitido en la directiva antispam **Default** |
| Directiva de reenvío que crearás | `XDR-LAB-Reenvio-Externo-Off` |

> Sustituye `[TENANT]` por el nombre del tenant de pruebas que te asigne el instructor. Todos los usuarios, equipos, dominios y mensajes del caso son de laboratorio. No escribas contraseñas, claves ni tokens en la bitácora, en capturas ni en el chat del curso.

## Entorno de laboratorio

| Componente | Versión / licencia | Uso en la práctica | Fuente oficial |
|---|---|---|---|
| Microsoft Defender for Office 365 | Plan 2 | Threat Explorer, purga de mensajes y políticas de protección | https://learn.microsoft.com/es-es/defender-office-365/ |
| Microsoft Defender XDR (portal de Microsoft Defender) | Servicio en la nube (versión vigente) | Incidentes, Advanced Hunting, Action Center y respuesta coordinada | https://learn.microsoft.com/es-es/defender-xdr/microsoft-365-defender |
| KQL en Advanced Hunting | Esquema vigente de Advanced Hunting | Correlación de correo, identidades y dispositivos | https://learn.microsoft.com/es-es/defender-xdr/advanced-hunting-overview |
| Exchange Online PowerShell | Módulo ExchangeOnlineManagement 3.x | Revisión de reglas de flujo, directivas y reenvío | https://learn.microsoft.com/es-es/powershell/exchange/exchange-online-powershell |
| Microsoft 365 E5 | Licencia del tenant de pruebas | Licenciamiento de cuentas y servicios del taller | https://learn.microsoft.com/es-es/office365/servicedescriptions/microsoft-365-service-descriptions/microsoft-365-tenantlevel-services-licensing-guidance/microsoft-365-security-compliance-licensing-guidance |
| Microsoft Edge o Google Chrome | Versión actual | Acceso a los portales | https://www.microsoft.com/es-es/edge |

> Microsoft Defender XDR, Entra ID y Exchange Online son servicios en la nube que se actualizan continuamente: los nombres de menús y botones pueden variar ligeramente. Si una opción no aparece, regístralo en la bitácora como **no disponible en el tenant** y continúa con la alternativa indicada.

## Recursos

| Recurso | Descripción |
|---|---|
| [Revision-Correo.ps1](recursos/Revision-Correo.ps1) | Comandos de Exchange Online PowerShell para revisar y retirar excepciones y reenvíos. |
| [consultas_p3.kql](recursos/consultas_p3.kql) | Consultas de alcance, clics y estado posterior de la campaña. |
| [Bitacora_Caso_XDR.md](../Capitulo01/recursos/Bitacora_Caso_XDR.md) | Bitácora del caso (sección Práctica 3). |

## Instrucciones

### Tarea 1. Delimitar la campaña con Threat Explorer (15 min)

**Objetivo de la tarea:** Obtener destinatarios, ubicación de entrega, URL y excepciones aplicadas a los mensajes de la campaña.

Paso 1. En el portal de Defender, abrir **Correo y colaboración > Explorador**. Seleccionar la vista **Todo el correo electrónico** y un intervalo de 7 días.

Paso 2. Agregar el filtro **Asunto** con el valor `Actualización de nómina` y aplicar. Anotar el número de mensajes y destinatarios.

Paso 3. En la pestaña **Correo electrónico**, agregar las columnas **Ubicación de entrega más reciente**, **Acción de entrega** e **Invalidaciones del sistema/directiva** (overrides). Anotar qué excepción permitió la entrega.

Paso 4. Abrir un mensaje y revisar en el panel **Detalles** la sección **Autenticación** (SPF, DKIM, DMARC y autenticación compuesta) y la pestaña de **URL**. Anotar la URL de la campaña.

Paso 5. En la bitácora, completar **Alcance de la campaña**: mensajes, destinatarios, ubicación, excepción aplicada y URL.

> ✅ **Comprobación:** La bitácora registra el número de mensajes, destinatarios, la excepción que permitió la entrega y la URL.

### Tarea 2. Confirmar el alcance con KQL y relacionarlo con identidades y dispositivos (12 min)

**Objetivo de la tarea:** Validar con Advanced Hunting el mismo alcance y saber quién hizo clic y desde qué equipo.

Paso 1. En Búsqueda avanzada, ejecutar la consulta de alcance (archivo [consultas_p3.kql](recursos/consultas_p3.kql)). Sustituir `[TENANT-EXT]` por el valor de la tabla de ayuda:

```kql
// Práctica 3 · Alcance de la campaña (mensajes, autenticación y excepciones aplicadas)
let Asunto = "Actualización de nómina";
let DominioRemitente = "[TENANT-EXT].onmicrosoft.com";
EmailEvents
| where Timestamp > ago(7d)
| where Subject has Asunto or SenderFromDomain =~ DominioRemitente
| project Timestamp, NetworkMessageId, RecipientEmailAddress, SenderFromAddress, Subject,
          DeliveryAction, LatestDeliveryLocation, ThreatTypes, OrgLevelAction, OrgLevelPolicy,
          UserLevelAction, AuthenticationDetails
| order by Timestamp asc
```

Las columnas `OrgLevelAction` y `OrgLevelPolicy` muestran si una directiva de la organización permitió el mensaje.

Paso 2. Ejecutar la consulta de clics y conexiones a la URL de la campaña:

```kql
// Práctica 3 · URL de la campaña, clics y relación con identidades y dispositivos
let Asunto = "Actualización de nómina";
let Mensajes = EmailEvents
    | where Timestamp > ago(7d) and Subject has Asunto
    | project NetworkMessageId, RecipientEmailAddress;
let Urls = EmailUrlInfo
    | where NetworkMessageId in ((Mensajes | project NetworkMessageId))
    | distinct Url, UrlDomain;
let Dominios = toscalar(Urls | summarize make_set(UrlDomain));
union
 (UrlClickEvents | where Timestamp > ago(7d) and Url in ((Urls | project Url))
    | project Timestamp, Fuente = "Clic (Safe Links)", Cuenta = AccountUpn, Detalle = strcat(ActionType, " · ", Url)),
 (DeviceNetworkEvents | where Timestamp > ago(7d) and RemoteUrl has_any (Dominios)
    | project Timestamp, Fuente = "Conexión desde dispositivo", Cuenta = InitiatingProcessAccountName, Detalle = strcat(DeviceName, " · ", RemoteUrl))
| order by Timestamp asc
```

Paso 3. Comparar los destinatarios y las cuentas que hicieron clic con las cuentas del lote de la Práctica 2. Anotar en la bitácora qué cuentas aparecen en ambas superficies y qué equipo (XDR-WS01 o XDR-WS02) se conectó a la URL.

Paso 4. Guardar el resultado de la consulta de alcance como evidencia: seleccionar **Exportar** y conservar el archivo en `C:\XdrCurso`.

> ✅ **Comprobación:** Los resultados de KQL coinciden con Threat Explorer y la bitácora relaciona destinatarios, clics y equipos.

### Tarea 3. Retirar las excepciones que omiten el filtrado (15 min)

**Objetivo de la tarea:** Eliminar de forma documentada la regla SCL -1 y el dominio permitido, sin modificar otras reglas de la organización.

Paso 1. Descargar [Revision-Correo.ps1](recursos/Revision-Correo.ps1) a `C:\XdrCurso` y abrirlo. Ejecutar los comandos bloque por bloque, no el archivo completo.

Paso 2. Conectarse a Exchange Online y localizar las excepciones (bloque 1 del script):

```powershell
Connect-ExchangeOnline -UserPrincipalName analista.xdr@[TENANT].onmicrosoft.com
Get-TransportRule | Where-Object { $_.SetSCL -eq -1 } |
    Format-Table Name, State, Priority, SenderDomainIs, SetSCL
Get-HostedContentFilterPolicy | Format-List Name, AllowedSenderDomains, AllowedSenders
```

Paso 3. Registrar en la bitácora el estado **antes** del cambio: nombre de la regla, dominios permitidos y directiva afectada. Confirmar que solo `XDR-LAB Proveedor prioritario` y el dominio `[TENANT-EXT].onmicrosoft.com` pertenecen al caso.

Paso 4. Retirar las dos excepciones del caso (bloque 2 del script):

```powershell
Disable-TransportRule -Identity "XDR-LAB Proveedor prioritario" -Confirm:$false
Remove-TransportRule -Identity "XDR-LAB Proveedor prioritario" -Confirm:$false
Set-HostedContentFilterPolicy -Identity Default -AllowedSenderDomains @{Remove="[TENANT-EXT].onmicrosoft.com"}
```

Paso 5. Volver a ejecutar los comandos `Get-` del bloque 1 y registrar el estado **después** del cambio.

Paso 6. En el portal de Defender, abrir **Correo y colaboración > Directivas y reglas > Directivas de amenazas > Listas de permitidos y bloqueados del inquilino** y comprobar que no existen entradas **Permitir** para el dominio o la URL de la campaña. Si existen, registrarlas y eliminarlas.

> ✅ **Comprobación:** Los comandos Get- ya no devuelven la regla SCL -1 ni el dominio permitido del caso.

### Tarea 4. Comprobar SPF, DKIM y DMARC (10 min)

**Objetivo de la tarea:** Distinguir el resultado de autenticación del remitente de la campaña y la configuración del dominio propio.

Paso 1. Comprobar los registros DNS del dominio remitente y del dominio propio del tenant:

```powershell
Resolve-DnsName -Type TXT [TENANT-EXT].onmicrosoft.com
Resolve-DnsName -Type TXT _dmarc.[TENANT].onmicrosoft.com
Get-DkimSigningConfig | Format-Table Domain, Enabled, Status
```

Si `_dmarc` no devuelve registro, anótalo como **pendiente**: el registro DMARC del dominio `onmicrosoft.com` se agrega desde el centro de administración de Microsoft 365 y su creación la decide el instructor.

Paso 2. En Threat Explorer, revisar de nuevo la sección **Autenticación** de un mensaje de la campaña. Anotar el resultado de SPF, DKIM, DMARC y autenticación compuesta.

Paso 3. Escribir en la bitácora la conclusión: una autenticación correcta solo confirma que el mensaje proviene del dominio declarado; **no** demuestra que sea legítimo. Justificar por qué la campaña requiere purga aunque el remitente se autentique.

> ✅ **Comprobación:** La bitácora tiene el resultado de SPF, DKIM y DMARC del remitente y del dominio propio, y la conclusión sobre su alcance.

### Tarea 5. Revisar la protección por perfil y bloquear el reenvío automático externo (14 min)

**Objetivo de la tarea:** Comprobar qué directivas protegen a los usuarios del caso y bloquear el reenvío externo para el grupo de laboratorio.

Paso 1. En el portal de Defender, abrir **Directivas de amenazas > Directivas de seguridad preestablecidas** y anotar a qué usuarios o grupos se aplican las protecciones **Estándar** y **Estricta**. Abrir **Analizador de configuración** y registrar las recomendaciones para los usuarios del lote.

Paso 2. Revisar las reglas de bandeja de entrada de `carla.rios` y la directiva de correo no deseado saliente (bloque 3 del script):

```powershell
Get-InboxRule -Mailbox carla.rios@[TENANT].onmicrosoft.com |
    Format-List Name, Enabled, ForwardTo, RedirectTo, ForwardAsAttachmentTo
Get-HostedOutboundSpamFilterPolicy | Format-Table Name, AutoForwardingMode
```

Paso 3. Registrar la regla de reenvío como evidencia y eliminarla. Después crear una directiva saliente que bloquee el reenvío automático externo solo para el grupo del lote (bloque 4 del script):

```powershell
Remove-InboxRule -Mailbox carla.rios@[TENANT].onmicrosoft.com -Identity "Sincronizacion" -Confirm:$false
New-HostedOutboundSpamFilterPolicy -Name "XDR-LAB-Reenvio-Externo-Off" -AutoForwardingMode Off
New-HostedOutboundSpamFilterRule -Name "XDR-LAB-Reenvio-Externo-Off" `
    -HostedOutboundSpamFilterPolicy "XDR-LAB-Reenvio-Externo-Off" `
    -FromMemberOf "GRP-XDR-Lote-Riesgo" -Priority 0
```

Paso 4. Ejecutar `Get-HostedOutboundSpamFilterRule | Format-Table Name, State, Priority, FromMemberOf` y confirmar que la regla está habilitada. Registrar en la bitácora el estado antes y después.

> ✅ **Comprobación:** La regla de bandeja de entrada de carla.rios ya no existe y la directiva XDR-LAB-Reenvio-Externo-Off está habilitada para el lote.

### Tarea 6. Purgar los mensajes de la campaña y verificar el estado posterior (18 min)

**Objetivo de la tarea:** Eliminar solo los mensajes seleccionados por evidencia y comprobar el resultado.

Paso 1. En Threat Explorer, aplicar el filtro de asunto y el de dominio remitente `[TENANT-EXT].onmicrosoft.com`. Comprobar que el número de mensajes coincide con el resultado de KQL de la Tarea 2.

Paso 2. Seleccionar todos los mensajes del resultado, elegir **Realizar acción** (Take action) > **Mover o eliminar** > **Eliminación temporal** (Soft delete). En la justificación escribir `XDR-LAB Caso Altavista - campaña nómina`. Revisar el resumen y enviar.

Paso 3. Abrir **Centro de actividades** (Action center) > **Historial** y comprobar que la acción aparece como **Completada**. Anotar el identificador de la acción.

Paso 4. Esperar 3 a 5 minutos y ejecutar la consulta de estado posterior:

```kql
// Práctica 3 · Estado posterior de los mensajes purgados
let Asunto = "Actualización de nómina";
let Ids = EmailEvents | where Timestamp > ago(7d) and Subject has Asunto | project NetworkMessageId;
EmailPostDeliveryEvents
| where Timestamp > ago(7d)
| where NetworkMessageId in (Ids)
| project Timestamp, RecipientEmailAddress, Action, ActionType, ActionTrigger, ActionResult, DeliveryLocation
| order by Timestamp desc
```

Paso 5. En Threat Explorer, actualizar la vista y comprobar que la **Ubicación de entrega más reciente** de los mensajes ya no es **Bandeja de entrada**.

Paso 6. Completar en la bitácora la tabla **Correo · estado posterior**: excepción retirada, reenvío bloqueado, mensajes purgados, mensajes que no se pudieron purgar y motivo.

> ✅ **Comprobación:** Action Center muestra la purga como completada y KQL confirma el nuevo estado de cada mensaje.

### Resultado esperado

Al finalizar la práctica deberás contar con:

- La regla `XDR-LAB Proveedor prioritario` y el dominio permitido retirados, con su estado antes y después en la bitácora.
- El resultado de SPF, DKIM y DMARC documentado para el remitente y el dominio propio.
- La regla de reenvío de `carla.rios` eliminada y la directiva `XDR-LAB-Reenvio-Externo-Off` habilitada.
- Los mensajes de la campaña purgados con eliminación temporal y verificados en Action Center y KQL.

<!-- Agregar captura del resultado esperado: ../images/p03-resultado.png -->

## Resumen

Durante esta práctica:

- Delimitaste la campaña con Threat Explorer y KQL y la relacionaste con identidades y dispositivos.
- Retiraste las excepciones que omitían el filtrado sin modificar otras reglas.
- Comprobaste la autenticación, la protección por perfil y el reenvío automático externo.
- Purgaste solo los mensajes seleccionados por evidencia y verificaste su estado posterior.

**Continuidad del caso:** el equipo que se conectó a la URL de la campaña es el punto de partida de la investigación de dispositivos de la Práctica 4.

## Solución de problemas frecuentes

| Síntoma | Causa probable | Solución |
|---|---|---|
| Threat Explorer no muestra la columna de invalidaciones | La vista no incluye esa columna | Seleccionar **Personalizar columnas** y agregar **Invalidaciones del sistema** y **Invalidaciones de directiva**. |
| `Remove-TransportRule` devuelve un error de permisos | La cuenta no tiene el rol Exchange Administrator | Comprobar los roles con el instructor; no usar otra cuenta. |
| La acción de purga queda en Pendiente | Las acciones de correo requieren aprobación o se procesan por lotes | Revisar **Centro de actividades > Pendiente**; si requiere aprobación, aprobarla con `analista.xdr`. |
| `EmailPostDeliveryEvents` no devuelve filas | La tabla se actualiza con retraso | Esperar 5 minutos más y repetir la consulta. |
| `New-HostedOutboundSpamFilterRule` falla porque ya existe | La práctica se repitió | Usar `Get-HostedOutboundSpamFilterRule` y, si existe, comprobar que está habilitada. |

## Recursos opcionales y referencias

- [Threat Explorer y detecciones en tiempo real](https://learn.microsoft.com/es-es/defender-office-365/threat-explorer-real-time-detections-about)
- [Corregir correos malintencionados entregados](https://learn.microsoft.com/es-es/defender-office-365/remediate-malicious-email-delivered-office-365)
- [Configurar el reenvío externo en Microsoft 365](https://learn.microsoft.com/es-es/defender-office-365/outbound-spam-policies-external-email-forwarding)
- [Autenticación de correo electrónico en Microsoft 365](https://learn.microsoft.com/es-es/defender-office-365/email-authentication-about)
- [Directivas de seguridad preestablecidas](https://learn.microsoft.com/es-es/defender-office-365/preset-security-policies)
- [Tabla EmailEvents de Advanced Hunting](https://learn.microsoft.com/es-es/defender-xdr/advanced-hunting-emailevents-table)

---

[⬅ Anterior: Práctica 2](../Capitulo02/README.md) · [Inicio](../README.md) · [Siguiente: Práctica 4 ➡](../Capitulo04/README.md)
