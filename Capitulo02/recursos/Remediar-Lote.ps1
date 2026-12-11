<#
.SYNOPSIS
    XDR-LAB · Práctica 2. Remediación por lote de cuentas en riesgo (solo tenant de pruebas).
.DESCRIPTION
    Lee el CSV del lote y, para cada cuenta que pertenezca al grupo GRP-XDR-Lote-Riesgo, aplica la decisión:
      BloquearYRestablecer -> deshabilita la cuenta y revoca sus sesiones (la contraseña se restablece en el portal)
      RevocarSesiones      -> revoca las sesiones activas
      DescartarRiesgo      -> descarta el riesgo de usuario en Identity Protection
    Las cuentas que no pertenezcan al grupo se omiten. Con -Simular no se modifica nada.
#>
param(
    [Parameter(Mandatory)][string]$RutaCsv,
    [string]$Grupo = "GRP-XDR-Lote-Riesgo",
    [switch]$Simular
)

$ErrorActionPreference = "Stop"
Connect-MgGraph -Scopes "IdentityRiskyUser.ReadWrite.All", "User.ReadWrite.All", "User.RevokeSessions.All", "GroupMember.Read.All" -NoWelcome
$dominio = ((Get-MgContext).Account -split "@")[1]

$g = Get-MgGroup -Filter "displayName eq '$Grupo'"
if (-not $g) { throw "No existe el grupo $Grupo" }
$miembros = (Get-MgGroupMember -GroupId $g.Id -All).Id

$resultado = foreach ($fila in Import-Csv $RutaCsv) {
    $upn = "$($fila.Usuario)@$dominio"
    $u = Get-MgUser -UserId $upn -Property Id, UserPrincipalName, AccountEnabled
    if ($miembros -notcontains $u.Id) {
        [pscustomobject]@{ Cuenta = $upn; Decision = $fila.Decision; Resultado = "Omitida: fuera del grupo $Grupo" }
        continue
    }
    if ($Simular) {
        [pscustomobject]@{ Cuenta = $upn; Decision = $fila.Decision; Resultado = "Simulación: no se aplicó" }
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
    [pscustomobject]@{ Cuenta = $upn; Decision = $fila.Decision; Resultado = $r }
}

$resultado | Format-Table -AutoSize
$salida = Join-Path (Split-Path $RutaCsv) "Resultado_Lote.csv"
$resultado | Export-Csv $salida -NoTypeInformation -Encoding utf8
Write-Host "Resultado guardado en $salida"
