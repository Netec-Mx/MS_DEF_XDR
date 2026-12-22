# Práctica 2. Investigación de cuentas en riesgo y control de acceso

## Objetivo

Investigar las cuentas del caso y validar directivas de acceso condicional basadas en riesgo. Activar una directiva solo para el grupo de laboratorio. Remediar únicamente las cuentas incluidas en el lote aprobado.

## Duración estimada

72 minutos.

## Requisitos previos

- Microsoft Entra ID P2 y Microsoft 365 E5 asignados al tenant de laboratorio.
- Cuenta `analista.xdr@[TENANT].onmicrosoft.com` con Security Administrator y Conditional Access Administrator.
- Cuenta `operador.soc@[TENANT].onmicrosoft.com` con Security Operator.
- Cuenta `lector.soc@[TENANT].onmicrosoft.com` con Security Reader.
- Grupo `GRP-XDR-Lote-Riesgo` con Ana, Bruno, Carla y Diego.
- Elena Vega fuera del grupo `GRP-XDR-Lote-Riesgo`.
- Cuentas `bg-admin@[TENANT].onmicrosoft.com` y `bg-admin-02@[TENANT].onmicrosoft.com` excluidas de las directivas de laboratorio.
- Permisos delegados de Microsoft Graph aprobados para la remediación.
- Resultados de la Práctica 1 registrados en la bitácora.

> Realiza las acciones solo en cuentas y recursos del tenant de laboratorio. Las señales de riesgo no están garantizadas. No afirmes que una cuenta está comprometida solo por pertenecer al caso.

## Escenario

La campaña del caso pudo afectar cuentas de Altavista. Debes distinguir una detección automática de una confirmación manual. Después validarás controles de acceso basados en riesgo y remediarás solo el lote aprobado.

## Actividades

### Actividad 1. Revisar el riesgo de las cuentas

#### Paso a paso

1. Abre [Usuarios en riesgo](https://entra.microsoft.com/#view/Microsoft_AAD_IAM/IdentityProtectionMenuBlade/~/RiskyUsers).
2. Abre [Detecciones de riesgo](https://entra.microsoft.com/#view/Microsoft_AAD_IAM/IdentityProtectionMenuBlade/~/RiskDetections).
3. Filtra por las cinco cuentas del caso.
4. Para cada cuenta, registra:
   - Nivel de riesgo.
   - Tipo de detección.
   - Estado.
   - Hora.
   - Si fue confirmada manualmente por un administrador.
5. Registra como **Sin señal** si una cuenta no aparece. No la marques como arriesgada sin evidencia.
6. En la bitácora, relaciona cada cuenta con el correo recibido y el dispositivo asignado.

**Verificación:** las cinco cuentas tienen un estado: en riesgo, confirmada, remediada, descartada o sin señal.

### Actividad 2. Correlacionar las señales con KQL

#### Paso a paso

1. Abre [Búsqueda avanzada](https://security.microsoft.com/v2/advanced-hunting).
2. Ejecuta la consulta de inicios de sesión guardada en [consultas_p2.kql](recursos/consultas_p2.kql):
3. Antes de ejecutar la consulta, sustituye `[TENANT]` por el dominio inicial del tenant.

```kql
let Usuarios = dynamic([
    "ana.mora@[TENANT].onmicrosoft.com",
    "bruno.diaz@[TENANT].onmicrosoft.com",
    "carla.rios@[TENANT].onmicrosoft.com",
    "diego.luna@[TENANT].onmicrosoft.com",
    "elena.vega@[TENANT].onmicrosoft.com"
]);
EntraIdSignInEvents
| where Timestamp > ago(14d)
| where AccountUpn in~ (Usuarios)
| summarize
    Inicios = count(),
    Fallidos = countif(ErrorCode != 0),
    RiesgoDuranteInicio = make_set(RiskLevelDuringSignIn),
    IPs = make_set(IPAddress, 10),
    Paises = make_set(Country),
    EstadoAccesoCondicional = make_set(ConditionalAccessStatus)
    by AccountUpn
| order by Fallidos desc
```

4. Si `EntraIdSignInEvents` no existe en el esquema del tenant, abre el panel **Esquema** y utiliza únicamente una tabla disponible que represente los mismos datos.
5. Si Defender for Identity está conectado, ejecuta la consulta de identidad incluida en [consultas_p2.kql](recursos/consultas_p2.kql).
6. Si la tabla no devuelve datos, registra que Defender for Identity no está disponible o que no recibió telemetría.

**Verificación:** la bitácora diferencia las señales de Entra ID Protection de las señales de Defender for Identity.

### Actividad 3. Crear las directivas en modo solo informe

#### Paso a paso

1. Abre [Directivas de acceso condicional](https://entra.microsoft.com/#view/Microsoft_AAD_ConditionalAccess/ConditionalAccessBlade/~/Policies).
2. Selecciona **Nueva directiva**.
3. Asigna el nombre `XDR-LAB-CA01-Riesgo-Usuario-Alto`.
4. En **Usuarios o identidades de carga de trabajo**:
   - Incluye `GRP-XDR-Lote-Riesgo`.
   - Excluye `bg-admin@[TENANT].onmicrosoft.com` y `bg-admin-02@[TENANT].onmicrosoft.com`.
5. En **Recursos de destino**, selecciona **Todos los recursos**.
6. En **Condiciones > Riesgo de usuario**, marca **Alto**.
7. En **Controles de acceso > Conceder**, selecciona **Requerir corrección del riesgo**.
8. Deja la opción **Habilitar directiva** en **Solo informe**.
9. Crea la directiva.
10. Crea `XDR-LAB-CA02-Riesgo-Inicio-Medio-Alto` con:
    - El mismo usuario incluido y la misma exclusión.
    - Riesgo de inicio de sesión: **Medio** y **Alto**.
    - Conceder acceso con autenticación multifactor.
    - Modo **Solo informe**.

Microsoft aplica automáticamente controles asociados a **Requerir corrección del riesgo**. No agregues MFA, cambio de contraseña o frecuencia de inicio de sesión como controles separados salvo que el instructor indique una prueba específica.

**Verificación:** las dos directivas aparecen en **Solo informe** y afectan solo al grupo del lote.

### Actividad 4. Validar las directivas

#### Paso a paso

1. En [Directivas de acceso condicional](https://entra.microsoft.com/#view/Microsoft_AAD_ConditionalAccess/ConditionalAccessBlade/~/Policies), abre **What If**.
2. Evalúa Ana Mora con riesgo de usuario **Alto**.
3. Comprueba si `XDR-LAB-CA01-Riesgo-Usuario-Alto` aparece en las directivas que se aplicarían.
4. Repite la evaluación con Elena Vega y con ambas cuentas de emergencia: `bg-admin@[TENANT].onmicrosoft.com` y `bg-admin-02@[TENANT].onmicrosoft.com`.
5. Confirma que ninguna directiva de laboratorio se aplica a Elena o a las cuentas de emergencia.
6. Abre [Registros de inicio de sesión](https://entra.microsoft.com/#view/Microsoft_AAD_IAM/ActiveDirectoryMenuBlade/~/SignIns).
7. Revisa los resultados **Solo informe** de una cuenta del lote.
8. Registra el resultado esperado y el observado en la bitácora.

**Verificación:** What If confirma que Ana está dentro del ámbito y Elena y ambas cuentas de emergencia están excluidas.

### Actividad 5. Activar la política de riesgo de usuario

#### Paso a paso

1. Abre `XDR-LAB-CA01-Riesgo-Usuario-Alto`.
2. Cambia **Habilitar directiva** a **Activado**.
3. Conserva `XDR-LAB-CA02-Riesgo-Inicio-Medio-Alto` en **Solo informe**.
4. Guarda la hora exacta de activación en la bitácora.
5. Comprueba con el instructor que Ana tiene un método MFA válido.
6. Desde una ventana privada, prueba el inicio de sesión de Ana en [Mi cuenta](https://myaccount.microsoft.com).
7. Revisa el resultado en [Registros de inicio de sesión](https://entra.microsoft.com/#view/Microsoft_AAD_IAM/ActiveDirectoryMenuBlade/~/SignIns).
8. En **Acceso condicional**, confirma si la directiva se aplicó y qué resultado produjo.
9. No completes cambios de contraseña ni cierres sesiones reales fuera del laboratorio.

**Verificación:** la hora de activación está registrada y el resultado de Ana distingue éxito, desafío, bloqueo o no aplicación.

### Actividad 6. Remediar el lote aprobado

#### Paso a paso

1. Revisa [Lote_Cuentas_Riesgo.csv](recursos/Lote_Cuentas_Riesgo.csv).
2. El CSV es una plantilla, no un registro de detecciones: las decisiones están en `Pendiente` y la evidencia/aprobación en `NO`. Completa cada fila solo después de comprobar la evidencia real y obtener aprobación individual del instructor. En `Motivo`, cita la fuente y hora/ID de la evidencia. No asignes acciones a una cuenta sin señal.
3. Descarga [Remediar-Lote.ps1](recursos/Remediar-Lote.ps1) a una carpeta local controlada por el instructor.
4. Revisa el script antes de ejecutarlo.
5. Conecta PowerShell 7 a Microsoft Graph con los permisos aprobados:

```powershell
Connect-MgGraph -Scopes `
    "IdentityRiskyUser.ReadWrite.All", `
    "User.ReadWrite.All", `
    "User.RevokeSessions.All", `
    "GroupMember.Read.All" `
    -NoWelcome
```

6. Ejecuta primero el modo de simulación:

```powershell
Set-Location C:\XdrCurso
.\Remediar-Lote.ps1 -RutaCsv .\Lote_Cuentas_Riesgo.csv -Simular
```

7. Revisa `Resultado_Lote.csv`. Las filas pendientes o sin evidencia confirmada y aprobación individual deben aparecer como omitidas.
8. Reconfirma el tenant, el grupo y cada decisión con el instructor. El script no modifica cuentas si falta el parámetro `-Aplicar`.
9. Ejecuta la remediación real solo si la simulación fue correcta y se aprobó cada fila:

```powershell
.\Remediar-Lote.ps1 -RutaCsv .\Lote_Cuentas_Riesgo.csv -Aplicar
```

10. Comprueba cada cuenta individualmente en [Usuarios en riesgo](https://entra.microsoft.com/#view/Microsoft_AAD_IAM/IdentityProtectionMenuBlade/~/RiskyUsers).
11. Para Ana, restablece la contraseña solo si el instructor aprobó esta acción.
12. Confirma que Elena Vega no fue modificada.
13. Descarga o guarda el archivo `Resultado_Lote.csv` como evidencia.
14. Desconecta Microsoft Graph:

```powershell
Disconnect-MgGraph
```

**Verificación:** cada cuenta tiene un estado posterior comprobado; las cuentas sin señal no recibieron acciones y Elena no fue modificada.

### Actividad 7. Revisar la contención por rol

#### Paso a paso

1. Abre una ventana privada.
2. Inicia sesión como `operador.soc@[TENANT].onmicrosoft.com`.
3. Abre [Usuarios en riesgo](https://entra.microsoft.com/#view/Microsoft_AAD_IAM/IdentityProtectionMenuBlade/~/RiskyUsers).
4. Selecciona Diego Luna y revisa si aparecen opciones para descartar riesgo o confirmar compromiso.
5. Abre [Usuarios](https://entra.microsoft.com/#view/Microsoft_AAD_UsersAndTenants/UserManagementMenuBlade/~/AllUsers) y revisa las opciones de Bruno.
6. No ejecutes cambios con la cuenta operativa.
7. Repite la revisión con `lector.soc@[TENANT].onmicrosoft.com`.
8. Completa la tabla de acciones por rol en la bitácora.

**Verificación:** la tabla diferencia permitida, no permitida, no visible y no probada.

## Resultado esperado

Al finalizar la práctica deberás contar con:

- Las dos directivas creadas y limitadas al lote aprobado.
- `XDR-LAB-CA01-Riesgo-Usuario-Alto` activada o mantenida en solo informe según el resultado aprobado.
- `XDR-LAB-CA02-Riesgo-Inicio-Medio-Alto` validada y conservada en solo informe.
- El estado posterior comprobado de Ana, Bruno, Carla y Diego.
- Elena Vega sin cambios.
- Una tabla de permisos observada para Security Administrator, Security Operator y Security Reader.

## Continuidad del caso

Conserva en la bitácora:

- La hora exacta de activación de `XDR-LAB-CA01-Riesgo-Usuario-Alto`.
- El resultado de cada cuenta remediada.
- Las sesiones revocadas.
- La acción de restablecimiento de contraseña, si fue aprobada.
- El estado de Elena Vega.
- La evidencia de Report-only y las limitaciones por rol.

En la Práctica 3, revisa el buzón y las reglas de Carla. En la Práctica 5, utiliza la hora de activación y los estados posteriores como evidencia.

## Referencias

- [Cómo simular riesgo en Entra ID Protection](https://learn.microsoft.com/es-es/entra/id-protection/howto-identity-protection-simulate-risk)
- [Configurar directivas de riesgo](https://learn.microsoft.com/es-es/entra/id-protection/howto-identity-protection-configure-risk-policies)
- [What If de acceso condicional](https://learn.microsoft.com/es-es/entra/identity/conditional-access/what-if-tool)
- [Usuarios y detecciones de riesgo](https://learn.microsoft.com/es-es/entra/id-protection/overview-identity-protection)
- [Confirmar usuarios comprometidos con Microsoft Graph](https://learn.microsoft.com/es-es/graph/api/riskyuser-confirmcompromised)
- [Instalación de Microsoft Graph PowerShell](https://learn.microsoft.com/es-es/powershell/microsoftgraph/installation)

---

[Anterior: Práctica 1](../Capitulo01/README.md) · [Inicio](../README.md) · [Siguiente: Práctica 3](../Capitulo03/README.md)
