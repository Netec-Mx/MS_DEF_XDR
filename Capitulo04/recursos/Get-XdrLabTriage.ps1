<#
.SYNOPSIS
    XDR-LAB · Práctica 4. Script para la biblioteca de Live Response (solo equipos de laboratorio).
.DESCRIPTION
    Modo Revisar : muestra la tarea programada XdrLabUpdater, los archivos de C:\XdrLab con su hash SHA-256
                   y las conexiones TCP establecidas por procesos de PowerShell.
    Modo Eliminar: además, elimina la tarea programada XdrLabUpdater. Conserva los archivos como evidencia.
.EXAMPLE
    run Get-XdrLabTriage.ps1 -parameters "-Modo Revisar"
#>
param(
    [ValidateSet("Revisar", "Eliminar")][string]$Modo = "Revisar"
)

$tarea = "XdrLabUpdater"
$carpeta = "C:\XdrLab"
Write-Output "=== XDR-LAB triage | $env:COMPUTERNAME | $(Get-Date -Format s) | Modo $Modo ==="

Write-Output "`n--- Tarea programada"
$t = Get-ScheduledTask -TaskName $tarea -ErrorAction SilentlyContinue
if ($t) {
    $acciones = ($t.Actions | ForEach-Object { "$($_.Execute) $($_.Arguments)" }) -join "; "
    [pscustomobject]@{ Tarea = $t.TaskName; Estado = $t.State; Accion = $acciones } | Format-List | Out-String
} else {
    Write-Output "La tarea $tarea no existe."
}

Write-Output "`n--- Archivos en $carpeta"
Get-ChildItem $carpeta -File -ErrorAction SilentlyContinue | ForEach-Object {
    [pscustomobject]@{ Archivo = $_.FullName; Bytes = $_.Length; Modificado = $_.LastWriteTime; SHA256 = (Get-FileHash $_.FullName -Algorithm SHA256).Hash }
} | Format-List | Out-String

Write-Output "`n--- Conexiones establecidas por PowerShell"
$pids = (Get-Process -Name powershell, pwsh -ErrorAction SilentlyContinue).Id
Get-NetTCPConnection -State Established -ErrorAction SilentlyContinue |
    Where-Object { $pids -contains $_.OwningProcess } |
    Select-Object LocalAddress, LocalPort, RemoteAddress, RemotePort, OwningProcess | Format-Table | Out-String

if ($Modo -eq "Eliminar") {
    Write-Output "`n--- Eliminación"
    if ($t) {
        Unregister-ScheduledTask -TaskName $tarea -Confirm:$false
        Write-Output "Tarea $tarea eliminada."
    } else {
        Write-Output "No hay tarea que eliminar."
    }
}
Write-Output "`n=== Fin ==="
