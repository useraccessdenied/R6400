param(
    [Parameter(Mandatory)][string]$Image,      # .chk file next to this script
    [Parameter(Mandatory)][string]$Interface,  # name from nmrpflash -L
    [Parameter(Mandatory)][string]$Adapter,    # Windows adapter name of the same port
    [int]$Minutes = 10
)
# Run as Administrator. Set the adapter to 10.164.183.252/24 first.
# Retry nmrpflash until the router answers, for up to 10 minutes.
Set-Location $PSScriptRoot
$log = Join-Path $PSScriptRoot 'flash.log'
Remove-Item $log -ErrorAction SilentlyContinue
$via = (Find-NetRoute -RemoteIPAddress 10.164.183.253 | Select-Object -First 1).InterfaceAlias
if ($via -ne $Adapter) { "ABORT: route to the router goes through $via" | Tee-Object -FilePath $log; exit 2 }
pktmon stop 2>&1 | Out-Null
pktmon start --capture --comp nics --pkt-size 128 --file-name "$PSScriptRoot\trace.etl" | Out-Null
$end = (Get-Date).AddMinutes($Minutes)
$n = 0
do {
    $n++
    $out = New-Object System.Collections.ArrayList
    "=== attempt $n $(Get-Date -Format T)" | ForEach-Object { Add-Content -Path $log -Value $_; $_ }
    & .\nmrpflash.exe -vv -i $Interface -a 10.164.183.253 -f $Image 2>&1 | ForEach-Object {
        $line = "$_"
        [void]$out.Add($line)
        Add-Content -Path $log -Value $line
        $line
    }
    $rc = $LASTEXITCODE
    if ($rc -eq 0) { break }
    # If the first TFTP packet was never acknowledged, no firmware was sent: safe to retry.
    # Any other failure after the router answered needs a human look.
    if (($out -match 'Received configuration request') -and -not ($out -match 'initial TFTP packet')) { break }
    # No output means nmrpflash did not run at all.
    if ($out.Count -eq 0) { break }
    Start-Sleep -Seconds 1
} while ((Get-Date) -lt $end)
pktmon stop | Out-Null
pktmon etl2txt "$PSScriptRoot\trace.etl" --out "$PSScriptRoot\trace.txt" | Out-Null
"=== finished after $n attempts, exit code $rc" | Tee-Object -FilePath $log -Append
