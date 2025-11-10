#Requires -RunAsAdministrator
param([string]$Server = "time.cloudflare.com")

$ErrorActionPreference = "Stop"

# Check for Python
if (-not (Get-Command python -ErrorAction SilentlyContinue)) {
    Write-Error "Python 3.8+ required. Install from python.org"
    exit 1
}

# Install NTPsec
Write-Host "Installing NTPsec via pip..."
python -m pip install --upgrade pip --quiet
python -m pip install ntpsec --quiet

# Create config directory
# C:\ProgramData\NTPsec
$configDir = "$env:ProgramData\NTPsec"
if (-not (Test-Path $configDir)) { New-Item $configDir -ItemType Directory | Out-Null }

# Create NTPsec config with NTS
$config = @"
server $Server iburst nts
driftfile $configDir\ntp.drift
logfile $configDir\ntp.log
"@

$configPath = "$configDir\ntp.conf"
$config | Out-File $configPath -Encoding UTF8

# Disable Windows Time service
Stop-Service w32time -ErrorAction SilentlyContinue
Set-Service w32time -StartupType Disabled

# Create scheduled task to run NTPsec at startup
Write-Host "`nCreating startup task for NTPsec..." 
$taskName = "NTPsec-NTS"
$pythonPath = (Get-Command python).Source
$action = New-ScheduledTaskAction -Execute $pythonPath -Argument "-m ntpsec.ntpd -c `"$configPath`" -n"
$trigger = New-ScheduledTaskTrigger -AtStartup
$principal = New-ScheduledTaskPrincipal -UserId "SYSTEM" -LogonType ServiceAccount -RunLevel Highest
$settings = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -StartWhenAvailable

# Remove existing task if present
Unregister-ScheduledTask -TaskName $taskName -Confirm:$false -ErrorAction SilentlyContinue

# Register new task
Register-ScheduledTask -TaskName $taskName -Action $action -Trigger $trigger -Principal $principal -Settings $settings | Out-Null

# Start NTPsec immediately
Write-Host "`nStarting NTPsec with NTS..." 
Start-ScheduledTask -TaskName $taskName
Start-Sleep -Seconds 3

#misc instuctions
Write-Host "`nNTPsec is now running and will start automatically at boot"
Write-Host "Config: $configPath"
Write-Host "`nTo check status: Get-ScheduledTask -TaskName '$taskName'" 
Write-Host "To stop: Stop-ScheduledTask -TaskName '$taskName'" 