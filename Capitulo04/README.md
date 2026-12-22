# Práctica 4. Investigación y contención en los dispositivos

## Objetivo

Investigar XDR-WS01 con Advanced Hunting y Device Timeline. Usar Live Response, conservar evidencias y contener el dispositivo solo con aprobación. Diferenciar el resultado real de las acciones pendientes.

## Duración estimada

72 minutos.

## Requisitos previos

- Microsoft Defender for Endpoint P2 activo.
- XDR-WS01 incorporado y con sensor activo.
- Live Response habilitado y permisos básicos o avanzados según la actividad.
- Script `Get-XdrLabTriage.ps1` revisado por el instructor.
- Artefactos benignos preparados en `C:\XdrLab`.
- Evidencias de correo y URL registradas en la Práctica 3.
- Permiso del instructor para aislar el dispositivo.
- Opcional: XDR-WS02 incorporado si se usa la modalidad de dos dispositivos.

> Todas las acciones afectan un equipo de laboratorio. No aísles, elimines o ejecutes scripts en equipos productivos. Conserva el aislamiento hasta que el instructor apruebe su liberación.

## Escenario

El equipo XDR-WS01 debe comprobar la telemetría relacionada con la campaña y los artefactos del caso. Debes reconstruir una cronología con evidencia. Si existe XDR-WS02, úsalo solo para comparar telemetría real; no inventes datos del segundo dispositivo.

## Actividades

### Actividad 1. Construir la cronología

#### Paso a paso

1. Abre [Búsqueda avanzada](https://security.microsoft.com/v2/advanced-hunting).
2. Ejecuta la consulta de procesos guardada en [consultas_p4.kql](recursos/consultas_p4.kql):

```kql
DeviceProcessEvents
| where Timestamp > ago(14d)
| where DeviceName =~ "xdr-ws01"
| where FileName in~ (
    "powershell.exe",
    "pwsh.exe",
    "schtasks.exe",
    "cmd.exe",
    "wscript.exe"
)
| project
    Timestamp,
    DeviceName,
    AccountName,
    FileName,
    ProcessCommandLine,
    InitiatingProcessFileName,
    InitiatingProcessCommandLine
| order by Timestamp asc
```

3. Ejecuta la consulta de archivos, tareas y detecciones incluida en [consultas_p4.kql](recursos/consultas_p4.kql).
4. Confirma si XDR-WS01 obtuvo la URL de la campaña.
5. Si XDR-WS02 existe, repite las consultas con ese nombre.
6. Abre [Inventario de dispositivos](https://security.microsoft.com/machines?category=all-devices).
7. Selecciona XDR-WS01 y abre su **Escala de tiempo**.
8. Busca el intervalo observado en KQL.
9. Marca los eventos que confirmen:
   - Ejecución de PowerShell.
   - Archivo `C:\XdrLab\update.ps1`.
   - Tarea `XdrLabUpdater`.
   - Detecciones antivirus.
   - Conexiones a la URL.
10. Compara al menos seis eventos de KQL y Device Timeline.
11. Registra la fuente y la hora exacta de cada evento.

**Verificación:** la cronología contiene al menos seis eventos reales o indica claramente cuáles no pudieron comprobarse.

### Actividad 2. Revisar la evidencia con Live Response

#### Paso a paso

1. Abre [Inventario de dispositivos](https://security.microsoft.com/machines?category=all-devices).
2. Selecciona XDR-WS01.
3. Selecciona **Iniciar sesión de respuesta en vivo**.
4. Espera el estado **Conectado**.
5. Ejecuta comandos básicos:

```text
help
processes
connections
scheduledtasks
persistence
dir C:\XdrLab
fileinfo C:\XdrLab\update.ps1
```

6. Usa `processes -name powershell.exe` si la salida de procesos es demasiado extensa.
7. Si tienes permisos avanzados, ejecuta:

```text
findfile update.ps1
getfile C:\XdrLab\update.ps1
analyze file C:\XdrLab\update.ps1
```

8. Guarda las salidas en `C:\XdrCurso\P4` o en el lugar autorizado por el instructor.
9. Registra los procesos, conexiones y tareas relacionados con el caso.
10. Cierra la sesión al terminar.

**Verificación:** las salidas básicas están guardadas y los resultados avanzados están marcados como ejecutados o no disponibles.

### Actividad 3. Ejecutar el script de biblioteca

#### Paso a paso

1. Abre y revisa [Get-XdrLabTriage.ps1](recursos/Get-XdrLabTriage.ps1).
2. Confirma que el script solo consulta el caso y elimina `XdrLabUpdater` en modo `Eliminar`.
3. Carga el script en la biblioteca con una cuenta que tenga **Manage security settings**. Si el operador no tiene ese permiso temporal, usa la página **Library management** con una cuenta autorizada y no amplíes los permisos del operador solo para cargar el archivo.
4. Añade la descripción `XDR-LAB triage`.
5. Ejecuta `library` y confirma que el archivo aparece.
6. Ejecuta primero el modo de revisión:

```text
run Get-XdrLabTriage.ps1 -parameters "-Modo Revisar"
```

7. Registra la tarea, el archivo, el hash SHA-256 y las conexiones observadas.
8. Solicita aprobación antes de ejecutar el modo de eliminación.
9. Si se aprobó, ejecuta:

```text
run Get-XdrLabTriage.ps1 -parameters "-Modo Eliminar"
scheduledtasks
dir C:\XdrLab
```

10. Confirma que `XdrLabUpdater` desaparece.
11. Conserva `update.ps1` y los registros como evidencia.

**Verificación:** el script fue ejecutado en revisión y, solo si se aprobó, eliminó la tarea sin afectar otros artefactos.

### Actividad 4. Recopilar evidencias

#### Paso a paso

1. Cierra la sesión de Live Response.
2. En la página de XDR-WS01, selecciona **Recopilar paquete de investigación**.
3. Escribe el comentario `XDR-LAB Caso Altavista`.
4. Confirma la acción.
5. Abre [Centro de actividades](https://security.microsoft.com/action-center).
6. Revisa **Historial** y espera que la acción termine.
7. Descarga el paquete `.zip` en `C:\XdrCurso\P4`.
8. Abre el paquete y revisa:
   - Processes.
   - Scheduled tasks.
   - Network connections.
   - Autoruns.
9. Registra un hallazgo de cada carpeta en la bitácora.
10. Si el paquete no aparece, registra el estado pendiente y vuelve a comprobarlo.

**Verificación:** el archivo está descargado y tiene evidencias identificables, o el estado pendiente está documentado.

### Actividad 5. Contener el dispositivo

#### Paso a paso

1. Confirma con el instructor que XDR-WS01 debe aislarse.
2. En la página del dispositivo, selecciona **Aislar dispositivo**.
3. Elige aislamiento **Completo** solo si está permitido.
4. Escribe `XDR-LAB contención` como comentario.
5. Confirma la acción.
6. Abre [Centro de actividades](https://security.microsoft.com/action-center).
7. Comprueba el estado de aislamiento en el historial.
8. Registra el identificador de la acción.
9. Confirma en la página del dispositivo que el estado muestra **Aislado**.
10. Inicia una sesión de Live Response y confirma si el portal sigue comunicándose con el equipo.
11. No uses el aislamiento para ocultar una falla del sensor.

**Verificación:** el estado aislado está comprobado o la acción permanece pendiente.

### Actividad 6. Clasificar las alertas

#### Paso a paso

1. Abre las alertas del incidente relacionadas con XDR-WS01.
2. Si existe XDR-WS02, revisa sus alertas por separado.
3. Selecciona **Administrar alerta**.
4. Clasifica únicamente según la evidencia:
   - **Verdadero positivo** para la actividad identificada como maliciosa.
   - **Prueba de seguridad** para EICAR u otras pruebas autorizadas.
   - **Actividad esperada** para artefactos benignos del laboratorio.
   - **Informativa** si no hay evidencia suficiente.
5. Escribe una determinación breve.
6. Cita la cronología o el paquete como evidencia.
7. Completa la tabla de alertas de la bitácora.
8. Revisa el análisis automático de Defender Antivirus en el historial de protección local.
9. Si se solicita un análisis completo, usa el dispositivo preparado y registra su estado.

**Verificación:** todas las alertas tienen clasificación, determinación y evidencia o una limitación explícita.

## Resultado esperado

Al finalizar la práctica deberás contar con:

- Una cronología sostenida por KQL y Device Timeline.
- Las salidas de Live Response guardadas.
- Un paquete de investigación descargado o pendiente comprobado.
- `XdrLabUpdater` eliminado si el instructor aprobó la acción.
- XDR-WS01 aislado si la contención fue aprobada y comprobada.
- Las alertas clasificadas con evidencia.
- XDR-WS02 investigado solo si existe en el laboratorio.

## Continuidad del caso

Conserva en la bitácora:

- Hora exacta de los eventos.
- Identificadores del paquete y del aislamiento.
- Resultados del script de Live Response.
- Estado de XDR-WS01.
- Estado de XDR-WS02, si existe.
- Alertas clasificadas.
- Evidencia necesaria para decidir la liberación en la Práctica 5.

## Referencias

- [Escala de tiempo del dispositivo](https://learn.microsoft.com/es-es/defender-endpoint/device-timeline-event-flag)
- [Live Response](https://learn.microsoft.com/es-es/defender-endpoint/live-response)
- [Acciones de respuesta en dispositivos](https://learn.microsoft.com/es-es/defender-endpoint/respond-machine-alerts)
- [Recopilar paquete de investigación](https://learn.microsoft.com/es-es/defender-endpoint/respond-machine-alerts#collect-investigation-package-from-dev)
- [Aislar dispositivos](https://learn.microsoft.com/es-es/defender-endpoint/isolate-machine)
- [Centro de actividades](https://learn.microsoft.com/es-es/defender-xdr/m365d-action-center)
- [Clasificar alertas](https://learn.microsoft.com/es-es/defender-xdr/investigate-alerts)

---

[Anterior: Práctica 3](../Capitulo03/README.md) · [Inicio](../README.md) · [Siguiente: Práctica 5](../Capitulo05/README.md)
