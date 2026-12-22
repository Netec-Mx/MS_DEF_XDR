# Práctica 1. Análisis inicial de señales e integraciones del caso empresarial

## Objetivo

Relacionar las señales disponibles con Microsoft Defender XDR y determinar la prioridad del incidente `XDR-LAB · Caso Altavista`. Correlacionar identidades, correo y dispositivos mediante el portal y Advanced Hunting. Registrar qué integraciones están disponibles en el tenant.

## Duración estimada

36 minutos.

## Requisitos previos

- Un tenant aislado de Microsoft 365 E5 preparado con la [Guía de preparación del laboratorio](../SETUP_GUIDE.md).
- Cuenta `analista.xdr@[TENANT].onmicrosoft.com` con Security Administrator y, según la actividad, roles de lectura o respuesta.
- Las cinco cuentas del caso y los usuarios administrativos creados por el instructor.
- Incidente, alertas o telemetría preparados por el instructor mediante el setup.
- Acceso al [portal de Microsoft Defender](https://security.microsoft.com).

> Las señales no están garantizadas. Microsoft 365, Defender XDR y Entra ID pueden tardar en generar datos. Si falta una alerta, una tabla o un dispositivo, registra la limitación y continúa.

## Escenario

Altavista Servicios Financieros recibió una campaña de correo y puede haber actividades de riesgo e alertas en sus identidades y dispositivos. Debes determinar qué señales existen realmente y cómo se relacionan.

No debes suponer que existe un incidente multidominio completo. Trata cada superficie como una evidencia independiente hasta comprobarla.

## Actividades

### Actividad 1. Preparar la bitácora

#### Paso a paso

1. Abre [Bitacora_Caso_XDR.md](recursos/Bitacora_Caso_XDR.md) y guarda una copia local para trabajar.
2. Completa el participante, el tenant de pruebas y la fecha.
3. Abre [Incidentes de Microsoft Defender](https://security.microsoft.com/incidents) e inicia sesión con `analista.xdr@[TENANT].onmicrosoft.com`.
4. Confirma que estás en el tenant correcto.
5. Registra en la bitácora si el incidente `XDR-LAB · Caso Altavista` aparece, está pendiente o no existe.

**Verificación:** la bitácora incluye los datos generales y el estado real del incidente.

### Actividad 2. Revisar las entidades del caso

#### Paso a paso

1. Abre [Incidentes de Microsoft Defender](https://security.microsoft.com/incidents).
2. Busca `XDR-LAB · Caso Altavista`.
3. Si existe, abre el incidente y revisa:
   - **Historia del ataque**.
   - **Alertas**.
   - **Activos**.
   - **Evidencia y respuesta**.
4. Identifica únicamente las entidades que el portal muestre:
   - Cuentas: Ana, Bruno, Carla, Diego y Elena.
   - Correo: asunto, destinatarios y URL de campaña.
   - Dispositivos: XDR-WS01 y, solo si se preparó, XDR-WS02.
5. Anota la primera alerta, la última alerta y el servicio que informó cada señal.
6. Si no existe el incidente, registra las alertas disponibles por servicio. No agrupes señales inexistentes ni inventes correlaciones.

**Verificación:** la bitácora tiene las entidades confirmadas y separa las superficies comprobadas de las pendientes.

### Actividad 3. Correlacionar las evidencias con KQL

#### Paso a paso

1. Abre [Búsqueda avanzada](https://security.microsoft.com/v2/advanced-hunting).
2. Ejecuta la consulta de entidades guardada en [consultas_p1.kql](recursos/consultas_p1.kql).
3. En ambas consultas, sustituye `[TENANT]` por el dominio inicial del tenant y `[URL-CAMPAÑA]` por la URL exacta registrada en la bitácora. Si la URL no está disponible, deja constancia y elimina la condición específica de URL.

```kql
let Usuarios = dynamic([
    "ana.mora@[TENANT].onmicrosoft.com",
    "bruno.diaz@[TENANT].onmicrosoft.com",
    "carla.rios@[TENANT].onmicrosoft.com",
    "diego.luna@[TENANT].onmicrosoft.com",
    "elena.vega@[TENANT].onmicrosoft.com"
]);
let Alias = dynamic(["ana.mora", "bruno.diaz", "carla.rios", "diego.luna", "elena.vega"]);
let Equipos = dynamic(["xdr-ws01", "xdr-ws02"]);
let UrlCampana = "[URL-CAMPAÑA]";
AlertEvidence
| where Timestamp > ago(14d)
| where AccountUpn in~ (Usuarios)
    or AccountName in~ (Alias)
    or tolower(tostring(split(DeviceName, ".")[0])) in (Equipos)
    or (EntityType == "MailMessage" and EmailSubject contains "Actualización de nómina")
    or (EntityType == "Url" and RemoteUrl =~ UrlCampana)
| summarize
    Alertas = dcount(AlertId),
    Titulos = make_set(Title, 10),
    Entidades = make_set(
        coalesce(AccountUpn, DeviceName, EmailSubject, RemoteUrl, FileName),
        15
    )
    by ServiceSource, EntityType
| order by ServiceSource asc, Alertas desc
```

4. Ejecuta también la consulta de línea de tiempo incluida en el mismo archivo:

```kql
let Usuarios = dynamic([
    "ana.mora@[TENANT].onmicrosoft.com",
    "bruno.diaz@[TENANT].onmicrosoft.com",
    "carla.rios@[TENANT].onmicrosoft.com",
    "diego.luna@[TENANT].onmicrosoft.com",
    "elena.vega@[TENANT].onmicrosoft.com"
]);
let Alias = dynamic(["ana.mora", "bruno.diaz", "carla.rios", "diego.luna", "elena.vega"]);
let Equipos = dynamic(["xdr-ws01", "xdr-ws02"]);
let UrlCampana = "[URL-CAMPAÑA]";
AlertEvidence
| where Timestamp > ago(14d)
| where AccountUpn in~ (Usuarios)
    or AccountName in~ (Alias)
    or tolower(tostring(split(DeviceName, ".")[0])) in (Equipos)
    or (EntityType == "MailMessage" and EmailSubject contains "Actualización de nómina")
    or (EntityType == "Url" and RemoteUrl =~ UrlCampana)
| summarize
    PrimeraEvidencia = min(Timestamp),
    UltimaEvidencia = max(Timestamp)
    by AlertId, Title, ServiceSource
| order by PrimeraEvidencia asc
```

5. Compara los resultados con el incidente.
6. En la bitácora, registra al menos una relación entre servicios solo si los datos la confirman.
7. Si una tabla, columna o consulta no está disponible, escribe el motivo observado y continúa con las evidencias del portal.

**Verificación:** la bitácora contiene entidades por superficie y distingue datos reales de datos ausentes.

### Actividad 4. Establecer prioridad y acciones iniciales

#### Paso a paso

1. Si el incidente existe, abre **Administrar incidente**.
2. Asigna el incidente a `analista.xdr`.
3. Cambia el estado a **En curso**.
4. Agrega las etiquetas `XDR-LAB` y `Caso-Altavista`.
5. Revisa la gravedad y la puntuación de prioridad que muestre el portal.
6. Escribe una justificación breve basada en las superficies afectadas y las evidencias confirmadas.
7. En la bitácora, crea entre cuatro y seis acciones iniciales. Indica:
   - Superficie.
   - Responsable.
   - Acción.
   - Práctica en la que se ejecutará.
8. Si no puedes administrar el incidente, registra el bloqueo y confirma los permisos con el instructor.

**Verificación:** el incidente está asignado y etiquetado, o su limitación de permisos está documentada.

### Actividad 5. Revisar integraciones y capacidades

#### Paso a paso

1. Abre [Incidentes](https://security.microsoft.com/incidents) y [Búsqueda avanzada](https://security.microsoft.com/v2/advanced-hunting).
2. Comprueba si los servicios de correo, identidad y endpoint aparecen en las vistas o consultas disponibles.
3. Abre [Configuración de Microsoft Defender](https://security.microsoft.com/settings).
4. Revisa las áreas **Permisos**, **Puntos de conexión** y las integraciones visibles.
5. Comprueba si la opción **Microsoft Sentinel** aparece en la navegación. No crees áreas de trabajo ni playbooks.
6. Completa en la bitácora la matriz de capacidades:
   - Advanced Hunting.
   - Detecciones personalizadas.
   - Microsoft Sentinel o ISOC.
   - Casos, si están disponibles.
   - Automatizaciones, si están disponibles.
7. Usa uno de estos estados:
   - **Disponible**.
   - **Vista previa**.
   - **No habilitado en el tenant**.
   - **Pendiente de comprobar**.
8. Conserva una captura o el nombre exacto de la vista solo si está permitido por el instructor.

**Verificación:** la matriz identifica el estado real de al menos cinco capacidades y registra una evidencia o limitación.

## Resultado esperado

Al finalizar la práctica deberás contar con:

- El estado real del incidente documentado.
- Las entidades confirmadas por identidad, correo y dispositivo.
- Al menos una relación multidominio sustentada por evidencia, o la indicación explícita de que no se pudo comprobar.
- La prioridad y las acciones iniciales justificadas.
- Una matriz de capacidades comprobadas, pendientes o no habilitadas.
- La bitácora preparada para las prácticas siguientes.

## Continuidad del caso

Conserva en la bitácora:

- Las cuentas del lote: Ana, Bruno, Carla y Diego.
- Elena Vega como cuenta fuera del lote.
- XDR-WS01 como dispositivo disponible.
- XDR-WS02 solo si se incorporó y produjo datos reales.
- La URL y el asunto registrados de la campaña.
- Las acciones iniciales que se ejecutarán en las prácticas siguientes.

## Referencias

- [Investigación de incidentes en Microsoft Defender XDR](https://learn.microsoft.com/es-es/defender-xdr/investigate-incidents)
- [Administrar incidentes](https://learn.microsoft.com/es-es/defender-xdr/manage-incidents)
- [Advanced Hunting: descripción general](https://learn.microsoft.com/es-es/defender-xdr/advanced-hunting-overview)
- [Esquema de tablas de Advanced Hunting](https://learn.microsoft.com/es-es/defender-xdr/advanced-hunting-schema-tables)
- [Microsoft Sentinel en el portal de Microsoft Defender](https://learn.microsoft.com/es-es/azure/sentinel/microsoft-sentinel-defender-portal)

---

[Inicio](../README.md) · [Siguiente: Práctica 2](../Capitulo02/README.md)
