# Setup Guide General

## Taller avanzado de investigación, protección y respuesta a amenazas con Microsoft Defender XDR

| Campo | Valor |
|---|---|
| Clave del curso | MS_DEF_XDR |
| Duración | 8 h (30 % teoría, 70 % práctica) |
| Modalidad | Taller virtual sobre servicios en la nube |
| Prácticas | 5 (36, 72, 84, 72 y 72 minutos) |
| Caso del taller | XDR-LAB · Caso Altavista (empresa ficticia Altavista Servicios Financieros) |

> Esta guía está dirigida al instructor y al equipo de soporte. Describe cómo preparar el tenant de pruebas y sembrar los datos del caso **antes** del curso. No incluye contraseñas ni claves: entrégalas a los participantes solo por el canal autorizado.

# Objetivo

Dejar preparado, por participante, un tenant de pruebas de Microsoft 365 E5 con las cuentas, los dispositivos, la campaña de correo, las excepciones, las cuentas en riesgo y el incidente **XDR-LAB · Caso Altavista** que se investigan en las cinco prácticas. El taller no incluye la configuración inicial de infraestructura: todo lo que se describe aquí lo realiza el instructor o soporte.

# Requisitos de Hardware

| Elemento | Requisito mínimo | Recomendado |
|---|---|---|
| Equipo del participante | 8 GB de RAM, procesador de 4 núcleos, 20 GB libres | 16 GB de RAM |
| Pantalla | 1 monitor de 1920 × 1080 | 2 monitores |
| Red | 10 Mbps estables, acceso a `*.microsoft.com`, `*.office.com`, `*.microsoftonline.com` | 25 Mbps |
| Dispositivos de laboratorio | 2 máquinas virtuales Windows 11 (2 vCPU, 4 GB de RAM) por tenant | 2 vCPU, 8 GB de RAM |

# Sistemas Operativos Compatibles

| Uso | Sistema operativo |
|---|---|
| Equipo del participante | Windows 10/11 (64 bits) o macOS reciente con PowerShell 7 |
| Dispositivos del caso `XDR-WS01` y `XDR-WS02` | Windows 11 Enterprise 23H2 o posterior (versión exacta por confirmar en el entorno), con Microsoft Defender Antivirus activo |

# Software Requerido

| Software | Versión | Uso |
|---|---|---|
| Microsoft Edge o Google Chrome | Versión actual | Acceso a los portales |
| PowerShell | 7.4 o posterior | Scripts de las prácticas 2, 3 y 5 |
| Módulo ExchangeOnlineManagement | 3.x | Revisión de reglas de flujo, directivas y reenvío |
| Módulo Microsoft.Graph | 2.x | Remediación por lote (Práctica 2) |
| Editor de texto (Visual Studio Code recomendado) | Versión actual | Bitácora e informe del caso |

```powershell
Install-Module ExchangeOnlineManagement -Scope CurrentUser
Install-Module Microsoft.Graph -Scope CurrentUser
```

# Herramientas y Dependencias

## Licencias, cuentas y permisos

| Elemento | Detalle |
|---|---|
| Tenant de pruebas | Uno por participante (recomendado) con Microsoft 365 E5; incluye Defender for Endpoint P2, Defender for Office 365 P2, Defender for Identity y Entra ID P2 |
| Tenant externo | Un tenant adicional del instructor, `[TENANT-EXT].onmicrosoft.com`, para enviar la campaña |
| Cuenta del participante | `analista.xdr`: Security Administrator, Conditional Access Administrator, Exchange Administrator y User Administrator |
| Cuentas de comprobación de roles | `operador.soc` (Security Operator) y `lector.soc` (Security Reader) |
| Usuarios del caso (con licencia E5 y buzón) | `ana.mora`, `bruno.diaz`, `carla.rios`, `diego.luna`, `elena.vega` |
| Cuenta de emergencia | `bg-admin` (Global Administrator), excluida de todas las directivas de acceso condicional |
| Grupos | `GRP-XDR-Lab-Usuarios` (los cinco usuarios) y `GRP-XDR-Lote-Riesgo` (ana, bruno, carla y diego) |
| Microsoft Sentinel / ISOC | Opcional. Solo si el tenant es elegible y la funcionalidad está habilitada; no se despliega Sentinel ni se crean áreas de trabajo en el taller |

# Instalación y Configuración

## 1. Tenant, usuarios y grupos

1. Crear las cuentas indicadas en la tabla anterior y asignar la licencia Microsoft 365 E5 a `analista.xdr` y a los cinco usuarios del caso.
2. Asignar los roles de Entra indicados a `analista.xdr`, `operador.soc` y `lector.soc`.
3. Crear los grupos de seguridad `GRP-XDR-Lab-Usuarios` y `GRP-XDR-Lote-Riesgo` con sus miembros.
4. Comprobar que no existe ninguna directiva de acceso condicional que bloquee a los usuarios del caso desde el país del curso.

## 2. Dispositivos de laboratorio

1. Crear dos máquinas virtuales Windows 11 llamadas `XDR-WS01` y `XDR-WS02`.
2. Incorporarlas a Defender for Endpoint con el script local de **Configuración > Puntos de conexión > Incorporación**.
3. Ejecutar en ambos equipos la prueba de detección oficial de la página de incorporación para validar el sensor (genera una alerta que en la Práctica 4 se clasifica como *Prueba de seguridad*).
4. Comprobar en **Activos > Dispositivos** que ambos equipos aparecen con estado **Activo** y estado del sensor **Correcto**.

## 3. Correo

1. Confirmar que los cinco usuarios del caso tienen buzón y que el tenant externo puede enviarles correo.
2. Mantener las directivas de seguridad preestablecidas **Estándar** asignadas a `GRP-XDR-Lab-Usuarios` (se revisan en la Práctica 3).

## 4. Configuración de Defender for Endpoint

En **Configuración > Puntos de conexión > Características avanzadas**, activar:

| Característica | Motivo |
|---|---|
| Live Response | Práctica 4 |
| Live Response para servidores | Opcional |
| Live Response unsigned script execution | Ejecutar `Get-XdrLabTriage.ps1` desde la biblioteca |
| Indicadores de red personalizados | Indicador de dominio de la Práctica 5 |
| Permitir o bloquear archivo | Opcional |

Activar además la **protección de red** en modo bloqueo en los dos equipos (por directiva de Intune o con `Set-MpPreference -EnableNetworkProtection Enabled`).

## 5. Consentimiento de Microsoft Graph PowerShell

Con una cuenta Global Administrator, ejecutar una vez por tenant y aceptar el consentimiento para la organización:

```powershell
Connect-MgGraph -Scopes "IdentityRiskyUser.ReadWrite.All","User.ReadWrite.All","User.RevokeSessions.All","GroupMember.Read.All"
```

# Configuración Base para los Laboratorios

## 6. Siembra del caso XDR-LAB · Caso Altavista

Realizar estos pasos **entre 24 y 48 horas antes del curso**: las detecciones de identidad, correo y dispositivo pueden tardar varias horas en aparecer y correlacionarse. Tiempo estimado de preparación: 3 a 4 horas por tenant.

**6.1 Excepciones de correo (antes de enviar la campaña).** En Exchange Online PowerShell del tenant del participante:

```powershell
New-TransportRule -Name "XDR-LAB Proveedor prioritario" -SenderDomainIs "[TENANT-EXT].onmicrosoft.com" -SetSCL -1
Set-HostedContentFilterPolicy -Identity Default -AllowedSenderDomains @{Add="[TENANT-EXT].onmicrosoft.com"}
```

**6.2 Regla de reenvío en el buzón de carla.rios.** El reenvío externo debe quedar intentado; la directiva saliente predeterminada puede bloquearlo, lo cual se analiza en las prácticas 3 y 5:

```powershell
New-InboxRule -Mailbox carla.rios@[TENANT].onmicrosoft.com -Name "Sincronizacion" -ForwardTo "[CUENTA-EXTERNA]"
```

**6.3 Campaña.** Desde `nomina@[TENANT-EXT].onmicrosoft.com`, enviar un mensaje a cada uno de los cinco usuarios del caso con el asunto `Actualización de nómina – acción requerida` y un enlace a una URL de laboratorio controlada por el instructor (`[URL-CAMPAÑA]`, dominio `[DOMINIO-URL]`), que no descargue contenido.

**6.4 Clic y actividad en dispositivos.** Iniciar sesión en `XDR-WS01` y abrir Outlook en la web como `ana.mora`; seleccionar el enlace de la campaña. En `XDR-WS01`, como administrador:

```powershell
New-Item -ItemType Directory -Path C:\XdrLab -Force | Out-Null
Set-Content -Path C:\XdrLab\update.ps1 -Value 'Add-Content -Path C:\XdrLab\update.log -Value (Get-Date -Format s)'
$accion = New-ScheduledTaskAction -Execute "powershell.exe" -Argument "-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File C:\XdrLab\update.ps1"
Register-ScheduledTask -TaskName "XdrLabUpdater" -Action $accion -Trigger (New-ScheduledTaskTrigger -AtLogOn) -Description "XDR-LAB artefacto de laboratorio"
```

Descargar en `XDR-WS01`, con el navegador, el archivo de prueba antimalware de [EICAR](https://www.eicar.org/download-anti-malware-testfile/) para que Defender Antivirus lo detecte y lo ponga en cuarentena.

**6.5 Cuentas en riesgo.** Siguiendo el procedimiento oficial de [simulación de detecciones de riesgo](https://learn.microsoft.com/es-es/entra/id-protection/howto-identity-protection-simulate-risk), iniciar sesión con el Navegador Tor como `ana.mora`, `bruno.diaz`, `diego.luna` y `elena.vega` (detección *Dirección IP anónima*). Después, en **Identity Protection > Usuarios en riesgo**, seleccionar **Confirmar usuario comprometido** para `ana.mora` y `carla.rios`. Si la red del instructor no permite Tor, usar solo **Confirmar usuario comprometido** para las cinco cuentas y registrarlo.

**6.6 Incidente.** Cuando las alertas aparezcan en el portal de Defender, vincular las alertas de correo, identidad y dispositivos a un solo incidente (**Vincular alerta a otro incidente**) y cambiar su nombre a `XDR-LAB · Caso Altavista` con la etiqueta `XDR-LAB`.

## Correcciones de coherencia

| Situación | Corrección |
|---|---|
| Defender agrupó las alertas en varios incidentes | Vincularlas al incidente del caso (paso 6.6) |
| No hay detección de riesgo tras usar Tor | Esperar hasta 1 hora o usar **Confirmar usuario comprometido** |
| Los mensajes de la campaña llegaron a correo no deseado | Revisar que la regla SCL -1 se creó antes del envío y reenviar la campaña |
| No hay eventos de clic | Repetir el clic desde Outlook en la web con Safe Links activo para el usuario |

# Servicios Externos Requeridos

| Servicio | Uso | Observación |
|---|---|---|
| Portal de Microsoft Defender | Todas las prácticas | `https://security.microsoft.com` |
| Centro de administración de Microsoft Entra | Práctica 2 y 5 | `https://entra.microsoft.com` |
| Exchange Online PowerShell | Prácticas 3 y 5 | Requiere rol Exchange Administrator |
| Tenant externo del instructor | Envío de la campaña | Dominio `[TENANT-EXT].onmicrosoft.com` |
| URL de laboratorio de la campaña | Clics y conexiones | Página estática sin descargas, controlada por el instructor |

# Validación del Entorno

| Comprobación | Resultado esperado |
|---|---|
| Incidente `XDR-LAB · Caso Altavista` | Existe, contiene alertas de correo, identidad y dispositivo |
| Identity Protection | Las cinco cuentas del caso aparecen en riesgo |
| Threat Explorer | La campaña aparece entregada en bandeja de entrada con invalidación por regla de transporte |
| `Get-InboxRule` de carla.rios | Muestra la regla `Sincronizacion` con reenvío externo |
| Dispositivos | `XDR-WS01` y `XDR-WS02` activos; tarea `XdrLabUpdater` presente en `XDR-WS01` |
| Live Response | Se abre una sesión en `XDR-WS01` |
| Roles | `analista.xdr` puede crear directivas de acceso condicional y ejecutar acciones de respuesta |

# Comandos de Verificación

```powershell
Connect-ExchangeOnline -UserPrincipalName analista.xdr@[TENANT].onmicrosoft.com
Get-TransportRule "XDR-LAB Proveedor prioritario" | Format-List Name, State, SetSCL
Get-InboxRule -Mailbox carla.rios@[TENANT].onmicrosoft.com | Format-List Name, ForwardTo
Connect-MgGraph -Scopes "IdentityRiskyUser.Read.All"
Get-MgRiskyUser -All | Format-Table UserPrincipalName, RiskLevel, RiskState
```

```kql
AlertEvidence
| where Timestamp > ago(3d)
| where DeviceName startswith "xdr-ws" or AccountUpn has_any ("ana.mora", "bruno.diaz", "carla.rios", "diego.luna", "elena.vega")
| summarize Alertas = dcount(AlertId) by ServiceSource
```

# Troubleshooting

| Problema | Causa probable | Solución |
|---|---|---|
| Live Response no conecta | Característica deshabilitada o equipo apagado | Activarla en Características avanzadas y encender el equipo |
| `run` rechaza el script | Scripts sin firmar deshabilitados | Activar **Live Response unsigned script execution** |
| `EntraIdSignInEvents` no existe | El tenant usa el nombre anterior | Usar `AADSignInEventsBeta` |
| `Connect-MgGraph` pide consentimiento al participante | Falta el consentimiento de la organización | Repetir el paso 5 con Global Administrator |
| La purga queda pendiente | Aprobación requerida | Aprobar en **Centro de actividades > Pendiente** |
| Cases o Automations no aparecen | Funcionalidad en vista previa no habilitada | Se documenta como no disponible; no afecta al resto del taller |

# Checklist Final

- [ ] Tenant con licencias E5 y las ocho cuentas creadas, con sus roles.
- [ ] Grupos `GRP-XDR-Lab-Usuarios` y `GRP-XDR-Lote-Riesgo` creados.
- [ ] `XDR-WS01` y `XDR-WS02` incorporados y activos.
- [ ] Live Response, scripts sin firmar e indicadores de red habilitados.
- [ ] Consentimiento de Microsoft Graph PowerShell otorgado.
- [ ] Excepciones de correo, regla de reenvío y campaña sembradas.
- [ ] Artefactos de `XDR-WS01` creados y archivo de prueba EICAR detectado.
- [ ] Cuentas en riesgo visibles en Identity Protection.
- [ ] Incidente `XDR-LAB · Caso Altavista` creado y etiquetado.
- [ ] Contraseñas entregadas por el canal autorizado.

# Resumen

Con esta preparación cada participante dispone de un caso completo y coherente en un tenant aislado: puede investigar, contener y remediar identidades, correo y dispositivos sin afectar ambientes productivos.

## Registro de validación

| Fecha | Tenant | Validó | Observaciones |
|---|---|---|---|
| | | | |

## Referencias oficiales

- [Microsoft Defender XDR](https://learn.microsoft.com/es-es/defender-xdr/microsoft-365-defender)
- [Incorporación de dispositivos a Defender for Endpoint](https://learn.microsoft.com/es-es/defender-endpoint/onboarding)
- [Live Response](https://learn.microsoft.com/es-es/defender-endpoint/live-response)
- [Simular detecciones de riesgo en Identity Protection](https://learn.microsoft.com/es-es/entra/id-protection/howto-identity-protection-simulate-risk)
- [Reglas de flujo de correo en Exchange Online](https://learn.microsoft.com/es-es/exchange/security-and-compliance/mail-flow-rules/mail-flow-rules)
- [Microsoft Sentinel en el portal de Defender](https://learn.microsoft.com/es-es/azure/sentinel/microsoft-sentinel-defender-portal)
