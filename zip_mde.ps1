# Package malicious file for safe retrieval - 7zip with fallback
param(
    [Parameter(Mandatory)][string]$File,
    [string]$OutZip,
    [string]$Pwd = "infected"
)

$File = (Resolve-Path $File).Path
if (-not $OutZip) { $OutZip = "$File.zip" }

# Find 7zip
$7z = @("$env:ProgramFiles\7-Zip\7z.exe", "${env:ProgramFiles(x86)}\7-Zip\7z.exe") | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $7z) { $7z = (Get-Command 7z.exe -EA SilentlyContinue).Source }

if ($7z) {
    Write-Host "[+] Using 7-Zip: $7z"
    & $7z a -tzip $OutZip $File "-p$Pwd" -y | Out-Null
    if ($LASTEXITCODE -eq 0) {
        Write-Host "[+] Created: $OutZip (password: $Pwd)"
    } else {
        Write-Error "7-Zip failed with exit code $LASTEXITCODE"
        exit 1
    }
} else {
    Write-Host "[!] 7-Zip not found, using Compress-Archive (no password protection!)"
    Compress-Archive -Path $File -DestinationPath $OutZip -Force
    Write-Host "[+] Created: $OutZip (WARNING: no password - AV may flag)"
}

Write-Host "[+] Ready for getfile: $OutZip"
