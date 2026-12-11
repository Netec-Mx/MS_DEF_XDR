# Práctica 2. Investigación de cuentas en riesgo y control de acceso del mismo caso

**Módulo 2. Protección de identidades y cuentas en riesgo**

## Objetivo de la práctica:

Al finalizar la práctica, serás capaz de:

- Relacionar las señales de identidad con las evidencias de correo y dispositivo del incidente.
- Crear directivas de acceso condicional basadas en riesgo y validarlas en modo Report-only.
- Activar de forma controlada una directiva limitada al grupo de laboratorio.
- Remediar un lote de cuentas en riesgo y documentar las acciones permitidas según el rol administrativo.

**Objetivo del temario:** Validar y activar de forma controlada políticas basadas en riesgo y documentar, para cada cuenta del lote, la remediación y contención ejecutadas, su resultado posterior y cualquier limitación por rol.

**Descripción:** La investigación continúa con las cuentas en riesgo identificadas en la Práctica 1. Relacionarás las señales de identidad con las evidencias acumuladas, crearás dos directivas de acceso condicional basadas en riesgo en modo **Report-only** (solo informe), validarás su efecto, activarás una de ellas únicamente para el grupo de laboratorio y remediarás un lote de cuatro cuentas. Por último, comprobarás qué acciones de contención puede ejecutar cada rol administrativo. La cuenta `elena.vega` está en riesgo pero **fuera del lote**: no debe recibir ninguna acción.

## Objetivo Visual

Actividades de la práctica y su duración:

```mermaid
flowchart LR
    I(["Inicio"])
    I --> T1["Tarea 1<br/>Relacionar las señales de identidad con el incidente<br/>⏱️ 12 min"]
    T1 --> T2["Tarea 2<br/>Crear directivas basadas en riesgo en Report-only<br/>⏱️ 15 min"]
    T2 --> T3["Tarea 3<br/>Validar el resultado en Report-only<br/>⏱️ 12 min"]
    T3 --> T4["Tarea 4<br/>Activar la directiva de forma controlada<br/>⏱️ 10 min"]
    T4 --> T5["Tarea 5<br/>Remediar el lote de cuentas en riesgo<br/>⏱️ 15 min"]
    T5 --> T6["Tarea 6<br/>Comprobar la contención según los roles administrativos<br/>⏱️ 8 min"]
    T6 --> F(["Lote remediado y directivas validadas"])
    classDef t fill:#e8f0fe,stroke:#1f4e79,color:#1f2a44
    classDef f fill:#fff4ce,stroke:#b08900,color:#1f2a44
    class T1,T2,T3,T4,T5,T6 t
    class F f
```

Flujo de decisión para las cuentas del lote:

```mermaid
flowchart TD
    S["Señales de identidad<br/>usuarios e inicios de sesión en riesgo"] --> E["Correlación con<br/>correo y dispositivos"]
    E --> RO["Directivas en Report-only<br/>riesgo de usuario y de inicio"]
    RO --> V{"¿El resultado afecta solo<br/>al grupo de laboratorio?"}
    V -- "No" --> AJ["Ajustar asignación<br/>y exclusiones"] --> RO
    V -- "Sí" --> ON["Activación controlada<br/>GRP-XDR-Lote-Riesgo"]
    ON --> LOT["Remediación del lote<br/>ana, bruno, carla, diego"]
    LOT --> ROL["Contención según rol<br/>Security Operator y Security Reader"]
    ROL --> DOC["Bitácora: acción, resultado<br/>y limitación por cuenta"]
    style ON fill:#fff4ce,stroke:#b08900
    style DOC fill:#e8f0fe,stroke:#1f4e79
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
| Grupo del lote | `GRP-XDR-Lote-Riesgo` (ana.mora, bruno.diaz, carla.rios, diego.luna) |
| Cuenta de emergencia excluida | `bg-admin@[TENANT].onmicrosoft.com` (no modificar) |
| Directivas que crearás | `XDR-LAB-CA01-Riesgo-Usuario-Alto` y `XDR-LAB-CA02-Riesgo-Inicio-Medio` |
| Permisos de Graph | `IdentityRiskyUser.ReadWrite.All`, `User.ReadWrite.All`, `User.RevokeSessions.All` |

> Sustituye `[TENANT]` por el nombre del tenant de pruebas que te asigne el instructor. Todos los usuarios, equipos, dominios y mensajes del caso son de laboratorio. No escribas contraseñas, claves ni tokens en la bitácora, en capturas ni en el chat del curso.

## Entorno de laboratorio

| Componente | Versión / licencia | Uso en la práctica | Fuente oficial |
|---|---|---|---|
| Microsoft Entra ID P2 | Identity Protection y acceso condicional | Usuarios en riesgo y directivas basadas en riesgo | https://learn.microsoft.com/es-es/entra/id-protection/ |
| Microsoft Defender XDR (portal de Microsoft Defender) | Servicio en la nube (versión vigente) | Incidentes, Advanced Hunting, Action Center y respuesta coordinada | https://learn.microsoft.com/es-es/defender-xdr/microsoft-365-defender |
| Microsoft Defender for Identity | Servicio en la nube (sensor si existe AD DS) | Señales de identidad del incidente | https://learn.microsoft.com/es-es/defender-for-identity/ |
| KQL en Advanced Hunting | Esquema vigente de Advanced Hunting | Correlación de correo, identidades y dispositivos | https://learn.microsoft.com/es-es/defender-xdr/advanced-hunting-overview |
| Microsoft Graph PowerShell | Módulo Microsoft.Graph 2.x | Remediación por lote de cuentas de laboratorio | https://learn.microsoft.com/es-es/powershell/microsoftgraph/overview |
| Microsoft 365 E5 | Licencia del tenant de pruebas | Licenciamiento de cuentas y servicios del taller | https://learn.microsoft.com/es-es/office365/servicedescriptions/microsoft-365-service-descriptions/microsoft-365-tenantlevel-services-licensing-guidance/microsoft-365-security-compliance-licensing-guidance |
| Microsoft Edge o Google Chrome | Versión actual | Acceso a los portales | https://www.microsoft.com/es-es/edge |

> Microsoft Defender XDR, Entra ID y Exchange Online son servicios en la nube que se actualizan continuamente: los nombres de menús y botones pueden variar ligeramente. Si una opción no aparece, regístralo en la bitácora como **no disponible en el tenant** y continúa con la alternativa indicada.

## Recursos

| Recurso | Descripción |
|---|---|
| [Lote_Cuentas_Riesgo.csv](recursos/Lote_Cuentas_Riesgo.csv) | Lote de cuentas y decisión prevista para cada una. |
| [Remediar-Lote.ps1](recursos/Remediar-Lote.ps1) | Script de Microsoft Graph PowerShell para revocar sesiones y gestionar el riesgo del lote. |
| [consultas_p2.kql](recursos/consultas_p2.kql) | Consultas de inicios de sesión y señales de identidad. |
| [Bitacora_Caso_XDR.md](../Capitulo01/recursos/Bitacora_Caso_XDR.md) | Bitácora del caso (sección Práctica 2). |

## Instrucciones

### Tarea 1. Relacionar las señales de identidad con el incidente (12 min)

**Objetivo de la tarea:** Confirmar, con evidencias, el nivel de riesgo y la relación de cada cuenta con el caso.

Paso 1. En el [centro de administración de Microsoft Entra](https://entra.microsoft.com), abrir **Protección > Identity Protection > Usuarios en riesgo**. Filtrar por estado **En riesgo** y anotar el nivel de riesgo de las cinco cuentas del caso.

Paso 2. Abrir **Detecciones de riesgo** e identificar el tipo de detección de cada cuenta (por ejemplo, *Dirección IP anónima* o *Microsoft Entra threat intelligence*) y si fue confirmada por un administrador.

Paso 3. En Búsqueda avanzada del portal de Defender, ejecutar la consulta de inicios de sesión (archivo [consultas_p2.kql](recursos/consultas_p2.kql)):

```kql
// Práctica 2 · Inicios de sesión de las cuentas del caso
// Si la tabla EntraIdSignInEvents no existe en tu tenant, sustitúyela por AADSignInEventsBeta.
let Usuarios = dynamic(["ana.mora", "bruno.diaz", "carla.rios", "diego.luna", "elena.vega"]);
EntraIdSignInEvents
| where Timestamp > ago(7d)
| where AccountUpn has_any (Usuarios)
| summarize Inicios = count(), Fallidos = countif(ErrorCode != 0),
            RiesgoDuranteInicio = make_set(RiskLevelDuringSignIn), IPs = make_set(IPAddress, 10),
            Paises = make_set(Country), EstadoAccesoCondicional = make_set(ConditionalAccessStatus)
    by AccountUpn
| order by Fallidos desc
```

Paso 4. Si el tenant tiene Defender for Identity conectado, ejecutar también:

```kql
// Práctica 2 · Señales de identidad de Defender for Identity (si hay sensor o integración)
let Usuarios = dynamic(["ana.mora", "bruno.diaz", "carla.rios", "diego.luna", "elena.vega"]);
IdentityLogonEvents
| where Timestamp > ago(7d)
| where AccountUpn has_any (Usuarios)
| summarize Eventos = count(), Acciones = make_set(ActionType), Aplicaciones = make_set(Application, 10),
            IPs = make_set(IPAddress, 10) by AccountUpn
| order by Eventos desc
```

Si la tabla no devuelve datos, registrar en la bitácora que la señal de Defender for Identity **no está disponible** en el entorno.

Paso 5. En la bitácora, completar la tabla **Cuentas del caso**: cuenta, nivel de riesgo, tipo de detección, relación con correo (¿recibió la campaña?) y con dispositivo (¿usa XDR-WS01 o XDR-WS02?).

> ✅ **Comprobación:** Las cinco cuentas están en la bitácora con su nivel de riesgo, detección y relación con correo y dispositivo.

### Tarea 2. Crear directivas basadas en riesgo en Report-only (15 min)

**Objetivo de la tarea:** Tener dos directivas de acceso condicional en modo Report-only, limitadas al grupo del lote.

Paso 1. En Entra, abrir **Protección > Acceso condicional > Directivas** y seleccionar **Nueva directiva**.

Paso 2. Nombre: `XDR-LAB-CA01-Riesgo-Usuario-Alto`. En **Usuarios > Incluir**, seleccionar **Seleccionar usuarios y grupos > Usuarios y grupos** y elegir `GRP-XDR-Lote-Riesgo`. En **Excluir**, agregar `bg-admin`.

Paso 3. En **Recursos de destino**, seleccionar **Todos los recursos** (antes *Todas las aplicaciones en la nube*). En **Condiciones > Riesgo de usuario**, configurar **Sí** y marcar solo **Alto**.

Paso 4. En **Conceder**, seleccionar **Conceder acceso**, marcar **Requerir autenticación multifactor** y **Requerir cambio de contraseña**, y elegir **Requerir todos los controles seleccionados**. En **Sesión > Frecuencia de inicio de sesión**, elegir **Cada vez**.

Paso 5. En **Habilitar directiva**, seleccionar **Solo informe** (Report-only) y **Crear**.

Paso 6. Crear una segunda directiva `XDR-LAB-CA02-Riesgo-Inicio-Medio` con la misma asignación y exclusión, **Condiciones > Riesgo de inicio de sesión** en **Alto** y **Medio**, control **Requerir autenticación multifactor**, frecuencia **Cada vez** y estado **Solo informe**.

> ✅ **Comprobación:** Las dos directivas aparecen en la lista con estado Solo informe y asignadas solo a GRP-XDR-Lote-Riesgo.

### Tarea 3. Validar el resultado en Report-only (12 min)

**Objetivo de la tarea:** Comprobar a quién afectarían las directivas antes de activarlas.

Paso 1. En **Acceso condicional > Directivas**, seleccionar **What If**. Usuario: `ana.mora`; riesgo de usuario: **Alto**. Seleccionar **What If** y comprobar que `XDR-LAB-CA01` aparece en **Directivas que se aplicarán**.

Paso 2. Repetir con `elena.vega` (fuera del lote) y riesgo **Alto**. Confirmar que **ninguna** directiva XDR-LAB se aplicaría. Repetir con `bg-admin` y confirmar que está excluida.

Paso 3. Abrir **Supervisión > Registros de inicio de sesión**, filtrar por los usuarios del lote, abrir un inicio de sesión reciente y revisar la pestaña **Solo informe** (Report-only). Anotar el resultado (*Report-only: Failure*, *Report-only: Success* o *Not applied*).

Paso 4. Registrar en la bitácora, sección **Validación Report-only**, el usuario, la directiva, el resultado esperado y el observado. Si un inicio de sesión de prueba no está disponible, indicar que la validación se basó en What If.

> ✅ **Comprobación:** What If confirma que las directivas aplican al lote y no a elena.vega ni a bg-admin.

### Tarea 4. Activar la directiva de forma controlada (10 min)

**Objetivo de la tarea:** Activar solo la directiva de riesgo de usuario alto y comprobar su efecto sobre una cuenta del lote.

Paso 1. Abrir `XDR-LAB-CA01-Riesgo-Usuario-Alto`, cambiar **Habilitar directiva** a **Activado** y guardar. Mantener `XDR-LAB-CA02` en **Solo informe**.

Paso 2. Registrar en la bitácora la hora exacta de la activación (la usarás en la Práctica 5).

Paso 3. Abrir una ventana InPrivate del navegador e intentar iniciar sesión en [https://myaccount.microsoft.com](https://myaccount.microsoft.com) con `ana.mora` (contraseña entregada por el instructor por el canal autorizado). Observar si se solicita MFA y cambio de contraseña o si el acceso se bloquea. Cerrar la ventana sin completar el cambio.

Paso 4. En **Registros de inicio de sesión**, abrir el intento de `ana.mora` y revisar **Acceso condicional**: anotar la directiva aplicada y su resultado.

> ✅ **Comprobación:** El inicio de sesión de ana.mora muestra XDR-LAB-CA01 con resultado aplicado; CA02 sigue en Solo informe.

### Tarea 5. Remediar el lote de cuentas en riesgo (15 min)

**Objetivo de la tarea:** Ejecutar sobre las cuatro cuentas del lote la remediación decidida y comprobar el estado posterior.

Paso 1. Abrir [Lote_Cuentas_Riesgo.csv](recursos/Lote_Cuentas_Riesgo.csv) y revisar la decisión prevista de cada cuenta. Ajustarla si tus evidencias de la Tarea 1 indican otra cosa y anotar el motivo en la bitácora.

Paso 2. Descargar [Remediar-Lote.ps1](recursos/Remediar-Lote.ps1) y el CSV a la carpeta `C:\XdrCurso` de tu equipo. Abrir el script y revisar qué hace cada bloque antes de ejecutarlo.

Paso 3. Abrir PowerShell 7 y ejecutar primero en modo de simulación:

```powershell
Set-Location C:\XdrCurso
.\Remediar-Lote.ps1 -RutaCsv .\Lote_Cuentas_Riesgo.csv -Simular
```

El modo `-Simular` solo muestra las acciones que se ejecutarían. Inicia sesión con `analista.xdr` cuando se solicite y acepta únicamente los permisos indicados en la tabla de ayuda.

Paso 4. Si la simulación muestra solo las cuatro cuentas del lote, ejecutar la remediación:

```powershell
.\Remediar-Lote.ps1 -RutaCsv .\Lote_Cuentas_Riesgo.csv
```

Paso 5. Para `ana.mora` (decisión **Bloquear y restablecer**), abrir en Entra **Usuarios > ana.mora > Restablecer contraseña** y generar una contraseña temporal. No copiarla en la bitácora: entregarla al instructor por el canal autorizado.

Paso 6. Volver a **Identity Protection > Usuarios en riesgo** y anotar, por cuenta, el estado posterior del riesgo (**Remediado**, **Descartado**, **Confirmado como comprometido** o **En riesgo**). Confirmar que `elena.vega` sigue sin cambios.

> ✅ **Comprobación:** Las cuatro cuentas del lote muestran el estado posterior esperado y elena.vega no fue modificada.

### Tarea 6. Comprobar la contención según los roles administrativos (8 min)

**Objetivo de la tarea:** Identificar qué acciones de contención puede ejecutar cada rol y documentar las limitaciones.

Paso 1. Abrir una ventana InPrivate e iniciar sesión en Entra con `operador.soc` (Security Operator). En **Usuarios en riesgo**, seleccionar `diego.luna` y comprobar si están disponibles **Descartar riesgo de usuario** y **Confirmar usuario comprometido**. No ejecutar cambios.

Paso 2. Con la misma cuenta, abrir **Usuarios > bruno.diaz** e intentar **Restablecer contraseña** y **Revocar sesiones**. Anotar si la opción aparece deshabilitada o devuelve un error de permisos.

Paso 3. Cerrar la ventana y repetir la revisión con `lector.soc` (Security Reader).

Paso 4. Completar en la bitácora la tabla **Acciones por rol**: acción, Security Administrator, Security Operator, Security Reader, y el resultado observado (permitida, no permitida o no visible).

> ✅ **Comprobación:** La tabla Acciones por rol está completa con lo observado para los tres roles.

### Resultado esperado

Al finalizar la práctica deberás contar con:

- Las directivas `XDR-LAB-CA01` (activada) y `XDR-LAB-CA02` (solo informe) asignadas solo a `GRP-XDR-Lote-Riesgo` y con `bg-admin` excluida.
- La validación Report-only documentada con What If y registros de inicio de sesión.
- Las cuatro cuentas del lote remediadas, con su estado posterior, y `elena.vega` sin cambios.
- La tabla de acciones por rol con las limitaciones observadas.

<!-- Agregar captura del resultado esperado: ../images/p02-resultado.png -->

## Resumen

Durante esta práctica:

- Relacionaste las cuentas en riesgo con las evidencias de correo y dispositivo.
- Validaste directivas basadas en riesgo en Report-only antes de activarlas.
- Activaste una directiva de forma controlada y comprobaste su efecto real.
- Remediaste un lote delimitado y distinguiste las acciones permitidas por rol.

**Continuidad del caso:** la cuenta `carla.rios` queda con sesiones revocadas, pero su buzón todavía tiene una regla de reenvío externo que investigarás en la Práctica 3.

## Solución de problemas frecuentes

| Síntoma | Causa probable | Solución |
|---|---|---|
| What If no muestra la directiva para ana.mora | No se seleccionó el nivel de riesgo o el grupo está mal asignado | Indicar **Riesgo de usuario: Alto** en What If y revisar la asignación de la directiva. |
| No aparece la opción Requerir cambio de contraseña | Los recursos de destino no son Todos los recursos o falta MFA | Seleccionar **Todos los recursos** y marcar también **Requerir autenticación multifactor**. |
| `Connect-MgGraph` solicita consentimiento de administrador | Primera conexión con esos permisos en el tenant | Aceptar solo los permisos indicados o pedir al instructor que los consienta (Setup Guide, sección 5). |
| `EntraIdSignInEvents` no existe | El tenant aún usa el nombre anterior de la tabla | Sustituir por `AADSignInEventsBeta`. |
| El estado del riesgo no cambia de inmediato | Identity Protection actualiza el estado con unos minutos de retraso | Esperar 2 a 5 minutos y actualizar la vista. |

## Recursos opcionales y referencias

- [Directivas basadas en riesgo con acceso condicional](https://learn.microsoft.com/es-es/entra/id-protection/howto-identity-protection-configure-risk-policies)
- [Modo Report-only del acceso condicional](https://learn.microsoft.com/es-es/entra/identity/conditional-access/concept-conditional-access-report-only)
- [Herramienta What If](https://learn.microsoft.com/es-es/entra/identity/conditional-access/what-if-tool)
- [Remediar riesgos y desbloquear usuarios](https://learn.microsoft.com/es-es/entra/id-protection/howto-identity-protection-remediate-unblock)
- [Roles de Microsoft Entra en Identity Protection](https://learn.microsoft.com/es-es/entra/id-protection/overview-identity-protection#required-roles)

---

[⬅ Anterior: Práctica 1](../Capitulo01/README.md) · [Inicio](../README.md) · [Siguiente: Práctica 3 ➡](../Capitulo03/README.md)
