# Práctica 3. Investigación y remediación de la campaña de correo

## Objetivo

Delimitar la campaña de correo con Threat Explorer y KQL. Revisar la autenticación y las excepciones de filtrado. Comprobar el reenvío externo y purgar únicamente los mensajes respaldados por evidencia.

## Duración estimada

84 minutos.

## Requisitos previos

- Buzones activos para las cinco cuentas del caso.
- Microsoft Defender for Office 365 Plan 2 y licencias asignadas.
- Cuenta `analista.xdr@[TENANT].onmicrosoft.com` con permisos de lectura y remediación de correo.
- Exchange Administrator o permisos separados para reglas de flujo y reenvío.
- Campaña enviada al dominio de laboratorio por el instructor.
- Asunto `Actualización de nómina - acción requerida` (usa guion corto, igual que en el setup).
- Dirección aprobada para el buzón externo de pruebas.
- Evidencias de las prácticas 1 y 2 registradas en la bitácora.

> No asumas que una excepción, una entrega o una purga existen. Microsoft debe mostrar evidencia real antes de retirar o comprobar cada elemento.

## Escenario

La campaña puede haber llegado a algunos buzones y generado clics. Debes determinar el alcance real, revisar la autenticación del remitente y retirar únicamente las excepciones creadas para el caso.

## Actividades

### Actividad 1. Delimitar la campaña con Threat Explorer

#### Paso a paso

1. Abre [Threat Explorer](https://security.microsoft.com/threatexplorerv3).
2. Selecciona la vista **Todo el correo electrónico**.
3. Configura un intervalo que cubra el envío preparado por el instructor.
4. Filtra por el asunto `Actualización de nómina`.
5. Filtra también por el dominio remitente `[TENANT-EXT].onmicrosoft.com`.
6. Registra:
   - Número de mensajes.
   - Destinatarios.
   - Ubicación de entrega más reciente.
   - Acción de entrega.
   - URL encontrada.
7. Abre un mensaje y revisa los resultados de SPF, DKIM y DMARC.
8. Guarda los datos en la sección **Alcance de la campaña** de la bitácora.

**Verificación:** la bitácora contiene destinatarios, ubicación y URL solo según los resultados observados.

### Actividad 2. Confirmar el alcance con KQL

#### Paso a paso

1. Abre [Búsqueda avanzada](https://security.microsoft.com/v2/advanced-hunting).
2. Ejecuta la consulta de alcance guardada en [consultas_p3.kql](recursos/consultas_p3.kql).

```kql
let Asunto = "Actualización de nómina";
let DominioRemitente = "[TENANT-EXT].onmicrosoft.com";
EmailEvents
| where Timestamp > ago(14d)
| where Subject has Asunto
    or SenderFromDomain =~ DominioRemitente
| project
    Timestamp,
    NetworkMessageId,
    RecipientEmailAddress,
    SenderFromAddress,
    Subject,
    DeliveryAction,
    LatestDeliveryLocation,
    ThreatTypes,
    OrgLevelAction,
    OrgLevelPolicy,
    UserLevelAction,
    AuthenticationDetails
| order by Timestamp asc
```

3. Ejecuta la consulta de clics y conexiones incluida en el mismo archivo.
4. Sustituye `[TENANT-EXT]` solo por el dominio real proporcionado por el instructor.
5. Compara los resultados con Threat Explorer.
6. Relaciona las cuentas que hicieron clic con Ana, Bruno, Carla y Diego.
7. Si la URL no aparece en la telemetría, escríbelo como no observado.

**Verificación:** Threat Explorer y KQL ofrecen el mismo resultado o la diferencia está explicada por retención, permisos o tiempo.

### Actividad 3. Revisar y retirar excepciones

#### Paso a paso

1. Conecta [Exchange Online PowerShell](https://learn.microsoft.com/es-es/powershell/exchange/connect-to-exchange-online-powershell):

```powershell
Connect-ExchangeOnline -UserPrincipalName "analista.xdr@[TENANT].onmicrosoft.com"
Get-ConnectionInformation
```

2. Revisa las reglas de flujo y las listas de permitidos:

```powershell
Get-TransportRule |
    Where-Object { $_.SetSCL -eq -1 } |
    Format-Table Name, State, Priority, SenderDomainIs, SetSCL

Get-HostedContentFilterPolicy |
    Format-List Name, AllowedSenderDomains, AllowedSenders
```

3. Registra el estado antes del cambio.
4. Retira la regla `XDR-LAB Proveedor prioritario` solo si existe:

```powershell
Disable-TransportRule -Identity "XDR-LAB Proveedor prioritario" -Confirm:$false
Remove-TransportRule -Identity "XDR-LAB Proveedor prioritario" -Confirm:$false
```

5. Retira el dominio externo solo si aparece como permitido en la directiva **Default**:

```powershell
Set-HostedContentFilterPolicy -Identity Default `
    -AllowedSenderDomains @{Remove="[TENANT-EXT].onmicrosoft.com"}
```

6. No elimines reglas o dominios que pertenezcan a terceros.
7. Vuelve a ejecutar los comandos `Get-`.
8. Registra el estado después del cambio.
9. Abre [Permitir o bloquear dominios y URL](https://security.microsoft.com/tenantAllowBlockList) y revisa si existe una entrada creada para el caso.
10. No elimines una entrada que no puedas confirmar como parte del laboratorio.

**Verificación:** el estado antes y después está registrado. Los elementos ausentes se marcan como no configurados.

### Actividad 4. Comprobar autenticación de correo

#### Paso a paso

1. Consulta el dominio remitente y el dominio propio del tenant:

```powershell
Resolve-DnsName -Type TXT "[TENANT-EXT].onmicrosoft.com"
Resolve-DnsName -Type TXT "_dmarc.[TENANT].onmicrosoft.com"
Get-DkimSigningConfig | Format-Table Domain, Enabled, Status
```

2. Compara estos resultados con los valores mostrados en Threat Explorer.
3. Registra SPF, DKIM y DMARC por separado.
4. Si un registro no existe, escríbelo como pendiente.
5. Concluye si la autenticación confirma el origen declarado.
6. No uses una autenticación correcta como prueba de que el mensaje sea legítimo.

**Verificación:** la bitácora contiene el resultado de autenticación y una conclusión basada en el alcance real.

### Actividad 5. Revisar el reenvío externo

#### Paso a paso

1. Revisa las reglas de bandeja de Carla:

```powershell
Get-InboxRule -Mailbox "carla.rios@[TENANT].onmicrosoft.com" |
    Format-List Name, Enabled, ForwardTo, RedirectTo, ForwardAsAttachmentTo
```

2. Revisa las políticas de reenvío saliente:

```powershell
Get-HostedOutboundSpamFilterPolicy |
    Format-Table Name, AutoForwardingMode
```

3. Si existe la regla `Sincronizacion`, confirma que su destino pertenece al buzón externo aprobado.
4. Elimina la regla solo si fue creada para este laboratorio:

```powershell
Remove-InboxRule -Mailbox "carla.rios@[TENANT].onmicrosoft.com" `
    -Identity "Sincronizacion" -Confirm:$false
```

5. Crea una política que bloquee el reenvío automático externo solo si el instructor aprobó la configuración.
6. Usa la versión limitada por remitentes aprobada en la guía de preparación. No uses un grupo de Entra si Exchange no puede resolverlo.
7. Verifica la política y la regla:

```powershell
Get-HostedOutboundSpamFilterPolicy -Identity "XDR-LAB-Reenvio-Externo-Off" |
    Format-List Name, AutoForwardingMode

Get-HostedOutboundSpamFilterRule |
    Where-Object { $_.Name -eq "XDR-LAB-Reenvio-Externo-Off" } |
    Format-List Name, State, Priority, From, FromMemberOf
```

**Verificación:** la regla de Carla no existe y la política muestra `AutoForwardingMode` en `Off`, o la limitación está registrada.

### Actividad 6. Purgar los mensajes confirmados

#### Paso a paso

1. Confirma en Threat Explorer que el asunto y el dominio corresponden a la campaña.
2. Selecciona solo los mensajes identificados como parte del caso.
3. Elige **Acciones > Mover o eliminar**.
4. Selecciona **Eliminación temporal**.
5. Escribe `XDR-LAB Caso Altavista – campaña nómina` como justificación.
6. Comprueba el resumen antes de enviar la acción.
7. Abre [Centro de actividades](https://security.microsoft.com/action-center) y revisa **Historial** y **Pendiente**.
8. Espera el intervalo indicado por el portal.
9. Ejecuta la consulta de estado posterior guardada en [consultas_p3.kql](recursos/consultas_p3.kql).
10. Actualiza Threat Explorer y verifica si la ubicación cambió.
11. Registra el identificador de acción, los mensajes purgados y los pendientes.

**Verificación:** cada mensaje tiene un estado comprobado o una razón verificable de pendiente.

## Resultado esperado

Al finalizar la práctica deberás contar con:

- El alcance confirmado de la campaña.
- Los resultados de SPF, DKIM y DMARC documentados.
- Las excepciones retiradas solo si existían.
- La regla de reenvío de Carla eliminada o mantenida según el estado observado.
- La política de bloqueo externo verificada.
- Los mensajes purgados comprobados en Threat Explorer, Action Center o KQL.

## Continuidad del caso

Conserva en la bitácora:

- Destinatarios y URL de la campaña.
- Identificadores de mensajes.
- Identificador de la acción de purga.
- Estado de las excepciones.
- Estado del reenvío externo.
- Equipo que se conectó a la URL.

La Práctica 4 utiliza el equipo que obtuvo evidencia real de acceso a la URL.

## Referencias

- [Threat Explorer y detecciones en tiempo real](https://learn.microsoft.com/es-es/defender-office-365/threat-explorer-real-time-detections-about)
- [Corregir correos malintencionados entregados](https://learn.microsoft.com/es-es/defender-office-365/remediate-malicious-email-delivered-office-365)
- [Autenticación de correo electrónico](https://learn.microsoft.com/es-es/defender-office-365/email-authentication-about)
- [Configurar reenvío externo](https://learn.microsoft.com/es-es/defender-office-365/outbound-spam-protection-about)
- [Permitir o bloquear correo no deseado](https://learn.microsoft.com/es-es/defender-office-365/tenant-allow-block-list-about)
- [PowerShell de Exchange Online](https://learn.microsoft.com/es-es/powershell/exchange/connect-to-exchange-online-powershell)

---

[Anterior: Práctica 2](../Capitulo02/README.md) · [Inicio](../README.md) · [Siguiente: Práctica 4](../Capitulo04/README.md)
