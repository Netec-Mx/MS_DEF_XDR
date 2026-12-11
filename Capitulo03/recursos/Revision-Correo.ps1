# XDR-LAB · Práctica 3. Revisión y retirada de excepciones de correo (solo tenant de pruebas)
# Ejecuta este archivo POR BLOQUES (selecciona las líneas y pulsa F8 en VS Code o pégalas en PowerShell).
# Sustituye [TENANT] y [TENANT-EXT] por los valores de la tabla de ayuda.
Write-Warning "Ejecuta este archivo por bloques; no completo."; return

# ----- Bloque 1. Conexión y localización de excepciones
Connect-ExchangeOnline -UserPrincipalName analista.xdr@[TENANT].onmicrosoft.com
Get-TransportRule | Where-Object { $_.SetSCL -eq -1 } |
    Format-Table Name, State, Priority, SenderDomainIs, SetSCL
Get-HostedContentFilterPolicy | Format-List Name, AllowedSenderDomains, AllowedSenders
Get-TenantAllowBlockListItems -ListType Sender | Format-Table Value, Action, ExpirationDate, Notes
Get-TenantAllowBlockListItems -ListType Url | Format-Table Value, Action, ExpirationDate, Notes

# ----- Bloque 2. Retirada de las excepciones del caso
Disable-TransportRule -Identity "XDR-LAB Proveedor prioritario" -Confirm:$false
Remove-TransportRule -Identity "XDR-LAB Proveedor prioritario" -Confirm:$false
Set-HostedContentFilterPolicy -Identity Default -AllowedSenderDomains @{Remove="[TENANT-EXT].onmicrosoft.com"}

# ----- Bloque 3. Autenticación, reglas de bandeja de entrada y reenvío
Resolve-DnsName -Type TXT [TENANT-EXT].onmicrosoft.com
Resolve-DnsName -Type TXT _dmarc.[TENANT].onmicrosoft.com
Get-DkimSigningConfig | Format-Table Domain, Enabled, Status
Get-InboxRule -Mailbox carla.rios@[TENANT].onmicrosoft.com |
    Format-List Name, Enabled, ForwardTo, RedirectTo, ForwardAsAttachmentTo
Get-HostedOutboundSpamFilterPolicy | Format-Table Name, AutoForwardingMode

# ----- Bloque 4. Eliminación de la regla y bloqueo del reenvío externo para el lote
Remove-InboxRule -Mailbox carla.rios@[TENANT].onmicrosoft.com -Identity "Sincronizacion" -Confirm:$false
New-HostedOutboundSpamFilterPolicy -Name "XDR-LAB-Reenvio-Externo-Off" -AutoForwardingMode Off
New-HostedOutboundSpamFilterRule -Name "XDR-LAB-Reenvio-Externo-Off" `
    -HostedOutboundSpamFilterPolicy "XDR-LAB-Reenvio-Externo-Off" `
    -FromMemberOf "GRP-XDR-Lote-Riesgo" -Priority 0
Get-HostedOutboundSpamFilterRule | Format-Table Name, State, Priority, FromMemberOf
