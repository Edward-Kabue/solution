# NTP with NTS (Network Time Security) for Windows

## Overview
Configure Windows 10 to sync time with **time.cloudflare.com** using **NTS (NTP over TLS)** encryption.

## File

### `install-nts-client.ps1`
Installs NTPsec.
- ✅ **NTS enabled** - encrypted time synchronization via TLS
- Uses **NTPsec**
- Requires Python 3.8
- Automatically disables Windows Time Service (w32time)
- Creates config at `C:\ProgramData\NTPsec\ntp.conf`

## Quick Start

**Requirements**: Python 3.8+ installed

```powershell
# Run as Administrator
Set-ExecutionPolicy Bypass -Scope Process -Force
.\install-nts-client.ps1
```

**What it does**:
1. Installs NTPsec via pip
2. Creates config at `C:\ProgramData\NTPsec\ntp.conf`
3. Disables Windows Time Service (w32time)
4. Configures NTS connection to time.cloudflare.com
5. **Automatically creates a startup task** that runs NTPsec at boot
6. **Starts NTPsec immediately**

## Managing NTPsec

Check if NTPsec is running:
```powershell
Get-ScheduledTask -TaskName "NTPsec-NTS"
```

Stop NTPsec:
```powershell
Stop-ScheduledTask -TaskName "NTPsec-NTS"
```

Start NTPsec:
```powershell
Start-ScheduledTask -TaskName "NTPsec-NTS"
```

Remove NTPsec startup task:
```powershell
Unregister-ScheduledTask -TaskName "NTPsec-NTS" -Confirm:$false
```

## Troubleshooting

### Python not found
Install Python 3.8+ from https://python.org/downloads/

### NTPsec installation fails
```powershell
python -m pip install --upgrade pip
python -m pip install ntpsec
```

### Verify NTS is working
Check NTPsec logs at `C:\ProgramData\NTPsec\ntp.log`

### Revert to Windows Time Service
```powershell
# Stop and remove NTPsec
Stop-ScheduledTask -TaskName "NTPsec-NTS"
Unregister-ScheduledTask -TaskName "NTPsec-NTS" -Confirm:$false

# Re-enable Windows Time
Set-Service w32time -StartupType Automatic
Start-Service w32time
w32tm /config /syncfromflags:MANUAL /manualpeerlist:"time.windows.com,0x8" /update
w32tm /resync
```

## Cloudflare Time Service

- **Server**: time.cloudflare.com


