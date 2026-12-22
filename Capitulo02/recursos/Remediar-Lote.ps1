<#
.SYNOPSIS
    XDR-LAB · Práctica 2. Remediación por lote de cuentas en riesgo (solo tenant de pruebas).
.DESCRIPTION
    Lee el CSV del lote y, para cada cuenta que pertenezca al grupo GRP-XDR-Lote-Riesgo,
    tenga evidencia confirmada y cuente con aprobación individual, aplica la decisión:
      BloquearYRestablecer -> deshabilita la cuenta y revoca sus sesiones (la contraseña se restablece en el portal)
      RevocarSesiones      -> revoca las sesiones activas
      DescartarRiesgo      -> descarta el riesgo de usuario en Identity Protection
    Las cuentas sin evidencia, aprobación o pertenencia al grupo se omiten. Los cambios reales
    requieren el parámetro -Aplicar; con -Simular no se modifica nada.
#>
param(
    [Parameter(Mandatory)][string]$RutaCsv,
    [string]$Grupo = "GRP-XDR-Lote-Riesgo",
    [switch]$Simular,
    [switch]$Aplicar
)

$ErrorActionPreference = "Stop"
if ($Simular -and $Aplicar) {
    throw "Usa -Simular o -Aplicar, no ambos."
}
if (-not $Simular -and -not $Aplicar) {
    throw "No se aplicaron cambios. Revisa la simulación y usa -Aplicar solo con autorización."
}

$filas = @(Import-Csv $RutaCsv)
if ($filas.Count -eq 0) { throw "El CSV no contiene filas: $RutaCsv" }
$columnasRequeridas = @("Usuario", "Decision", "EvidenciaConfirmada", "AprobacionInstructor", "Motivo")
foreach ($columna in $columnasRequeridas) {
    if ($filas[0].PSObject.Properties.Name -notcontains $columna) {
        throw "Falta la columna requerida '$columna' en $RutaCsv"
    }
}

Connect-MgGraph -Scopes "IdentityRiskyUser.ReadWrite.All", "User.ReadWrite.All", "User.RevokeSessions.All", "GroupMember.Read.All" -NoWelcome
$dominio = ((Get-MgContext).Account -split "@")[1]

$grupos = @(Get-MgGroup -Filter "displayName eq '$Grupo'")
if ($grupos.Count -ne 1) { throw "Se esperaba exactamente un grupo llamado $Grupo; encontrados: $($grupos.Count)" }
$g = $grupos[0]
$miembros = (Get-MgGroupMember -GroupId $g.Id -All).Id

$resultado = foreach ($fila in $filas) {
    $upn = "$($fila.Usuario)@$dominio"
    if ($fila.Decision -notin @("BloquearYRestablecer", "RevocarSesiones", "DescartarRiesgo")) {
        [pscustomobject]@{ Cuenta = $upn; Decision = $fila.Decision; Motivo = $fila.Motivo; Resultado = "Omitida: decisión pendiente o no reconocida" }
        continue
    }
    if ($fila.EvidenciaConfirmada -ne "SI" -or $fila.AprobacionInstructor -ne "SI" -or [string]::IsNullOrWhiteSpace($fila.Motivo)) {
        [pscustomobject]@{ Cuenta = $upn; Decision = $fila.Decision; Motivo = $fila.Motivo; Resultado = "Omitida: falta evidencia, aprobación individual o referencia en Motivo" }
        continue
    }
    $u = Get-MgUser -UserId $upn -Property Id, UserPrincipalName, AccountEnabled
    if ($miembros -notcontains $u.Id) {
        [pscustomobject]@{ Cuenta = $upn; Decision = $fila.Decision; Motivo = $fila.Motivo; Resultado = "Omitida: fuera del grupo $Grupo" }
        continue
    }
    if ($Simular) {
        [pscustomobject]@{ Cuenta = $upn; Decision = $fila.Decision; Motivo = $fila.Motivo; Resultado = "Simulación: elegible; no se aplicó" }
        continue
    }
    try {
        switch ($fila.Decision) {
            "BloquearYRestablecer" {
                Update-MgUser -UserId $u.Id -AccountEnabled:$false
                Revoke-MgUserSignInSession -UserId $u.Id | Out-Null
                $r = "Cuenta deshabilitada y sesiones revocadas. Restablecer la contraseña en el portal."
            }
            "RevocarSesiones" {
                Revoke-MgUserSignInSession -UserId $u.Id | Out-Null
                $r = "Sesiones revocadas"
            }
            "DescartarRiesgo" {
                Invoke-MgDismissRiskyUser -BodyParameter @{ userIds = @($u.Id) }
                $r = "Riesgo de usuario descartado"
            }
            default { $r = "Decisión no reconocida: sin cambios" }
        }
    } catch { $r = "Error: $($_.Exception.Message)" }
    [pscustomobject]@{ Cuenta = $upn; Decision = $fila.Decision; Motivo = $fila.Motivo; Resultado = $r }
}

$resultado | Format-Table -AutoSize
$salida = Join-Path (Split-Path $RutaCsv) "Resultado_Lote.csv"
$resultado | Export-Csv $salida -NoTypeInformation -Encoding utf8
Write-Host "Resultado guardado en $salida"
