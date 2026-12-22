# Guía de preparación del laboratorio

## Taller avanzado de investigación, protección y respuesta a amenazas con Microsoft Defender XDR

| Campo | Valor |
|---|---|
| Clave del curso | MS_DEF_XDR |
| Modalidad | Taller virtual; acceso principalmente mediante navegador |
| Duración | 8 horas |
| Prácticas | 5 |
| Caso | `XDR-LAB · Caso Altavista` (empresa ficticia Altavista Servicios Financieros) |
| Arquitectura base | Un tenant Microsoft 365 E5 y una VM Windows 11 `XDR-WS01` por participante |
| Tenant de campaña | Tenant separado y controlado por el instructor |

> **Uso autorizado:** todos los cambios, correos, indicadores, pruebas EICAR y scripts de esta guía se ejecutan solamente en tenants y máquinas virtuales aislados, autorizados para el taller. No reutilices estos procedimientos en producción. No incluyas contraseñas, códigos MFA, tokens ni claves en el repositorio, capturas, bitácora o chat. Entrega credenciales temporales mediante el canal seguro aprobado y rótalas o elimínalas al terminar.

Los enlaces a portales abren directamente la página funcional correspondiente y requieren iniciar sesión en el tenant del laboratorio con los permisos indicados. Si Microsoft cambia una ruta o el enlace te lleva a Inicio, usa la ruta de menú documentada junto a esa actividad y confirma que sigues en el tenant correcto.

## Alcance y punto de partida

El instructor crea en este setup los usuarios, grupos, asignaciones de licencia, roles, dispositivos, artefactos de laboratorio y, cuando hay alertas reales, el incidente del caso. Realiza la preparación **antes de la Práctica 1** y sigue las secciones en orden.

No necesitas que las cuentas, los grupos, los buzones, las máquinas virtuales ni el incidente ya existan: se crean o preparan en los pasos siguientes. Al iniciar, necesitas acceso administrativo, una vía autorizada para provisionar el tenant/comprar licencias, una plataforma para crear la VM y acceso a los servicios en la nube.

La adquisición de tenant y licencias puede requerir aprobación de facturación de la organización. Esta guía indica qué tenant, suscripción y cantidad de licencias preparar; una persona autorizada debe completar la compra o el aprovisionamiento comercial. Después, sigue aquí los pasos para crear las cuentas y todos los recursos del laboratorio. No uses un tenant productivo.

### Acceso y recursos que necesitas para ejecutar el setup

- Acceso administrativo autorizado al tenant y al Centro de administración de Microsoft 365.
- Permisos de facturación o ayuda del responsable de licencias para activar la suscripción y asignar licencias.
- Equipo administrativo con acceso a Internet y permisos para instalar los módulos PowerShell descritos en la sección 2.
- Hipervisor o plataforma de virtualización para crear la VM Windows 11.
- Canal seguro para entregar credenciales temporales.
- Permisos del instructor para crear o administrar el buzón remitente y el sitio HTTPS de laboratorio.
- Tiempo para aprovisionamiento e ingestión de telemetría; prepara los artefactos al menos un día antes del curso.

### Lo que crearás con esta guía

- Un tenant aislado provisionado y Microsoft 365 E5 activado; seis asignaciones para `analista.xdr` y las cinco cuentas del caso.
- Cuentas de operación, lectura y emergencia con los roles mínimos necesarios.
- Cuatro grupos de seguridad para usuarios del caso, lote de riesgo, operadores y lectores.
- XDR-WS01 y, si el curso lo requiere, XDR-WS02.
- Buzones, remitente y campaña segura.
- Configuración de respuesta y artefactos benignos.
- Señales, consultas y el incidente `XDR-LAB · Caso Altavista` solo cuando haya alertas pertinentes reales.

### Permisos que asignarás por práctica

Asigna los permisos en las secciones indicadas. No es necesario que una cuenta tenga todos los roles. Retira los permisos temporales al terminar.

| Práctica | Permisos que se preparan en esta guía |
|---|---|
| 1. Investigación inicial | Lectura de incidentes, alertas, Advanced Hunting y datos de las cargas conectadas. Permiso de administración de incidentes si el participante actualizará el incidente. |
| 2. Identidad y acceso | Entra ID P2; Conditional Access Administrator; lectura de riesgo. Para remediar, aprobación de los scopes Graph y permisos para las acciones de usuario autorizadas. |
| 3. Correo | Defender for Office 365 P2; lectura de metadatos. Para purgar, **Email & collaboration advanced actions (Manage)** o equivalente heredado. Para cambios, RBAC de Exchange requerido por cada cmdlet. |
| 4. Dispositivos | Defender for Endpoint P2; Live Response básico. Para scripts, permisos avanzados y habilitación temporal de scripts sin firma si se requieren. Para paquetes y aislamiento, permiso de respuesta correspondiente. |
| 5. Cierre | Permisos mínimos para comprobar acciones. Para resolver incidentes, permiso de administración de incidentes. |

### Elementos opcionales y resultados no garantizados

- **XDR-WS02:** opcional; créalo solo para comparar telemetría de dos dispositivos. Sin él, no atribuyas actividad a Bruno ni a otro endpoint sin evidencia.
- **Defender for Identity:** requiere infraestructura de identidad compatible y sensores. Una VM Windows 11 no aporta esas señales.
- **Microsoft Sentinel/ISOC, Cases y Automations:** su disponibilidad depende del tenant, la configuración, la región y el estado del servicio.
- **Señales de riesgo, clics, alertas e incidente multidominio:** no se garantizan. Registra lo que ocurrió; no fabriques detecciones, alertas ni incidentes vacíos.
- **Advanced Delivery:** no es necesario para enviar la campaña. Configúralo solo si el origen cumple los requisitos y el instructor lo aprueba.

### Orden de creación y preparación

1. Aprovisiona u obtén el tenant aislado y activa las seis licencias E5 según la sección 3.1.
2. Crea las cuentas y grupos; después asigna licencias y roles en la sección 3.
3. Crea e incorpora XDR-WS01 en la sección 4. Crea XDR-WS02 solo si elegiste la modalidad de dos dispositivos.
4. Configura RBAC y las características de Defender necesarias en la sección 5.
5. Prepara los buzones y la campaña segura en la sección 6.
6. Prepara Microsoft Graph y las señales de identidad en la sección 7.
7. Crea artefactos benignos y valida la telemetría en la sección 8.
8. Comprueba las alertas y crea/agrupa el incidente solo si hay alertas reales en la sección 9.
9. Completa el checklist de salida antes de iniciar la clase.

## 1. Propósito y límites del diseño

Esta guía prepara el tenant, las identidades, el correo y el endpoint del caso. El instructor valida los resultados observados; **no se garantiza** que Microsoft Defender genere una alerta, detección de riesgo o correlación de incidente concreta. La disponibilidad de señales depende de licencias, configuración, actividad, servicio y telemetría recibida.

### 1.1 Arquitectura de una VM

`XDR-WS01` es el endpoint operativo base. Una VM permite practicar incorporación, cronología, Advanced Hunting, Live Response, análisis antivirus, paquete de investigación, aislamiento/liberación y aplicación de indicadores. Las tareas de correo e identidad se realizan principalmente en los portales.

`XDR-WS02` es opcional. Una sola VM **no** puede producir telemetría auténtica de un segundo dispositivo ni demostrar que “otros dispositivos” no accedieron a una URL.

Selecciona una modalidad antes de preparar el entorno:

1. **Modalidad base (recomendada):** prepara solo XDR-WS01. Las consultas y conclusiones de endpoint cubren ese equipo. En la Práctica 2, registra “sin endpoint asignado” para Bruno si no hay una asociación confirmada. En la Práctica 4, omite la comparación con XDR-WS02.
2. **Modalidad de dos dispositivos:** prepara una segunda VM `XDR-WS02`, incorpórala al mismo tenant y confirma su telemetría antes de la clase. Úsala solo para actividades de comparación y para investigar eventos observados.

El instructor puede proporcionar capturas o una exportación de referencia para discutir XDR-WS02. Identifícalas como **evidencia de referencia**, no como datos generados en el tenant del participante. No marques como realizada una actividad en vivo si solo se revisó evidencia de referencia.

### 1.2 Dependencias entre prácticas

| Práctica | Preparación obligatoria antes de iniciar | Condición opcional o limitación |
|---|---|---|
| 1. Señales e incidente | Tenant, identidades, correo y XDR-WS01 listos; alertas e incidente solo si existen evidencias reales. | XDR-WS02 y las capacidades de Cases, Automations o Sentinel no son requisitos. |
| 2. Identidad y acceso | Entra ID P2, usuarios, grupos, cuenta de emergencia y permisos autorizados. | No requiere segundo endpoint. No asumas un dispositivo para Bruno si no se preparó y comprobó. |
| 3. Correo y campaña | Buzones activos, remitente y página controlados, permisos de investigación y remediación. | Entrega, clics, excepciones y alertas deben comprobarse; no se garantizan. |
| 4. Respuesta a dispositivos | XDR-WS01 activo, artefactos benignos y Live Response configurado. | XDR-WS02 es necesario solo para comparación en vivo entre dos equipos. |
| 5. Remediación integral | Resultados de las prácticas 2 a 4 y estados posteriores comprobables. | No interpretes la falta de datos de XDR-WS01 como evidencia sobre otros dispositivos. |

### 1.3 Defender for Identity

Microsoft 365 E5 incluye derechos de Defender for Identity, pero el servicio necesita sensores en servidores de identidad compatibles (por ejemplo, controladores de dominio) para aportar esas señales. Una VM Windows 11 independiente no sustituye un controlador de dominio. Esta arquitectura **no instala AD DS ni sensores de Defender for Identity**; por tanto, `IdentityLogonEvents` puede no devolver datos de esa fuente. El taller usa las señales disponibles de Entra ID Protection y registra Defender for Identity como no presente, salvo que el instructor agregue infraestructura de dominio opcional.

## 2. Recursos para preparar el entorno

### 2.1 Infraestructura que debes provisionar

| Componente | Acción de preparación | Recomendación |
|---|---|---|
| Tenant Microsoft 365 | Usa un tenant dedicado o aprovisiónalo mediante el canal de Microsoft 365 autorizado por la organización. | No uses producción. |
| Suscripción | Activa/adquiere Microsoft 365 E5 con seis licencias disponibles. Los pasos están en la sección 3.1. | Confirma disponibilidad regional antes de crear usuarios. |
| Endpoint base | Crea XDR-WS01 según la sección 4. | Windows 11 admitido; 2 vCPU, 8 GB RAM y 80 GB de disco dinámico. |
| Acceso a la VM | Prepara una consola de hipervisor o acceso remoto administrado por el instructor. | No expongas RDP a Internet. |
| Correo de campaña | Crea o valida el remitente y el sitio HTTPS controlados por el instructor; los buzones de caso se crean en la sección 3.2. | Usa un tenant de envío separado; dirige mensajes solo a usuarios del laboratorio. |
| Equipo administrativo | Prepara navegador y PowerShell para Graph y Exchange Online. | PowerShell 7.x recomendado; no instales módulos en XDR-WS01. |
| Conectividad | Permite salida HTTPS a los servicios Microsoft 365, Defender, Entra ID y Graph usados por el taller. | Sigue la lista oficial de endpoints para la red seleccionada; no abras puertos entrantes públicos. |
| Endpoint adicional | No es necesario para la modalidad base. | Crea XDR-WS02 solo si quieres comparar dos dispositivos; ver sección 4.3. |

Microsoft Defender for Endpoint admite Windows 11 en las ediciones compatibles descritas en sus requisitos. Usa una versión de Windows 11 que siga dentro del ciclo de soporte, completamente actualizada. No fijes una versión antigua por el curso. Una VM con 4 GB de RAM puede cumplir mínimos del sistema, pero no es la configuración recomendada para operar simultáneamente Windows y sus herramientas.

### 2.2 Herramientas administrativas

Usa Microsoft Edge o Google Chrome actual para los portales. El equipo administrativo del instructor ejecuta PowerShell para Microsoft Graph y Exchange Online; no necesitas instalar esos módulos en XDR-WS01.

Instala los módulos antes de ejecutar los pasos de Graph o Exchange Online. PowerShell 7.x es recomendado para Microsoft Graph PowerShell; Windows PowerShell 5.1 también tiene soporte documentado con sus prerrequisitos. Exchange Online PowerShell usa autenticación moderna y MFA.

En una consola PowerShell del usuario administrativo:

```powershell
Install-Module Microsoft.Graph -Scope CurrentUser -Repository PSGallery
Install-Module ExchangeOnlineManagement -Scope CurrentUser -Repository PSGallery
Get-InstalledModule Microsoft.Graph, ExchangeOnlineManagement
```

Confirma la instalación de ambos módulos antes de continuar. No cambies la directiva de ejecución de equipo a `Unrestricted` ni habilites ejecución global de scripts. Inspecciona los scripts del repositorio antes de ejecutarlos y usa únicamente los archivos del tenant aislado.

## 3. Licencias, cuentas y privilegios

### 3.1 Obtener la suscripción y las licencias

1. Si todavía no hay un tenant aislado, aprovisiónalo mediante el canal de Microsoft 365 autorizado por la organización. Define el dominio inicial del tenant, por ejemplo `[TENANT].onmicrosoft.com`. No uses un tenant productivo.
2. Inicia sesión en el [Centro de administración de Microsoft 365](https://admin.microsoft.com) con una cuenta autorizada para administrar facturación.
3. Abre [Licencias](https://admin.microsoft.com/Adminportal/Home#/licenses). Activa o adquiere Microsoft 365 E5 hasta contar con **seis licencias disponibles**: una para `analista.xdr` y una para cada una de las cinco cuentas del caso.
4. Comprueba que la suscripción está activa y que las licencias están disponibles. Si no puedes adquirirlas o asignarlas, solicita al responsable de facturación que complete esa gestión antes de continuar.
5. Continúa con la creación de cuentas y grupos de la sección 3.2. **No intentes asignar licencias a cuentas que aún no existen.**

Microsoft 365 E5 incluye derechos para Defender for Endpoint P2, Defender for Office 365 P2, Defender for Identity y Entra ID P2, sujeto a la asignación y habilitación de los planes de servicio. Una licencia no genera por sí misma eventos ni detecciones.

### 3.2 Crear identidades y grupos

En el [Centro de administración de Microsoft Entra](https://entra.microsoft.com):

1. Abre [Todos los usuarios](https://entra.microsoft.com/#view/Microsoft_AAD_UsersAndTenants/UserManagementMenuBlade/~/AllUsers) y selecciona **Nuevo usuario > Crear nuevo usuario**.
2. Crea estas cuentas en el dominio `@[TENANT].onmicrosoft.com`:

   | Cuenta | Uso | Microsoft 365 E5 |
   |---|---|---|
   | `analista.xdr` | Administración y prácticas del participante | Asignar |
   | `operador.soc` | Comprobar acciones del rol de operador | No asignar para esta prueba de roles |
   | `lector.soc` | Comprobar acciones del rol de lectura | No asignar para esta prueba de roles |
   | `ana.mora` | Cuenta del caso | Asignar |
   | `bruno.diaz` | Cuenta del caso | Asignar |
   | `carla.rios` | Cuenta del caso | Asignar |
   | `diego.luna` | Cuenta del caso | Asignar |
   | `elena.vega` | Cuenta del caso, fuera del lote | Asignar |
   | `bg-admin` | Cuenta de emergencia cloud-only | No asignar para las prácticas |
   | `bg-admin-02` | Segunda cuenta de emergencia cloud-only | No asignar para las prácticas |

3. Para cada cuenta, genera una contraseña única. Entrega las credenciales temporales por el canal seguro. No las guardes en el repositorio, CSV, bitácora, capturas ni chat.
4. A las cuentas del caso, habilita el cambio de contraseña en el primer inicio de sesión cuando corresponda. Protege las cuentas de emergencia según la guía de Microsoft; no las uses para las prácticas ni para correo.
5. Abre [Licencias](https://admin.microsoft.com/Adminportal/Home#/licenses) y asigna Microsoft 365 E5 a `analista.xdr` y a las cinco cuentas del caso. En cada usuario, abre **Licencias y aplicaciones** y confirma los planes de servicio requeridos para Exchange Online, Defender for Endpoint, Defender for Office 365 y Entra ID Protection.
6. Espera el aprovisionamiento y abre [Buzones de Exchange](https://admin.exchange.microsoft.com/#/mailboxes). Confirma que se crearon los buzones de las cinco cuentas del caso. Si falta un buzón, no continúes con el envío de campaña.
7. Abre [Todos los grupos](https://entra.microsoft.com/#view/Microsoft_AAD_IAM/GroupsManagementMenuBlade/~/AllGroups) y selecciona **Nuevo grupo**. Para cada grupo, configura **Tipo de grupo: Seguridad** y **Tipo de pertenencia: Asignada**.
8. Crea `GRP-XDR-Lab-Usuarios` con Ana, Bruno, Carla, Diego y Elena.
9. Crea `GRP-XDR-Lote-Riesgo` con Ana, Bruno, Carla y Diego. Mantén a Elena fuera del lote y comprueba la pertenencia.
10. Crea `GRP-XDR-Lab-Operadores` con solo `operador.soc`.
11. Crea `GRP-XDR-Lab-Lectores` con solo `lector.soc`.
12. Revisa los miembros de los cuatro grupos. No agregues cuentas reales.

### 3.3 Roles administrativos y emergencia

Asigna los roles a las cuentas que acabas de crear. Limita la duración al curso y usa PIM si está disponible:

| Cuenta | Roles de Microsoft Entra | Uso y límite |
|---|---|---|
| `analista.xdr` | Security Administrator, Conditional Access Administrator, Exchange Administrator y User Administrator | Activa cada rol solo cuando la actividad lo necesite. No uses Global Administrator como cuenta diaria. |
| `operador.soc` | Security Operator | Comprobar las acciones de respuesta permitidas. Asigna capacidades de respuesta en RBAC unificado de Defender según la sección siguiente. |
| `lector.soc` | Security Reader | Comprobar acceso de lectura. No le asignes permisos de ejecución ni de remediación. |
| `bg-admin` y `bg-admin-02` | Cuentas de emergencia cloud-only, monitorizadas y protegidas | No se usan en las prácticas. Excluye ambas de las políticas de acceso condicional del laboratorio. |

Para asignar cada rol: abre [Roles y administradores de Entra](https://entra.microsoft.com/#view/Microsoft_AAD_IAM/ActiveDirectoryMenuBlade/~/RolesAndAdministrators), selecciona el rol, elige **Agregar asignaciones**, selecciona la cuenta indicada y confirma. Comprueba la asignación en el rol. No asignes roles de Entra a los usuarios del caso salvo que una actividad lo requiera explícitamente.

Un rol de Entra no garantiza los permisos específicos de Defender. Para comandos avanzados de Live Response, configura además el rol RBAC unificado que se describe a continuación.

Para configurar permisos del portal Defender en RBAC unificado:

1. Abre [https://security.microsoft.com/mtp_roles](https://security.microsoft.com/mtp_roles) con `analista.xdr` como Security Administrator. En **Sistema > Permisos > Microsoft Defender XDR > Roles**, confirma si están activos los workloads **Defender for Endpoint** y **Defender for Office 365**. Si debes activarlos, crea y revisa primero las asignaciones de roles, confirma que `analista.xdr` conserva acceso administrativo y activa solo esos dos workloads. No actives Sentinel para este taller.
2. Selecciona **Crear rol personalizado**. Para `XDR-Lab-Lector`, en **Elegir permisos**, selecciona **Security operations > Security data > Security data basics (Read)** y **Raw data > Email & collaboration > Email & collaboration metadata (Read)**. Añade **Email & collaboration content (Read)** únicamente si el lector debe previsualizar o descargar mensajes.
3. En **Asignar usuarios y orígenes de datos > Agregar asignación**, asigna el grupo `GRP-XDR-Lab-Lectores`, da un nombre a la asignación y selecciona como orígenes **Microsoft Defender for Endpoint** y **Microsoft Defender for Office 365**. Revisa y selecciona **Enviar**.
4. Crea `XDR-Lab-Operador` por el mismo flujo: **Security data basics (Read)**, **Alerts (Manage)**, **Response (Manage)** y **Basic live response (Manage)**. Asigna `GRP-XDR-Lab-Operadores` y los mismos orígenes. Añade **Advanced live response (Manage)** solo a un rol de ejecución temporal para la práctica que requiera ejecutar scripts; no lo asignes al lector. Para cargar un archivo a la biblioteca desde una sesión de Live Response se requiere además **Manage security settings**. Concédelo temporalmente solo a la cuenta que cargará el archivo, o usa la página **Library management** con una cuenta autorizada; no amplíes los permisos del grupo operador por defecto.
5. Si el operador realizará purga de correo en la Práctica 3, crea además un rol temporal `XDR-Lab-Correo-Remediador` con **Security operations > Security data > Email & collaboration advanced actions (Manage)** y asigna solo a `GRP-XDR-Lab-Operadores`, con origen **Microsoft Defender for Office 365**. Retira esta asignación al terminar la práctica.
6. Si un permiso, origen o etiqueta no aparece, no sustituyas por “todos los permisos”; confirma que el workload está activo y consulta la matriz oficial de permisos RBAC. Continúa con la incorporación en la sección 4.2 y, una vez que XDR-WS01 aparezca en el portal, vuelve al siguiente procedimiento.

### 3.4 Matriz técnica de licencias, rutas y validaciones

| Servicio/capacidad | URL y ruta | Licencia y permisos | Compatibilidad y resultado esperado |
|---|---|---|---|
| Microsoft 365 E5 | [Licencias](https://admin.microsoft.com/Adminportal/Home#/licenses); [Usuarios activos](https://admin.microsoft.com/Adminportal/Home#/users) > **Licencias y aplicaciones** | Microsoft 365 E5 asignado al analista y a los cinco usuarios del caso. Billing Administrator o rol superior para ver licencias. | Comprueba suscripción activa, usuarios licenciados y planes de servicio habilitados. E5 incluye MDE P2, MDO P2 y Entra ID P2 conforme a las páginas de licenciamiento enlazadas al final. |
| Defender XDR | [Incidentes](https://security.microsoft.com/incidents), [Búsqueda avanzada](https://security.microsoft.com/v2/advanced-hunting) o [Centro de actividades](https://security.microsoft.com/action-center) para iniciar el aprovisionamiento si aún no está activo | Licencia de seguridad elegible; Security Administrator u otro rol enumerado en los prerrequisitos para iniciar el servicio. | Defender XDR se activa automáticamente cuando un usuario elegible con permisos visita el portal. Elige y registra la ubicación de datos mostrada durante el primer aprovisionamiento; no supongas que se puede cambiar después. Esperado: aparecen las experiencias de incidentes, alertas, Advanced Hunting y Action Center. |
| Defender for Endpoint P2 | [Configuración avanzada de puntos de conexión](https://security.microsoft.com/securitysettings/endpoints/advancedfeatures) | MDE P2 incluido en E5; para acciones, RBAC de Defender y ámbito de grupo de dispositivo apropiado. | Windows 11 cliente compatible en ediciones admitidas y soportadas. XDR-WS01 debe aparecer incorporado y con estado del sensor activo. |
| Incorporación Windows 11 | [Incorporación](https://security.microsoft.com/securitysettings/endpoints/onboarding) > Windows cliente > **Script local (hasta 10 dispositivos)** | Security Administrator/acceso completo a MDE para descargar el paquete y administrador local de Windows para ejecutarlo. | Script local documentado para hasta 10 dispositivos. Esperado: dispositivo en inventario y telemetría reciente. |
| Live Response | [Características avanzadas](https://security.microsoft.com/securitysettings/endpoints/advancedfeatures); [Inventario de dispositivos](https://security.microsoft.com/machines?category=all-devices) > XDR-WS01 | MDE P2; permiso **Manage portal settings** para habilitar la función y RBAC de Live Response básico/avanzado para las operaciones concretas. | Windows 11 es compatible. Esperado: sesión conectada; comandos autorizados disponibles. La carga/ejecución de scripts requiere permisos avanzados y puede requerir permitir scripts sin firma. |
| Advanced Hunting | [Búsqueda avanzada](https://security.microsoft.com/v2/advanced-hunting) | RBAC de Defender: **Security operations > Security data > Security data basics (read)** para alertas; **Security operations > Raw data > Email & collaboration metadata (read)** para tablas de correo. El acceso a endpoint también depende de RBAC MDE. | Consulta datos que existan; retención nativa documentada de hasta 30 días. Esperado: las tablas y columnas aparecen en el panel **Esquema** y devuelven filas solo si hubo actividad y se ingirió. |
| Defender for Office 365 P2 / Threat Explorer | [Threat Explorer](https://security.microsoft.com/threatexplorerv3); políticas en [Anti-spam](https://security.microsoft.com/antispam) | MDO P2 incluido en E5 y asignado a cada buzón del caso. RBAC unificado: lectura de metadatos de correo; para purgar, **Email & collaboration advanced actions (manage)**. Los permisos de Exchange Online PowerShell se asignan por separado. | Threat Explorer es capacidad de Plan 2; Plan 1 ofrece Real-time detections. Esperado: mensajes de usuarios licenciados visibles según filtros/retención. La purga requiere permiso de acción y puede quedar pendiente en Action Center. |
| Entra ID Protection | [Usuarios en riesgo](https://entra.microsoft.com/#view/Microsoft_AAD_IAM/IdentityProtectionMenuBlade/~/RiskyUsers); [Detecciones de riesgo](https://entra.microsoft.com/#view/Microsoft_AAD_IAM/IdentityProtectionMenuBlade/~/RiskDetections) | Entra ID P2 incluido en E5. Global Reader es el rol menos privilegiado documentado para informes de riesgo; Conditional Access Administrator para crear/editar políticas; Security Administrator para confirmar compromiso vía API Graph. | Riesgo y detecciones se muestran si el servicio identifica o un administrador establece el estado. Esperado: los informes representan el estado real, sin asumir cinco detecciones automáticas. |
| Microsoft Graph PowerShell | [Instalación oficial](https://learn.microsoft.com/en-us/powershell/microsoftgraph/installation); PowerShell Gallery | PowerShell 7.x recomendado; consentimiento para los scopes delegados usados por el script. `IdentityRiskyUser.ReadWrite.All` y `User.ReadWrite.All` son permisos de alto impacto. | Windows PowerShell 5.1 también tiene soporte documentado con prerrequisitos. Esperado: `Get-MgContext` muestra el tenant, cuenta y scopes autorizados correctos. |
| Exchange Online PowerShell | [Conexión oficial](https://learn.microsoft.com/en-us/powershell/exchange/connect-to-exchange-online-powershell); [EAC](https://admin.exchange.microsoft.com) | ExchangeOnlineManagement y autenticación moderna/MFA. Para reglas de flujo, rol **Transport Rules** o rol Exchange que lo contenga; permisos de políticas salientes y buzón según cmdlet. | Exchange Online PowerShell usa conexiones REST en versiones actuales y admite Windows PowerShell 5.1/PowerShell 7 según versión del módulo. Esperado: `Get-ConnectionInformation` muestra la conexión al tenant y los cmdlets disponibles según RBAC. |

Para administrar permisos unificados de Defender, el portal es [https://security.microsoft.com/mtp_roles](https://security.microsoft.com/mtp_roles). La cuenta debe tener Security Administrator para el acceso inicial y administración de RBAC unificado. El modelo unificado es el predeterminado para nuevas organizaciones de Defender for Office 365 P2 desde julio de 2026; no sigas instrucciones de roles heredados si el tenant ya utiliza RBAC unificado.

### 3.5 Aprovisionar Microsoft Defender XDR

1. Confirma la licencia elegible y el rol Security Administrator de `analista.xdr`.
2. Abre el [portal de Microsoft Defender](https://security.microsoft.com) e inicia sesión en el tenant que se preparará.
3. Abre [Incidentes](https://security.microsoft.com/incidents) o [Búsqueda avanzada](https://security.microsoft.com/v2/advanced-hunting). Si Defender XDR no está aprovisionado, la visita de un usuario elegible inicia el aprovisionamiento; sigue la pantalla y registra la ubicación de datos indicada.
4. Espera a que carguen las experiencias de incidentes, alertas, Advanced Hunting y Action Center. Si no aparecen, comprueba licencias, permisos, aprovisionamiento y disponibilidad regional antes de crear datos.
5. No actives Microsoft Sentinel ni crees un workspace para este taller. Sentinel/ISOC es opcional y no es requisito para las cinco prácticas base.

## 4. Crear e incorporar XDR-WS01

### 4.1 Crear la VM

1. Crea una VM Windows 11 compatible con 2 vCPU, 8 GB de RAM y al menos 80 GB de disco recomendado.
2. Usa una cuenta local de administración controlada por el instructor; aplica actualizaciones de Windows y reinicia hasta que no haya actualizaciones pendientes.
3. Comprueba que Microsoft Defender Antivirus está activo en **Seguridad de Windows > Protección contra virus y amenazas**. No instales otro antivirus que ponga Defender en modo pasivo.
4. Asigna el nombre del dispositivo `XDR-WS01` y reinicia. Confirma el nombre con:

   ```powershell
   $env:COMPUTERNAME
   ```

5. Mantén la VM apagada o con inicio de sesión restringido fuera de las prácticas; no publiques la IP ni habilites acceso remoto desde Internet.

### 4.2 Descargar y ejecutar el paquete de incorporación

La incorporación mediante script local es adecuada para un laboratorio de hasta 10 dispositivos. No reutilices paquetes de otro tenant.

1. En un navegador, abre [https://security.microsoft.com](https://security.microsoft.com) e inicia sesión como `analista.xdr@[TENANT].onmicrosoft.com` con permiso de **Security Administrator** o acceso completo equivalente a Defender for Endpoint.
2. Ve directamente a [https://security.microsoft.com/securitysettings/endpoints/onboarding](https://security.microsoft.com/securitysettings/endpoints/onboarding). Si navegas por el portal, la ruta oficial actual es **Sistema > Configuración > Puntos de conexión > Administración de dispositivos > Incorporación**. La opción **Puntos de conexión > Administración de configuración > Panel** que aparece en algunas navegaciones abre otra sección; no es la página de incorporación.
3. En **Seleccionar sistema operativo para iniciar el proceso de incorporación**, selecciona el grupo de versiones que incluya Windows 11; **no** selecciones la opción general **Windows**, que abre el flujo distinto de Defender deployment tool.
4. En **Tipo de conectividad**, si el selector aparece, elige **Estándar** salvo que la red del laboratorio ya esté preparada para **Streamlined** y sus prerrequisitos oficiales.
5. En **Método de implementación**, selecciona **Script local (hasta 10 dispositivos)** y luego **Descargar paquete de incorporación**. El ZIP esperado es `GatewayWindowsDefenderATPOnboardingPackage.zip`.
6. Copia el ZIP de forma segura a XDR-WS01, extráelo en una carpeta local y confirma que contiene `WindowsDefenderATPLocalOnboardingScript.cmd`.
7. Inicia sesión en Windows con una cuenta de administrador local. Abre **Símbolo del sistema > Ejecutar como administrador**, cambia a la carpeta extraída y ejecuta:

   ```cmd
   WindowsDefenderATPLocalOnboardingScript.cmd
   ```

8. Cuando aparezca **Press any key to continue...**, pulsa una tecla y espera a que el procedimiento termine. Reinicia si el paquete o el dispositivo lo solicita.
9. En el portal, abre [Inventario de dispositivos](https://security.microsoft.com/machines?category=all-devices), busca `XDR-WS01` y abre su página.
10. Confirma que el dispositivo figura incorporado, con estado del sensor **Activo** y actividad reciente. La primera aparición puede tardar varios minutos; la conectividad o el estado apagado pueden retrasar la telemetría.

**Prueba de antivirus y sensor:**

- Para probar Microsoft Defender Antivirus, usa únicamente el archivo de prueba EICAR del apartado 8.3 y confirma la detección en **Seguridad de Windows > Protección contra virus y amenazas > Historial de protección**.
- Para validar MDE, comprueba el estado del sensor, la última actividad, Device Timeline y la llegada de telemetría de XDR-WS01 en Advanced Hunting. No afirmes que EICAR genera necesariamente una alerta XDR o que equivale a una prueba EDR completa.
- La página Microsoft Learn **Run a detection test** consultada enumera sistemas Windows Server para ese procedimiento y no enumera Windows 11 cliente. Por ello, no ejecutes en Windows 11 el comando de detección de servidor como si estuviera certificado para este escenario.

**Crear el ámbito de dispositivo:** en [Grupos de dispositivos](https://security.microsoft.com/securitysettings/endpoints/machine_groups), selecciona **Agregar grupo de dispositivos**. En **General**, introduce `XDR-Lab-Dispositivos`, selecciona **Nivel de remediación: Sin respuesta automatizada** y añade la descripción. En **Dispositivos**, crea una regla para `XDR-WS01`. Si preparas XDR-WS02, agrega una regla independiente para ese equipo. En **Vista previa de dispositivos**, confirma que aparecen exactamente los dispositivos seleccionados: solo XDR-WS01 en la modalidad base, o ambos en la modalidad de dos dispositivos. En **Acceso de usuario**, agrega `GRP-XDR-Lab-Operadores` y `GRP-XDR-Lab-Lectores`; selecciona **Enviar**. Espera la propagación y verifica el grupo antes de asignarlo a indicadores o roles RBAC.

### 4.3 Crear e incorporar XDR-WS02 (opcional)

Realiza estos pasos solo si seleccionaste la modalidad de dos dispositivos. Si no, omite la sección.

1. Confirma con el administrador que las licencias y el alcance de Defender permiten incorporar el segundo dispositivo.
2. Crea una segunda VM Windows 11 admitida y actualizada. No clones una VM que ya está incorporada sin seguir el procedimiento de preparación de imagen de Microsoft.
3. Antes de incorporarla, asigna el nombre `XDR-WS02` y reinicia. Confirma el nombre con `$env:COMPUTERNAME`.
4. Incorpora XDR-WS02 con el paquete generado para el mismo tenant del laboratorio. No uses el paquete de otro tenant.
5. Confirma en [Inventario de dispositivos](https://security.microsoft.com/machines?category=all-devices) que aparece con sensor activo y actividad reciente.
6. Agrega XDR-WS02 al grupo de dispositivos `XDR-Lab-Dispositivos` y verifica la vista previa.
7. Anota qué usuario inició sesión durante cada actividad. No supongas que Bruno es el usuario del equipo; confirma la asociación en la telemetría.

Si no puedes confirmar incorporación, sensor y telemetría, no uses XDR-WS02 como evidencia en las prácticas.

### 4.4 Errores de incorporación

Si el dispositivo no aparece:

1. Comprueba Internet, hora del sistema, nombre del equipo y que el paquete corresponda al tenant correcto.
2. Espera hasta una hora antes de concluir que falló; revisa **Visor de eventos > Registros de Windows > Aplicación** y busca el origen `WDATPOnboarding`.
3. En PowerShell elevado, consulta:

   ```powershell
   Get-Service Sense
   ```

4. Si el servicio no está en ejecución o el registro de incorporación muestra error, sigue el diagnóstico oficial de incorporación; no borres manualmente claves de registro ni ejecutes paquetes de offboarding.
5. Confirma que no haya un paquete de otro tenant, una directiva que deshabilite el sensor/antivirus o una restricción de proxy. Repite la incorporación solo después de corregir la causa.

## 5. Configurar Defender for Endpoint, Live Response e indicadores

### 5.1 Activar Live Response

1. Inicia sesión en el [portal de Microsoft Defender](https://security.microsoft.com) como administrador de seguridad.
2. Abre [Características avanzadas de puntos de conexión](https://security.microsoft.com/securitysettings/endpoints/advancedfeatures). Si la URL redirige al inicio, navega por **Sistema > Configuración > Puntos de conexión > Características avanzadas**.
3. Activa **Live response** y selecciona **Guardar preferencias**.
4. En RBAC unificado de Defender, concede únicamente a la cuenta/rol del ejercicio la capacidad de iniciar sesiones y los comandos necesarios. Separa comandos básicos de avanzados; no otorgues permisos de ejecución a la cuenta lectora.
5. Abre el [Inventario de dispositivos](https://security.microsoft.com/machines?category=all-devices), selecciona XDR-WS01 y elige **Iniciar sesión de respuesta en vivo**. Confirma que la consola llega a estado conectado y ejecuta `help`, `processes` y `scheduledtasks`.
6. Cierra la sesión con **Desconectar sesión**. La sesión debe quedar registrada y el equipo debe continuar incorporado.

### 5.2 Scripts de Live Response

El script `Get-XdrLabTriage.ps1` consulta artefactos y, en modo `Eliminar`, quita una tarea llamada `XdrLabUpdater`. Antes de cargarlo:

1. Abre el archivo del repositorio y revisa que coincida con la versión aprobada por el instructor.
2. Confirma que el operador tiene permiso avanzado de Live Response. Habilita **Live response unsigned script execution** solo si el script aprobado no está firmado y la actividad fue autorizada. Abre [Características avanzadas de puntos de conexión](https://security.microsoft.com/securitysettings/endpoints/advancedfeatures), activa la opción y selecciona **Guardar preferencias**.
3. Limita la capacidad de ejecutar scripts a los operadores autorizados. En la sesión, carga el archivo a la biblioteca, verifica con `library` que aparece y ejecútalo primero con `-Modo Revisar`.
4. Comprueba el resultado antes de ejecutar `-Modo Eliminar`. La eliminación de la tarea es intencional; conserva los archivos de evidencia hasta que se descargue el paquete.
5. Desactiva **Live response unsigned script execution** al acabar la práctica. Si falla la firma, no habilites la ejecución global de scripts de Windows ni utilices `ExecutionPolicy Bypass` en toda la máquina.

La ejecución de scripts sin firmar aumenta la exposición; la característica de servidores es opcional y no se necesita para XDR-WS01.

### 5.3 Protección de red e indicadores

Para bloquear indicadores personalizados se necesita habilitar **Custom network indicators**, tener Microsoft Defender Antivirus activo, protección basada en la nube y **Network Protection** en modo bloqueo.

1. Abre [Características avanzadas de puntos de conexión](https://security.microsoft.com/securitysettings/endpoints/advancedfeatures), activa **Custom network indicators** y selecciona **Guardar preferencias**.
2. En XDR-WS01, abre PowerShell como administrador y consulta:

   ```powershell
   Get-MpPreference | Select-Object EnableNetworkProtection
   ```

3. Si está deshabilitado y el dispositivo no está controlado por una política organizacional, habilita Network Protection en bloqueo con la política de endpoint aprobada. Para una VM desechable de laboratorio, el cmdlet documentado es:

   ```powershell
   Set-MpPreference -EnableNetworkProtection Enabled
   ```

4. Verifica de nuevo con `Get-MpPreference`. No desactives la protección antivirus para que pase un indicador.
5. Para crear el indicador, abre [Indicadores de puntos de conexión](https://security.microsoft.com/securitysettings/endpoints/indicators). Selecciona **Agregar elemento > Direcciones IP o URL/Dominios**. En **Indicador**, introduce el dominio de laboratorio exacto y una expiración corta; en **Acción**, selecciona **Bloquear**; en **Ámbito**, `XDR-Lab-Dispositivos` (o todos los dispositivos solo si el tenant está dedicado al curso). Escribe `XDR-LAB campaña nómina` en la descripción, revisa **Resumen** y selecciona **Guardar**.
6. Comprueba la entrada en la lista de indicadores. La aplicación puede tardar; Microsoft indica que normalmente ocurre en menos de dos horas, aunque puede tardar hasta 48 horas. Prueba solo el dominio controlado por el instructor.

Con navegadores distintos de Edge, el bloqueo de dominios puede depender de Network Protection y de condiciones de QUIC/Encrypted Client Hello. Para la práctica, usa Edge o confirma esos prerrequisitos; no interpretes una conexión TCP registrada como prueba de que el contenido web se permitió.

## 6. Preparar Exchange Online y el correo

### 6.1 Confirmar buzones y acceso

1. Abre [Buzones de Exchange](https://admin.exchange.microsoft.com/#/mailboxes) con `analista.xdr` cuando tenga el rol de Exchange necesario.
2. Busca a los cinco usuarios y confirma que cada uno tiene un buzón activo.
3. En un tenant de envío separado, crea o valida un buzón remitente de laboratorio, por ejemplo `nomina@[TENANT-EXT].onmicrosoft.com`. Asígnale la licencia de Exchange necesaria para el buzón. Dirige la campaña solo a las cinco cuentas del caso. La única excepción de destinatario externo es el buzón de pruebas controlado por el instructor usado en la prueba de reenvío de Carla en la sección 6.3; no uses direcciones personales ni envíes datos reales.
4. Instala/actualiza Exchange Online PowerShell según Microsoft Learn y conecta con autenticación moderna:

   ```powershell
   Connect-ExchangeOnline -UserPrincipalName "analista.xdr@[TENANT].onmicrosoft.com"
   Get-ConnectionInformation
   ```

5. Confirma que la conexión pertenece al tenant esperado. Para revisar reglas de flujo, la cuenta necesita el rol **Transport Rules** o un rol Exchange que incluya esa administración. Para cambios de política, aplica los permisos Exchange/Defender correspondientes. No uses Global Administrator como primera opción.

Para Threat Explorer, abre [https://security.microsoft.com/threatexplorerv3](https://security.microsoft.com/threatexplorerv3). Deben estar licenciados los usuarios cuyos mensajes se investigan. En RBAC unificado, el workload **Defender for Office 365** debe estar **Active**. Asigna **Security operations > Raw data > Email & collaboration > Email & collaboration metadata (Read)** para consultar datos/encabezados; añade **Email & collaboration content (Read)** solo para vista previa/descarga. Para remediar correo, concede **Security operations > Security data > Email & collaboration advanced actions (Manage)**. Selecciona el origen de datos **Microsoft Defender for Office 365** en la asignación. Si RBAC unificado no está activo, la alternativa de lectura es **Security Reader** y para vista previa/purga se requieren los roles de Email & collaboration **Preview**/**Search and Purge**, respectivamente. Exchange Online PowerShell usa RBAC separado. Comprueba el acceso antes de la clase; lectura no autoriza purgar.

### 6.2 Protección y entrega de la campaña

La regla `SCL -1` y el dominio externo permitido de la versión anterior del Setup omitían controles de correo para todo un dominio remitente. **No los crees.** Microsoft advierte que no se deben usar reglas de flujo para omitir filtrado en simulaciones de phishing; SCL -1 solicita omitir la mayoría del filtrado y las listas de permitidos amplias aumentan el riesgo.

Para revisar si una configuración heredada existe, conecta a Exchange Online y ejecuta primero comandos de solo lectura:

```powershell
Get-TransportRule |
    Format-Table Name, State, Priority, SenderDomainIs, SentTo, SetSCL
Get-TransportRule |
    Where-Object { $_.SetSCL -eq -1 } |
    Format-List Name, State, Priority, SenderDomainIs, SentTo, SetSCL
Get-HostedContentFilterPolicy |
    Format-List Name, AllowedSenderDomains, AllowedSenders
```

Si aparece la regla `XDR-LAB Proveedor prioritario`, guarda sus valores en la bitácora y, solo en el tenant de laboratorio, deshabilita y elimina ese nombre exacto:

```powershell
Disable-TransportRule -Identity "XDR-LAB Proveedor prioritario" -Confirm:$false
Remove-TransportRule -Identity "XDR-LAB Proveedor prioritario" -Confirm:$false
```

Si `AllowedSenderDomains` contiene el dominio externo exacto que se había agregado para el caso, retira solo ese valor de la política `Default`:

```powershell
Set-HostedContentFilterPolicy -Identity Default `
    -AllowedSenderDomains @{Remove="[TENANT-EXT].onmicrosoft.com"}
```

Ejecuta cada bloque únicamente si el objeto/valor existe; si no, registra **no configurado**. Vuelve a ejecutar los comandos `Get-` para confirmar que no quedan objetos del caso. No elimines reglas ni dominios permitidos de terceros.

Para modificar **Advanced delivery**, se requiere en RBAC unificado **Authorization and settings > Security settings > Core security settings (Manage)** (o **Read** para consultar). Con el modelo heredado, la configuración requiere los roles **Security Administrator** de Email & collaboration y **Organization Management** de Exchange Online; para solo lectura, **Global Reader** o **Security Reader** en Email & collaboration y **View-Only Organization Management** en Exchange. No concedas esos roles más amplios de lo necesario.

Usa una de estas opciones:

- **Preferida:** envía la campaña segura sin lista de permitidos ni SCL -1. Comprueba en Threat Explorer si llegó a bandeja, correo no deseado o cuarentena; la ubicación real es el resultado del ejercicio.
- **Solo si se necesita la excepción de simulación y el origen cumple los requisitos:** en el portal Defender, abre [Advanced delivery](https://security.microsoft.com/advanceddelivery) > pestaña **Phishing simulation** > **Add**. Obtén primero de una prueba de correo los valores de encabezado para el dominio `MAIL FROM` o dominio DKIM y la IP pública de envío. Introduce el dominio y la IP exactos, selecciona **Agregar/Guardar** y revisa la entrada. No uses un rango de IP compartido amplio. Para simulaciones de phishing por correo no se requiere agregar URL en **Simulation URLs to allow**; esa opción aplica a URL en simulaciones no basadas en correo. Microsoft documenta que los mensajes reconocidos como simulación no activan alertas/incidentes de simulación y tienen tratamiento especial en Safe Links/AIR. **No uses esta excepción como evidencia de que se generó una alerta de phishing.**

Si el tenant externo no tiene un origen/IP dedicado o no se pueden validar los encabezados, no configures Advanced Delivery. Continúa con el envío normal y registra el resultado observado. La llegada a bandeja y la generación de clic/alerta no están garantizadas.

> **Configuración recomendada:** la preparación segura no incluye la regla activa `XDR-LAB Proveedor prioritario` ni `AllowedSenderDomains` para el dominio completo. La Práctica 3 revisa esos elementos solo si existen. No marques una excepción como creada si no fue configurada.

### 6.3 Crear una regla de reenvío controlada para Carla

El reenvío externo solo se utiliza en el tenant aislado, con destino propiedad del instructor y mensaje de prueba sin información real. Esta es la excepción autorizada a la restricción de envío de la sección 6.1; no uses otros destinatarios externos.

1. Confirma el destino externo exacto del instructor, por ejemplo `[BUZON-EXTERNO-INSTRUCTOR]`; no uses una dirección personal del participante.
2. En Exchange Online PowerShell, revisa primero las políticas salientes y las reglas de Carla:

   ```powershell
   Get-HostedOutboundSpamFilterPolicy |
       Format-Table Name, AutoForwardingMode
   Get-InboxRule -Mailbox "carla.rios@[TENANT].onmicrosoft.com" |
       Format-List Name, Enabled, ForwardTo, RedirectTo, ForwardAsAttachmentTo
   ```

3. Si la regla del caso no existe, créala únicamente para Carla:

   ```powershell
   New-InboxRule -Mailbox "carla.rios@[TENANT].onmicrosoft.com" `
       -Name "Sincronizacion" `
       -ForwardTo "[BUZON-EXTERNO-INSTRUCTOR]"
   ```

4. Verifica con `Get-InboxRule` que `ForwardTo` contiene solo el destino aprobado.
5. Al comenzar la actividad de la Práctica 3, elimina la regla de bandeja de entrada y crea una política de salida limitada explícitamente a las cuatro cuentas del lote. No uses `FromMemberOf` con `GRP-XDR-Lote-Riesgo` si ese grupo de Entra no es un grupo de correo habilitado; el parámetro requiere un grupo que Exchange pueda resolver. En Exchange Online PowerShell:

   ```powershell
   Remove-InboxRule -Mailbox "carla.rios@[TENANT].onmicrosoft.com" `
       -Identity "Sincronizacion" -Confirm:$false

   New-HostedOutboundSpamFilterPolicy `
       -Name "XDR-LAB-Reenvio-Externo-Off" `
       -AutoForwardingMode Off `
       -AdminDisplayName "Solo usuarios del laboratorio XDR"

   New-HostedOutboundSpamFilterRule `
       -Name "XDR-LAB-Reenvio-Externo-Off" `
       -HostedOutboundSpamFilterPolicy "XDR-LAB-Reenvio-Externo-Off" `
       -From @(
           "ana.mora@[TENANT].onmicrosoft.com",
           "bruno.diaz@[TENANT].onmicrosoft.com",
           "carla.rios@[TENANT].onmicrosoft.com",
           "diego.luna@[TENANT].onmicrosoft.com"
       ) `
       -Priority 0 `
       -Enabled $true
   ```

6. Valida política y regla:

   ```powershell
   Get-HostedOutboundSpamFilterPolicy -Identity "XDR-LAB-Reenvio-Externo-Off" |
       Format-List Name, AutoForwardingMode
   Get-HostedOutboundSpamFilterRule |
       Where-Object { $_.Name -eq "XDR-LAB-Reenvio-Externo-Off" } |
       Format-List Name, State, Priority, From, FromMemberOf
   Get-InboxRule -Mailbox "carla.rios@[TENANT].onmicrosoft.com" |
       Format-List Name, Enabled, ForwardTo, RedirectTo
   ```

   Resultado esperado: `AutoForwardingMode` es `Off`, la regla está habilitada y apunta a las cuatro cuentas indicadas, y la regla de Carla ya no aparece.

7. Envía un mensaje de prueba sin datos a Carla. Abre [Seguimiento de mensajes de Exchange](https://admin.exchange.microsoft.com/#/messagetrace) para verificar si hubo reenvío o bloqueo. `Get-MessageTraceV2` permite consultar hasta 10 días por consulta; especifica un intervalo corto y revisa UTC. La existencia de `ForwardTo` no demuestra que se entregó un mensaje externo.
8. Desconecta Exchange con:

   ```powershell
   Disconnect-ExchangeOnline -Confirm:$false
   ```

## 7. Microsoft Graph PowerShell y preparación de identidad

### 7.1 Instalar, conectar y comprobar el contexto

En el equipo administrativo, abre PowerShell 7 (recomendado) e instala Microsoft Graph PowerShell si aún no está instalado:

```powershell
Install-Module Microsoft.Graph -Scope CurrentUser -Repository PSGallery
Get-InstalledModule Microsoft.Graph
```

La remediación del recurso `Remediar-Lote.ps1` solicita estos permisos delegados:

```powershell
Connect-MgGraph -Scopes `
    "IdentityRiskyUser.ReadWrite.All", `
    "User.ReadWrite.All", `
    "User.RevokeSessions.All", `
    "GroupMember.Read.All" `
    -NoWelcome
```

1. Inicia sesión solo con la cuenta designada del tenant de laboratorio.
2. Lee el diálogo de permisos antes de aceptar. `User.ReadWrite.All` y `IdentityRiskyUser.ReadWrite.All` permiten cambios amplios; limita el consentimiento y uso al tenant de práctica.
3. Si se requiere consentimiento administrativo, solicita que lo conceda una persona con rol autorizado después de revisar los permisos solicitados. Para consentimiento delegado de Microsoft Graph PowerShell, abre [Aplicaciones empresariales](https://entra.microsoft.com/#view/Microsoft_AAD_IAM/ManagedAppMenuBlade/~/AllApps), busca **Microsoft Graph PowerShell** y ve a **Permisos > Conceder consentimiento de administrador**, siempre que la aplicación esté provisionada. No uses Global Administrator salvo que el rol de consentimiento requerido lo exija y el responsable lo autorice.
4. Comprueba el contexto:

   ```powershell
   Get-MgContext | Select-Object TenantId, Account, Scopes
   ```

   El tenant, la cuenta y los ámbitos deben ser los esperados. Si el contexto apunta a otro tenant, desconecta de inmediato con `Disconnect-MgGraph`.

### 7.2 Simular o establecer riesgo sin falsear detecciones

Microsoft documenta la simulación de **IP anónima** usando Tor Browser y una cuenta de prueba aún no registrada para MFA; el informe puede tardar 10–15 minutos. La detección no está garantizada para cada usuario. No uses cuentas productivas ni Tor fuera del entorno autorizado.

1. Antes de iniciar la política de riesgo de la Práctica 2, selecciona una o más cuentas de laboratorio designadas para la simulación y abre Tor Browser.
2. Ve a [https://myapps.microsoft.com](https://myapps.microsoft.com), inicia sesión solo con las credenciales de laboratorio y cierra la sesión.
3. Abre [Detecciones de riesgo](https://entra.microsoft.com/#view/Microsoft_AAD_IAM/IdentityProtectionMenuBlade/~/RiskDetections) y [Usuarios en riesgo](https://entra.microsoft.com/#view/Microsoft_AAD_IAM/IdentityProtectionMenuBlade/~/RiskyUsers). Filtra por las cuentas del caso y registra tipo, estado, hora y nivel que realmente aparezcan.
4. Espera el intervalo indicado por Microsoft y actualiza la vista. Si no aparece una detección, regístrala como no generada; no inventes una.
5. Para una prueba controlada de política de usuario, el instructor puede confirmar una cuenta de prueba como comprometida: abre [Usuarios en riesgo](https://entra.microsoft.com/#view/Microsoft_AAD_IAM/IdentityProtectionMenuBlade/~/RiskyUsers), selecciona la cuenta de laboratorio y elige **Confirmar usuario comprometido**. Alternativamente, con permiso Graph `IdentityRiskyUser.ReadWrite.All` y rol Security Administrator, confirma un único ID de usuario mediante el endpoint documentado:

   ```powershell
   $userId = "<Object ID de una cuenta de prueba>"
   $body = @{ userIds = @($userId) } | ConvertTo-Json
   Invoke-MgGraphRequest `
       -Method POST `
       -Uri "https://graph.microsoft.com/v1.0/identityProtection/riskyUsers/confirmCompromised" `
       -Body $body `
       -ContentType "application/json"
   ```

   La acción Graph correcta devuelve `204 No Content` y fija el nivel de riesgo alto. Puede permanecer hasta que se remedie o descarte; no es una detección automática. Úsala solo en cuentas de laboratorio, confirma el Object ID antes de ejecutarla y registra quién la ejecutó y cuándo.
6. No marques automáticamente las cinco cuentas como detecciones. La entrada de riesgo de cada usuario debe distinguir entre detección automática, confirmación manual y ausencia de señal.

### 7.3 Probar Microsoft Graph antes de ejecutar remediación

1. Descarga `Capitulo02/recursos/Lote_Cuentas_Riesgo.csv` y `Remediar-Lote.ps1` desde la rama aprobada. Revisa el código antes de ejecución.
2. En el archivo CSV confirma que `GRP-XDR-Lote-Riesgo` contiene solo Ana, Bruno, Carla y Diego. Elena debe permanecer fuera del grupo. El CSV parte con todas las acciones en `Pendiente`; complétalo solo cuando la evidencia esté confirmada y el instructor apruebe esa acción para esa cuenta. En `Motivo`, cita la fuente y hora/ID. No des por ciertas detecciones, clics, dispositivos o reglas que no hayan sido observados.
3. Ejecuta primero el modo de simulación desde la carpeta que contiene los archivos. El script omite filas pendientes, sin evidencia confirmada o sin aprobación individual:

   ```powershell
   .\Remediar-Lote.ps1 -RutaCsv .\Lote_Cuentas_Riesgo.csv -Simular
   ```

4. Revisa la salida y el archivo `Resultado_Lote.csv`. Si aparece una cuenta fuera del lote, detente y corrige el grupo o CSV antes de continuar.
5. Ejecuta la remediación real solo después de revisar la simulación y completar por cuenta la evidencia y aprobación:

   ```powershell
   .\Remediar-Lote.ps1 -RutaCsv .\Lote_Cuentas_Riesgo.csv -Aplicar
   ```

   El parámetro `-Aplicar` es obligatorio para modificar usuarios. Confirma individualmente el resultado por usuario en Entra; no des por exitosa una acción porque el script terminó.
6. Desconecta Graph al finalizar:

   ```powershell
   Disconnect-MgGraph
   ```

## 8. Sembrar los artefactos inocuos del caso

Realiza la preparación al menos un día antes del curso para permitir aprovisionamiento y recopilación; el tiempo exacto de ingestión y cualquier detección varían. Envía mensajes únicamente a los cinco usuarios del laboratorio.

### 8.1 Campaña de correo

1. En el tenant del instructor, crea o usa el buzón remitente autorizado `nomina@[TENANT-EXT].onmicrosoft.com`.
2. Prepara un mensaje individual para `ana.mora`, `bruno.diaz`, `carla.rios`, `diego.luna` y `elena.vega`, con asunto `Actualización de nómina - acción requerida`.
3. En el cuerpo incluye el enlace a una página estática HTTPS controlada por el instructor. La página no debe iniciar sesión, solicitar credenciales, descargar archivos ni ejecutar código.
4. Confirma el dominio/URL y que la página no tenga redirecciones a terceros. Si se usa Advanced Delivery, confirma primero los valores de dominio/IP de envío y sus efectos descritos en 6.2.
5. Envía un mensaje de prueba a una cuenta del tenant. En Threat Explorer y seguimiento de mensajes confirma la ubicación real, remitente, asunto y autenticación. Solo entonces envía los cinco mensajes.
6. En `XDR-WS01`, abre [https://outlook.office.com](https://outlook.office.com) con la cuenta de laboratorio `ana.mora`, localiza el mensaje y selecciona el enlace si su estado lo permite. Registra hora y cuenta; no asumas que se generó evento de clic.
7. Abre [Threat Explorer](https://security.microsoft.com/threatexplorerv3), selecciona un intervalo que cubra el envío y filtra por asunto/dominio. Compara los mensajes con [Búsqueda avanzada](https://security.microsoft.com/v2/advanced-hunting) (`EmailEvents`, `EmailUrlInfo`, `UrlClickEvents`) si las tablas están disponibles. Si no hay fila, registra el hecho y revisa licencia, permisos, tiempo y filtro.

### 8.2 Artefacto local seguro para Live Response

En XDR-WS01, abre PowerShell como administrador local. Este artefacto escribe únicamente una marca de tiempo local; no descarga contenido, no accede a credenciales y no se comunica con la red:

```powershell
New-Item -ItemType Directory -Path C:\XdrLab -Force | Out-Null
Set-Content -Path C:\XdrLab\update.ps1 `
    -Value 'Add-Content -Path C:\XdrLab\update.log -Value (Get-Date -Format s)'
$accion = New-ScheduledTaskAction `
    -Execute "powershell.exe" `
    -Argument "-NoProfile -File C:\XdrLab\update.ps1"
$trigger = New-ScheduledTaskTrigger -AtLogOn
$principal = New-ScheduledTaskPrincipal `
    -UserId "$env:USERDOMAIN\$env:USERNAME" `
    -LogonType Interactive `
    -RunLevel Limited
Register-ScheduledTask `
    -TaskName "XdrLabUpdater" `
    -Action $accion `
    -Trigger $trigger `
    -Principal $principal `
    -Description "XDR-LAB artefacto benigno de laboratorio" `
    -Force
```

No uses ejecución oculta ni `-ExecutionPolicy Bypass`. Verifica la tarea y el archivo:

```powershell
Get-ScheduledTask -TaskName XdrLabUpdater
Get-Item C:\XdrLab\update.ps1
Start-ScheduledTask -TaskName XdrLabUpdater
$limite = (Get-Date).AddSeconds(30)
while (-not (Test-Path C:\XdrLab\update.log) -and (Get-Date) -lt $limite) {
    Start-Sleep -Seconds 1
}
if (Test-Path C:\XdrLab\update.log) {
    Get-Content C:\XdrLab\update.log
} else {
    Get-ScheduledTaskInfo -TaskName XdrLabUpdater
    throw "La tarea no generó update.log en 30 segundos."
}
```

El registro debe mostrar una marca de tiempo ISO-8601. Si no se genera, confirma que el usuario configurado siga conectado y revisa el resultado de la tarea con `Get-ScheduledTaskInfo -TaskName XdrLabUpdater`. Registra que es una tarea creada intencionalmente para el laboratorio. El script de triage debe ejecutarse primero en modo de revisión y solo después, con autorización, en modo de eliminación.

### 8.3 Prueba EICAR

EICAR es un archivo de prueba para antivirus, no malware real. Realiza la prueba solo en XDR-WS01, con la VM aislada del trabajo productivo:

1. Abre el sitio oficial [https://www.eicar.org/download-anti-malware-testfile/](https://www.eicar.org/download-anti-malware-testfile/).
2. Descarga el archivo de prueba estándar. No desactives Defender Antivirus, SmartScreen, protección en la nube ni cuarentena para completar la descarga.
3. Revisa **Seguridad de Windows > Protección contra virus y amenazas > Historial de protección** y registra el nombre de detección, acción y hora.
4. En [Inventario de dispositivos](https://security.microsoft.com/machines?category=all-devices), revisa la página del dispositivo y Device Timeline; consulta el [Centro de actividades](https://security.microsoft.com/action-center) y abre **Historial**. Si aparece una alerta, anótala con el identificador real. Si no aparece, conserva como evidencia el resultado local de Defender Antivirus y el estado del sensor; no afirmes que la alerta XDR se generó.
5. No restaure el archivo de cuarentena ni lo envíe a otro equipo.

## 9. Preparar incidente y comprobar evidencias

Completa esta sección antes de la Práctica 1. Registra el estado observado, incluso si algunas señales o el incidente no se generaron.

### 9.1 Identidades y grupos de riesgo

1. Revisa [Usuarios en riesgo](https://entra.microsoft.com/#view/Microsoft_AAD_IAM/IdentityProtectionMenuBlade/~/RiskyUsers), [Inicios de sesión riesgosos](https://entra.microsoft.com/#view/Microsoft_AAD_IAM/IdentityProtectionMenuBlade/~/RiskySignIns) y [Detecciones de riesgo](https://entra.microsoft.com/#view/Microsoft_AAD_IAM/IdentityProtectionMenuBlade/~/RiskDetections).
2. Anota por separado la señal, riesgo, estado y evidencia por usuario. El envío del correo o la pertenencia al grupo no crea una detección de identidad.
3. Asegúrate de que `elena.vega` está fuera de `GRP-XDR-Lote-Riesgo`. No ejecutes para ella el script de remediación por lote.
4. Antes del curso, no crees las políticas: son una actividad práctica. Confirma que `analista.xdr` tiene Conditional Access Administrator y que el grupo y las cuentas de emergencia están listos.
5. Durante la Práctica 2, crea la política de usuario desde [Directivas de acceso condicional](https://entra.microsoft.com/#view/Microsoft_AAD_ConditionalAccess/ConditionalAccessBlade/~/Policies) > **Nueva directiva**. En **Asignaciones > Usuarios o identidades de carga de trabajo > Incluir**, selecciona **Usuarios y grupos** y únicamente `GRP-XDR-Lote-Riesgo`; en **Excluir**, selecciona las cuentas de emergencia. En **Recursos de destino > Incluir**, selecciona **Todos los recursos**. En **Condiciones > Riesgo de usuario**, configura **Alto**. En **Controles de acceso > Conceder**, selecciona **Conceder acceso > Requerir corrección del riesgo** (Require risk remediation). Conserva **Solo informe** y selecciona **Crear**. Microsoft indica que este control aplica automáticamente **Requerir intensidad de autenticación** y **Frecuencia de inicio de sesión: Cada vez**; no agregues controles incompatibles por suposición.
6. Crea una segunda política separada con las mismas asignaciones y exclusiones: en **Condiciones > Riesgo de inicio de sesión**, selecciona **Medio** y **Alto**; en **Controles de acceso > Conceder**, selecciona **Conceder acceso > Requerir intensidad de autenticación > Autenticación multifactor**; en **Sesión**, selecciona **Frecuencia de inicio de sesión > Cada vez**. Deja **Solo informe** y crea.
7. Abre [Directivas de acceso condicional](https://entra.microsoft.com/#view/Microsoft_AAD_ConditionalAccess/ConditionalAccessBlade/~/Policies) y selecciona **What If**; evalúa Ana con riesgo alto, luego Elena y las cuentas de emergencia. En [Registros de inicio de sesión](https://entra.microsoft.com/#view/Microsoft_AAD_IAM/ActiveDirectoryMenuBlade/~/SignIns) > **Solo informe**, revisa resultados del tráfico real. Antes de activar la política de usuario, confirma que los usuarios de prueba tienen métodos MFA configurados y que las pruebas no afectan a personas fuera del laboratorio.

> **Control vigente:** usa **Requerir corrección del riesgo** para la política de riesgo de usuario alto. Microsoft puede aplicar automáticamente controles asociados. No agregues MFA, cambio de contraseña o frecuencia de inicio de sesión como controles separados salvo que el instructor indique una prueba adicional.

### 9.2 Alertas e incidente XDR

1. Abre [Incidentes de Microsoft Defender](https://security.microsoft.com/incidents) y busca señales relacionadas con los usuarios, el asunto de campaña o XDR-WS01.
2. Inspecciona las alertas y evidencias. No atribuyas a la campaña un evento que solo sea el artefacto de prueba o EICAR.
3. Si hay alertas pertinentes que el portal no agrupó automáticamente, agrúpalas manualmente antes de la Práctica 1 en un incidente llamado `XDR-LAB · Caso Altavista`. Añade la etiqueta `XDR-LAB` solo si está disponible y comprueba qué alertas quedaron asociadas.
4. Si no hay alertas o el portal no permite crear/agrupar el incidente esperado, registra `incidente no generado/no disponible` y conserva consultas, seguimiento de mensajes y datos locales como evidencias separadas. No fabriques alertas, correlaciones ni un incidente vacío para aparentar que el caso está listo.
5. Si el incidente se crea, verifica en sus pestañas **Alertas**, **Recursos/Activos** y **Evidencia y respuesta** el origen y entidades reales. No declares que tiene correo, identidad y dispositivo si falta alguna superficie.
6. El participante podrá usar Advanced Hunting para relacionar datos presentes; que una tabla esté disponible no implica que contenga eventos del caso.

### 9.3 Advanced Hunting

1. Abre [Búsqueda avanzada](https://security.microsoft.com/v2/advanced-hunting).
2. Comprueba que la cuenta tiene permisos de lectura para las tablas que consultará. Los datos de correo, alertas, identidad y endpoint pueden requerir permisos RBAC específicos.
3. Selecciona un intervalo que incluya la preparación; Advanced Hunting usa UTC en consultas. La retención nativa documentada es de hasta 30 días.
4. Ejecuta las consultas incluidas en cada práctica. Si una tabla o columna no está en el esquema, abre el panel **Esquema**, identifica el nombre disponible y registra la diferencia; no sustituyas tablas sin comprobar que el esquema representa los mismos datos.
5. Para la modalidad base, sustituye la lista de dispositivos por `xdr-ws01` y documenta que la consulta no cubre XDR-WS02.

## 10. Checklist por práctica

| Práctica | No iniciar hasta comprobar | Registrar como evidencia |
|---|---|---|
| 1 | Tenant y licencias activos; cinco buzones; XDR-WS01 incorporado; permisos de lectura; campaña preparada. | Incidente y alertas reales, fuentes disponibles y limitaciones. |
| 2 | Entra ID P2; grupo y exclusiones correctos; roles de Conditional Access; consentimiento de Graph si se ejecutará remediación. | What If para Ana, Elena y cuentas de emergencia; modo de política y resultado por cuenta. |
| 3 | Licencias MDO P2; buzones listos; permisos de lectura, purga y Exchange según las acciones previstas; destino externo controlado. | Alcance de Threat Explorer/KQL, excepciones reales y resultado posterior de reenvío/purga. |
| 4 | XDR-WS01 activo; Live Response y RBAC listos; artefactos benignos preparados; aprobación para el script y el aislamiento. | Timeline, salidas, paquete, estado de aislamiento, resultado local de EICAR y alertas reales. XDR-WS02 solo si se preparó. |
| 5 | Informes de P2 a P4 disponibles y autorizaciones para cambios finales. | Acción ejecutada, resultado comprobado y pendiente por cada superficie. |

Para comparar dos dispositivos, provisiona XDR-WS02 según la sección 4.3. Si el curso usa la modalidad base, informa al inicio que no hay segundo endpoint y registra como no aplicables las comparaciones entre equipos.

## 11. Solución de problemas

| Síntoma | Comprobación y acción |
|---|---|
| Una licencia no aparece o un portal no ofrece la función | Revisa [Licencias](https://admin.microsoft.com/Adminportal/Home#/licenses) y [Usuarios activos](https://admin.microsoft.com/Adminportal/Home#/users) > **Licencias y aplicaciones**; confirma que el servicio está habilitado para el usuario y la región. |
| XDR-WS01 no aparece | Confirma paquete del tenant correcto, Windows compatible, privilegios locales, salida de red y eventos `WDATPOnboarding`; vuelve a [Incorporación](https://security.microsoft.com/securitysettings/endpoints/onboarding) y consulta [Solución de problemas de incorporación](https://learn.microsoft.com/en-us/defender-endpoint/troubleshoot-onboarding). |
| El sensor aparece inactivo | Enciende la VM, revisa `Get-Service Sense`, conectividad y estado en el [Inventario de dispositivos](https://security.microsoft.com/machines?category=all-devices). No tomes EICAR como sustituto de la validación del sensor. |
| Live Response no conecta | Comprueba estado activo en el [Inventario de dispositivos](https://security.microsoft.com/machines?category=all-devices), la opción en [Características avanzadas](https://security.microsoft.com/securitysettings/endpoints/advancedfeatures), permisos RBAC de respuesta y conectividad. |
| `run` rechaza el script | Revisa firma/estado de **Live response unsigned script execution**, biblioteca, permisos avanzados y nombre de archivo. Activa la opción solo para el ejercicio autorizado y desactívala después. |
| Advanced Hunting devuelve cero filas | En [Búsqueda avanzada](https://security.microsoft.com/v2/advanced-hunting), amplía el intervalo sin exceder la retención, comprueba UTC, filtros y permiso de tabla, y confirma que el usuario realizó la actividad. Cero filas no prueba que otro endpoint no se conectó. |
| Tabla o columna KQL no existe | Revisa el esquema actual en el portal. Documenta el nombre y disponibilidad reales; no asumas que `EntraIdSignInEvents` y `AADSignInEventsBeta` son intercambiables sin comprobarlo. |
| No aparece riesgo por Tor | Revisa [Detecciones de riesgo](https://entra.microsoft.com/#view/Microsoft_AAD_IAM/IdentityProtectionMenuBlade/~/RiskDetections) y [Usuarios en riesgo](https://entra.microsoft.com/#view/Microsoft_AAD_IAM/IdentityProtectionMenuBlade/~/RiskyUsers), la elegibilidad de la cuenta y su licencia; espera el intervalo publicado por Microsoft y registra que no hubo detección. La confirmación manual es distinta de una detección automática. |
| Graph solicita consentimiento o falla por permisos | Confirma `Get-MgContext`, tenant y scopes; no aceptes permisos que excedan la actividad. Revisa la aplicación en [Aplicaciones empresariales](https://entra.microsoft.com/#view/Microsoft_AAD_IAM/ManagedAppMenuBlade/~/AllApps) y escala el consentimiento al administrador autorizado. |
| Exchange PowerShell deniega un cmdlet | Revisa rol Exchange/RBAC requerido y `Get-ConnectionInformation`; abre [Seguimiento de mensajes](https://admin.exchange.microsoft.com/#/messagetrace) como alternativa para verificar entregas si el cmdlet de la versión instalada no existe. |
| La campaña llega a correo no deseado/cuarentena | Registra la ubicación real y revisa [Threat Explorer](https://security.microsoft.com/threatexplorerv3) y autenticación. No añadas un bypass amplio ni desactives protección para forzar entrega. |
| No se observa reenvío de Carla | Comprueba `Get-InboxRule`, `AutoForwardingMode`, alcance de la regla saliente y [Seguimiento de mensajes](https://admin.exchange.microsoft.com/#/messagetrace). La existencia de `ForwardTo` no demuestra que se envió externamente. |
| El indicador todavía no bloquea | Comprueba característica avanzada, modo bloqueo de Network Protection, versión de Defender y el ámbito del dispositivo; permite la propagación documentada, hasta 48 horas. |
| No aparece incidente multidominio | Comprueba primero si hay alertas reales en cada servicio y permisos. Registra la falta de correlación; no agrupes señales inexistentes. |

## 12. Cierre y reversión del laboratorio

Al finalizar el curso:

1. Desconecta Graph y Exchange Online PowerShell.
2. Desactiva la ejecución de scripts sin firmar y cualquier característica temporal que no sea necesaria.
3. Elimina las entradas de Advanced Delivery, indicadores y reglas de transporte que se hayan creado para la sesión.
4. Confirma la eliminación de la regla `Sincronizacion` de Carla y conserva o elimina la política de reenvío según el diseño de reinicio del tenant.
5. Elimina la tarea `XdrLabUpdater` y la carpeta `C:\XdrLab` después de que el instructor haya recogido la evidencia requerida.
6. Libera XDR-WS01 del aislamiento solo tras la aprobación del instructor y una verificación registrada. Si la VM se conserva para otro grupo, restablécela desde una imagen limpia; no reutilices una identidad comprometida sin saneamiento.
7. Revoca roles temporales, permisos Graph y sesiones que ya no se requieran. Antes de retirar consentimiento, revisa qué aplicación y usuarios lo usan; no revoques indiscriminadamente el consentimiento delegado del registro empresarial **Microsoft Graph PowerShell**, porque puede afectar a otros administradores del tenant. Elimina solo los consentimientos de aplicaciones creadas para el laboratorio cuando se haya confirmado que no tienen dependencias. No elimines una cuenta de emergencia ni una política sin validar el procedimiento de recuperación del tenant.
8. Registra fecha, tenant, responsable, elementos limpiados y pendientes. No marques como resuelto el incidente si quedan verificaciones críticas abiertas.

## Checklist final del instructor

- [ ] Un tenant aislado Microsoft 365 E5 por participante; licencias asignadas y servicios verificados.
- [ ] Usuarios del caso y grupos de seguridad para el lote, laboratorio, operadores y lectores creados y comprobados.
- [ ] `analista.xdr`, `operador.soc`, `lector.soc` y cuentas de emergencia con roles revisados y de mínimo privilegio.
- [ ] XDR-WS01 creado, actualizado, incorporado al tenant correcto y con sensor activo.
- [ ] Modalidad de un endpoint comunicada; XDR-WS02 opcional disponible si se requieren comparaciones en vivo.
- [ ] Defender for Endpoint P2, Live Response y RBAC comprobados; ejecución de scripts sin firma solo temporal si es necesaria.
- [ ] Advanced Hunting accesible y consultas verificadas contra el esquema y datos reales.
- [ ] Buzones activos; campaña externa segura y dirigida solo a cuentas del laboratorio.
- [ ] No se habilitó el antiguo bypass general `SCL -1` ni se permitió todo el dominio remitente.
- [ ] Reenvío de Carla limitado al buzón externo controlado y verificado mediante seguimiento.
- [ ] Artefacto benigno creado; prueba EICAR ejecutada solo en XDR-WS01 y anotada como prueba antivirus.
- [ ] Estado de riesgo por usuario registrado, distinguiendo detección automática y confirmación manual.
- [ ] Incidente solo declarado si existe evidencia real; limitaciones y alertas ausentes registradas.
- [ ] Credenciales entregadas por canal seguro; plan de limpieza y restauración comunicado.

## Referencias oficiales consultadas

Documentación consultada el **20 de diciembre de 2026**. Las páginas de Microsoft Learn se actualizan con independencia de este documento; vuelve a comprobar sus rutas y nombres de opciones antes de cada curso.

### Licencias y productos

- [Prerrequisitos de Microsoft Defender XDR](https://learn.microsoft.com/en-us/defender-xdr/prerequisites)
- [¿Qué es Microsoft Defender XDR?](https://learn.microsoft.com/en-us/defender-xdr/microsoft-365-defender)
- [Microsoft Defender for Endpoint y planes](https://learn.microsoft.com/en-us/defender-endpoint/microsoft-defender-endpoint)
- [Requisitos mínimos de Defender for Endpoint](https://learn.microsoft.com/en-us/defender-endpoint/minimum-requirements)
- [Defender for Office 365 Plan 1 y Plan 2](https://learn.microsoft.com/en-us/defender-office-365/mdo-about)
- [Entra ID Protection: capacidades, roles y licencias](https://learn.microsoft.com/en-us/entra/id-protection/overview-identity-protection)
- [Prerrequisitos del sensor de Defender for Identity](https://learn.microsoft.com/en-us/defender-for-identity/deploy/prerequisites-sensor-version-2)

### Endpoint y hunting

- [Incorporar Windows cliente con un script local](https://learn.microsoft.com/en-us/defender-endpoint/configure-endpoints-script)
- [Incorporar dispositivos Windows cliente](https://learn.microsoft.com/en-us/defender-endpoint/onboard-client)
- [Solucionar problemas de incorporación](https://learn.microsoft.com/en-us/defender-endpoint/troubleshoot-onboarding)
- [Prueba de detección para dispositivos incorporados](https://learn.microsoft.com/en-us/defender-endpoint/run-detection-test)
- [Configurar características avanzadas](https://learn.microsoft.com/en-us/defender-endpoint/advanced-features)
- [Live Response](https://learn.microsoft.com/en-us/defender-endpoint/live-response)
- [RBAC y roles de Defender for Endpoint](https://learn.microsoft.com/en-us/defender-endpoint/user-roles)
- [Advanced Hunting: acceso, datos y límites](https://learn.microsoft.com/en-us/defender-xdr/advanced-hunting-overview)
- [Crear indicadores de IP, URL y dominio](https://learn.microsoft.com/en-us/defender-endpoint/indicator-ip-domain)
- [Crear y administrar grupos de dispositivos](https://learn.microsoft.com/en-us/defender-endpoint/machine-groups)
- [Centro de actividades de Defender XDR](https://learn.microsoft.com/en-us/defender-xdr/m365d-action-center)
- [Administrar RBAC unificado de Defender](https://learn.microsoft.com/en-us/defender-xdr/manage-rbac)
- [Crear roles personalizados de Defender](https://learn.microsoft.com/en-us/defender-xdr/create-custom-rbac-roles)
- [Permisos RBAC unificado](https://learn.microsoft.com/en-us/defender-xdr/custom-permissions-details)
- [Activar RBAC unificado](https://learn.microsoft.com/en-us/defender-xdr/activate-defender-rbac)
- [Archivo de prueba EICAR](https://www.eicar.org/download-anti-malware-testfile/)

### Identidad, Graph y correo

- [Simular detecciones de riesgo en Entra ID Protection](https://learn.microsoft.com/en-us/entra/id-protection/howto-identity-protection-simulate-risk)
- [Configurar políticas de riesgo](https://learn.microsoft.com/en-us/entra/id-protection/howto-identity-protection-configure-risk-policies)
- [Confirmar riesgo comprometido mediante Microsoft Graph](https://learn.microsoft.com/en-us/graph/api/riskyuser-confirmcompromised?view=graph-rest-1.0)
- [Instalar Microsoft Graph PowerShell](https://learn.microsoft.com/en-us/powershell/microsoftgraph/installation)
- [Conceder consentimiento de administrador](https://learn.microsoft.com/en-us/entra/identity/enterprise-apps/grant-admin-consent)
- [Conectarse a Exchange Online PowerShell](https://learn.microsoft.com/en-us/powershell/exchange/connect-to-exchange-online-powershell)
- [Módulo Exchange Online PowerShell](https://learn.microsoft.com/en-us/powershell/exchange/exchange-online-powershell-v2)
- [Reglas de flujo de correo de Exchange Online](https://learn.microsoft.com/en-us/exchange/security-and-compliance/mail-flow-rules/mail-flow-rules)
- [SCL y reglas de flujo](https://learn.microsoft.com/en-us/exchange/security-and-compliance/mail-flow-rules/use-rules-to-set-scl)
- [Advanced Delivery para simulaciones no Microsoft](https://learn.microsoft.com/en-us/defender-office-365/advanced-delivery-policy-configure)
- [Políticas antispam](https://learn.microsoft.com/en-us/defender-office-365/anti-spam-policies-configure)
- [Protección contra reenvío de correo saliente](https://learn.microsoft.com/en-us/defender-office-365/outbound-spam-protection-about)
- [Threat Explorer y detecciones en tiempo real](https://learn.microsoft.com/en-us/defender-office-365/threat-explorer-real-time-detections-about)
- [Microsoft Sentinel en el portal de Defender](https://learn.microsoft.com/en-us/azure/sentinel/microsoft-sentinel-defender-portal)

## Registro de preparación

| Fecha | Identificador del tenant (no secreto) | Instructor | Estado/observaciones |
|---|---|---|---|
| | | | |
