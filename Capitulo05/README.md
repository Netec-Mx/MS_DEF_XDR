# Práctica 5. Remediación integral y cierre del caso

## Objetivo

Consolidar las evidencias de identidad, correo y dispositivos. Investigar los asuntos pendientes y coordinar las acciones aprobadas. Distinguir claramente lo ejecutado, lo comprobado y lo pendiente antes de cerrar el incidente.

## Duración estimada

72 minutos.

## Requisitos previos

- Bitácora completada con los resultados de las prácticas 1 a 4.
- Evidencias de identidad, correo y dispositivo disponibles.
- Permisos de los productos utilizados en las prácticas anteriores.
- Aprobación del instructor para las acciones finales.
- [Informe_Final_Caso.md](recursos/Informe_Final_Caso.md) disponible.

> No cierres el incidente solo porque se ejecutaron acciones. Resuelve el caso únicamente si existe evidencia verificable en las tres superficies o si el instructor acepta formalmente las limitaciones.

## Escenario

El caso Altavista alcanza su consolidación. Debes verificar qué remediaciones tuvieron efecto y cuáles siguen pendientes. El resultado final debe reflejar el estado real, aunque el incidente no pueda resolverse por completo.

## Actividades

### Actividad 1. Consolidar las evidencias

#### Paso a paso

1. Abre la [bitácora del caso](../Capitulo01/recursos/Bitacora_Caso_XDR.md).
2. Abre [Informe_Final_Caso.md](recursos/Informe_Final_Caso.md).
3. Copia a la tabla de relaciones las cuentas, correos, clics y dispositivos confirmados.
4. Abre [Incidentes de Microsoft Defender](https://security.microsoft.com/incidents).
5. Busca `XDR-LAB · Caso Altavista`.
6. Revisa **Evidencia y respuesta** y determina el estado observado de cada entidad.
7. Registra como pendiente cualquier estado que no aparezca o no pueda comprobarse.
8. Identifica al menos tres asuntos que requieren investigación final:
   - Conexiones posteriores a la URL.
   - Reenvío externo previo.
   - Estado final de las políticas de riesgo.
   - Estado de XDR-WS01.
   - Estado de XDR-WS02, si existe.

**Verificación:** el informe contiene relaciones comprobadas y asuntos pendientes explícitos.

### Actividad 2. Investigar los asuntos pendientes

#### Paso a paso

1. Ejecuta la consulta para revisar URL y conexiones posteriores:

```kql
union UrlClickEvents, DeviceNetworkEvents
| where Timestamp > ago(14d)
| extend UrlHost = tolower(tostring(parse_url(Url).Host)),
         RemoteHost = tolower(tostring(parse_url(
             iif(RemoteUrl startswith "http", RemoteUrl, strcat("https://", RemoteUrl))
         ).Host))
| where UrlHost =~ "[DOMINIO-URL]" or RemoteHost =~ "[DOMINIO-URL]"
| project
    Timestamp,
    AccountUpn,
    DeviceName,
    ActionType,
    Url,
    RemoteUrl
| order by Timestamp desc
```

2. Sustituye `[DOMINIO-URL]` por el nombre de host exacto de la URL registrada en la Práctica 3, sin esquema ni ruta.
3. En Exchange Online, revisa mensajes externos enviados antes de retirar la regla de Carla:

```powershell
Get-MessageTraceV2 `
    -SenderAddress "carla.rios@[TENANT].onmicrosoft.com" `
    -StartDate (Get-Date).AddDays(-7) `
    -EndDate (Get-Date) |
Where-Object { $_.RecipientAddress -notlike "*@[TENANT].onmicrosoft.com" } |
Format-Table Received, RecipientAddress, Subject, Status
```

4. Si el cmdlet no está disponible, abre [Seguimiento de mensajes](https://admin.exchange.microsoft.com/#/messagetrace).
5. Abre [Registros de inicio de sesión](https://entra.microsoft.com/#view/Microsoft_AAD_IAM/ActiveDirectoryMenuBlade/~/SignIns).
6. Revisa desde la hora registrada en la Práctica 2 los intentos de las cuentas del lote.
7. Registra cada respuesta y evidencia en el informe.

**Verificación:** cada asunto pendiente tiene una fuente, una respuesta y una evidencia o limitación.

### Actividad 3. Ejecutar las remediaciones pendientes aprobadas

#### Paso a paso

1. Presenta al instructor las acciones propuestas.
2. Espera una aprobación explícita por cada superficie.
3. Solo si se aprobó correo:
   - Abre [Permitir o bloquear dominios y URL](https://security.microsoft.com/tenantAllowBlockList).
   - Agrega bloqueos específicos para el dominio remitente y la URL.
   - Usa una caducidad definida por el instructor.
   - Escribe `XDR-LAB Caso Altavista` como nota.
4. Solo si se aprobó el bloqueo de dispositivos:
   - Abre [Indicadores de red](https://security.microsoft.com/securitysettings/endpoints/indicators).
   - Crea un indicador para el dominio exacto.
   - Selecciona **Bloquear**.
   - Limita el ámbito al grupo de laboratorio indicado por el instructor.
5. Solo si se aprobó liberar el dispositivo:
   - Comprueba que el análisis completo terminó sin amenazas.
   - Comprueba que `XdrLabUpdater` ya no existe.
   - Selecciona **Liberar del aislamiento** en XDR-WS01.
   - Escribe `XDR-LAB liberación tras verificación`.
6. Si una condición no se cumple, conserva el aislamiento y regístralo como pendiente.
7. Solo si el instructor confirmó el restablecimiento de Ana:
   - Habilita la cuenta en [Usuarios de Entra](https://entra.microsoft.com/#view/Microsoft_AAD_UsersAndTenants/UserManagementMenuBlade/~/AllUsers).
   - Entrega las credenciales por el canal autorizado.
8. Registra el identificador o la configuración de cada acción en el informe.

**Verificación:** las acciones aprobadas aparecen en el portal y las no ejecutadas tienen una razón documentada.

### Actividad 4. Comprobar el estado posterior

#### Paso a paso

1. Ejecuta la consulta guardada en [consultas_p5.kql](recursos/consultas_p5.kql):

```kql
let Usuarios = dynamic([
    "ana.mora@[TENANT].onmicrosoft.com",
    "bruno.diaz@[TENANT].onmicrosoft.com",
    "carla.rios@[TENANT].onmicrosoft.com",
    "diego.luna@[TENANT].onmicrosoft.com",
    "elena.vega@[TENANT].onmicrosoft.com"
]);
let Dispositivos = dynamic(["xdr-ws01"]); // Añade xdr-ws02 solo si se preparó
let Corte = todatetime("2026-12-21T00:00:00Z"); // Sustituye por la hora UTC real de fin de la actividad 3
let BaseUsuarios =
    print lista = Usuarios
    | mv-expand Objeto = lista to typeof(string)
    | project Objeto;
let IdentidadEventos =
    EntraIdSignInEvents
    | where Timestamp > Corte and AccountUpn in~ (Usuarios)
    | summarize Inicios = count(), Fallidos = countif(ErrorCode != 0) by Objeto = AccountUpn;
let Identidad =
    BaseUsuarios
    | join kind=leftouter IdentidadEventos on Objeto
    | project Superficie = "Identidad", Objeto,
              Resultado = strcat("inicios=", tostring(coalesce(Inicios, tolong(0))),
                                 "; fallidos=", tostring(coalesce(Fallidos, tolong(0))));
let CorreoEventos =
    EmailEvents
    | where Timestamp > Corte and Subject contains "Actualización de nómina"
    | where RecipientEmailAddress in~ (Usuarios)
    | summarize Mensajes = count() by Objeto = RecipientEmailAddress;
let Correo =
    BaseUsuarios
    | join kind=leftouter CorreoEventos on Objeto
    | project Superficie = "Correo", Objeto,
              Resultado = strcat("mensajes de campaña=", tostring(coalesce(Mensajes, tolong(0))));
let BaseDispositivos =
    print lista = Dispositivos
    | mv-expand Objeto = lista to typeof(string)
    | project Objeto;
let DispositivoEventos =
    DeviceEvents
    | where Timestamp > Corte
    | extend NombreCorto = tolower(tostring(split(DeviceName, ".")[0]))
    | where NombreCorto in (Dispositivos)
    | where ActionType in ("ScheduledTaskCreated", "AntivirusDetection")
    | summarize Eventos = count(), Tipos = make_set(ActionType) by Objeto = NombreCorto;
let Dispositivo =
    BaseDispositivos
    | join kind=leftouter DispositivoEventos on Objeto
    | project Superficie = "Dispositivo", Objeto,
              Resultado = strcat("eventos=", tostring(coalesce(Eventos, tolong(0))),
                                 "; tipos=",
                                 iif(isempty(tostring(Tipos)), "ninguno", strcat_array(Tipos, ", ")));
union Identidad, Correo, Dispositivo
| project Superficie, Objeto, Resultado
| order by Superficie asc, Objeto asc
```

2. Sustituye `[TENANT]` por el dominio inicial del tenant y `Corte` por la hora UTC exacta en que terminó la Actividad 3. No uses `ago()` para representar una hora fija.
3. En [Usuarios en riesgo](https://entra.microsoft.com/#view/Microsoft_AAD_IAM/IdentityProtectionMenuBlade/~/RiskyUsers), registra el estado final de las cuatro cuentas del lote y de Elena como control fuera del lote.
4. Comprueba el estado de las políticas `XDR-LAB-CA01-Riesgo-Usuario-Alto` y `XDR-LAB-CA02-Riesgo-Inicio-Medio-Alto`.
5. Comprueba las reglas de flujo y la regla de reenvío de Carla.
6. Confirma los mensajes de campaña recibidos por destinatario; valida su ubicación real en Threat Explorer.
7. En el inventario de dispositivos, confirma el aislamiento y el análisis completo.
8. Completa la tabla con tres columnas:
   - Acción ejecutada.
   - Resultado comprobado.
   - Pendiente o limitación.

**Verificación:** ninguna acción ejecutada se marca como comprobada sin evidencia.

### Actividad 5. Cerrar o mantener el incidente

#### Paso a paso

1. Revisa el estado posterior por superficie.
2. Decide con el instructor si el incidente puede resolverse.
3. Resuelve el incidente solo si no quedan pendientes críticos y las acciones relevantes tienen resultado comprobado.
4. Si se resuelve:
   - Abre el incidente en [Microsoft Defender](https://security.microsoft.com/incidents).
   - Selecciona **Administrar incidente**.
   - Cambia el estado a **Resuelto**.
   - Elige la clasificación y determinación que correspondan.
   - Escribe un comentario que resuma el informe.
5. Si no se resuelve:
   - Conserva el estado **En curso**.
   - Agrega `Pendiente-Verificacion`.
   - Indica el responsable y la evidencia necesaria.
6. Actualiza el caso solo si se creó en el sistema disponible.
7. Guarda el informe y la bitácora en `C:\XdrCurso`.
8. Entrega ambos archivos por el canal indicado por el instructor.

**Verificación:** el estado del incidente coincide con el informe y todos los pendientes tienen responsable o limitación.

## Resultado esperado

Al finalizar la práctica deberás contar con:

- Un informe final que consolida las evidencias de las tres superficies.
- Cada asunto pendiente con su respuesta y fuente.
- Las acciones aprobadas verificadas.
- XDR-WS01 liberado o mantenido aislado con justificación.
- El incidente resuelto o mantenido en curso según evidencia.
- La bitácora entregada como registro del caso.

## Continuidad del caso

Esta práctica cierra el caso del taller. Conserva la bitácora y el informe para futuras prácticas de respuesta.

No debes borrar evidencia antes de que el instructor la revise.

## Referencias

- [Respuesta a incidentes en Microsoft Defender XDR](https://learn.microsoft.com/es-es/defender-xdr/incidents-overview)
- [Resolver incidentes](https://learn.microsoft.com/es-es/defender-xdr/manage-incidents#resolve-an-incident)
- [Permitir o bloquear correo no deseado](https://learn.microsoft.com/es-es/defender-office-365/tenant-allow-block-list-about)
- [Indicadores de URL y dominio](https://learn.microsoft.com/es-es/defender-endpoint/indicator-ip-domain)
- [Seguimiento de mensajes en Exchange](https://learn.microsoft.com/es-en/exchange/monitoring/trace-an-email-message/message-trace-modern-eac)

---

[Anterior: Práctica 4](../Capitulo04/README.md) · [Inicio](../README.md)
