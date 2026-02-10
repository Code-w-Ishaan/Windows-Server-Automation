# ==========================================
# Windows Server Maintenance Script
# Author: Ishaan Kalantre
# Purpose: Check Disk Space, Clean Temp Files, and Log Activity
# ==========================================

# 1. SETUP LOGGING
$LogPath = "C:\Users\$env:USERNAME\Desktop\PowerShell_Maintenance\maintenance_log.txt"
$Date = Get-Date -Format "yyyy-MM-dd HH:mm:ss"

Function Write-Log {
    Param ([string]$Message)
    $LogEntry = "[$Date] $Message"
    Add-Content -Path $LogPath -Value $LogEntry
    Write-Host $LogEntry -ForegroundColor Cyan
}

Write-Log "--- STARTING MAINTENANCE TASK ---"

# 2. CHECK DISK SPACE (C: Drive)
$Disk = Get-PSDrive C
$Used = $Disk.Used / 1GB
$Free = $Disk.Free / 1GB
$Total = $Used + $Free
$PercentFree = ($Free / $Total) * 100

Write-Log "Disk C: Status - Free: $([math]::Round($Free, 2)) GB ($([math]::Round($PercentFree, 2))%)"

# 3. CLEANUP LOGIC (Only if free space is low, e.g., less than 20%)
# For testing, we will set this high (e.g., 90%) so it runs now.
$Threshold = 90 

if ($PercentFree -lt $Threshold) {
    Write-Log "Disk space is under $Threshold%. Starting cleanup..."

    # Define Temp Path (We use the user's temp folder for safety)
    $TempPath = "C:\Users\$env:USERNAME\AppData\Local\Temp"

    # Get files older than 7 days
    $OldFiles = Get-ChildItem -Path $TempPath -File | Where-Object { $_.LastWriteTime -lt (Get-Date).AddDays(-7) }

    if ($OldFiles) {
        foreach ($File in $OldFiles) {
            try {
                Remove-Item $File.FullName -Force -ErrorAction Stop
                Write-Log "Deleted old file: $($File.Name)"
            }
            catch {
                Write-Log "Error deleting $($File.Name): $($_.Exception.Message)"
            }
        }
    }
    else {
        Write-Log "No old files found to clean."
    }
}
else {
    Write-Log "Disk space is healthy. No cleanup needed."
}

Write-Log "--- MAINTENANCE COMPLETE ---"