# Resolves various Windows patching errors
# Mainly focused on fixing SCCM issues

# Rename Registry.pol (Local Group Policy)
if (Test-Path -Path "C:\Windows\System32\GroupPolicy\Machine\Registry.pol.old") {
    Write-Host "Registry.pol.old already exists." -ForegroundColor Red -BackgroundColor Black
    $Answer = Read-Host "Overwrite? Y/N"
    if ($Answer -eq "Y") {
        Remove-Item -Path "C:\Windows\System32\GroupPolicy\Machine\Registry.pol.old" -Recurse -Confirm:$false
        Rename-Item -Path "C:\Windows\System32\GroupPolicy\Machine\Registry.pol" -NewName "C:\Windows\System32\GroupPolicy\Machine\Registry.pol.old"
    }
} else {
    Rename-Item -Path "C:\Windows\System32\GroupPolicy\Machine\Registry.pol" -NewName "C:\Windows\System32\GroupPolicy\Machine\Registry.pol.old"
}
# Stop all Windows update related services
Get-Service -Name BITS | Stop-Service -Force
Get-Service -Name CryptSvc | Stop-Service -Force
Get-Service -Name wuauserv | Stop-Service -Force
Get-Service -Name CcmExec | Stop-Service -Force
# Rename SoftwareDistribution folder
if (Test-Path -Path "C:\Windows\SoftwareDistribution.old") {
    Write-Host "SoftwareDistribution.old already exists." -ForegroundColor Red -BackgroundColor Black
    $Answer = Read-Host "Overwrite? Y/N"
    if ($Answer -eq "Y") {
        Remove-Item -Path "C:\Windows\SoftwareDistribution.old" -Recurse -Confirm:$false
        Rename-Item -Path "C:\Windows\SoftwareDistribution" -NewName "C:\Windows\SoftwareDistribution.old"
    }
} else {
    Rename-Item -Path "C:\Windows\SoftwareDistribution" -NewName "C:\Windows\SoftwareDistribution.old"
}
# Rename catroot2 folder
if (Test-Path -Path "C:\Windows\System32\catroot2.old") {
    Write-Host "catroot2.old already exists." -ForegroundColor Red -BackgroundColor Black
    $Answer = Read-Host "Overwrite? Y/N"
    if ($Answer -eq "Y") {
        Remove-Item -Path "C:\Windows\System32\catroot2.old" -Recurse -Confirm:$false
        Rename-Item -Path "C:\Windows\System32\catroot2" -NewName "C:\Windows\System32\catroot2.old"
    }
} else {
    Rename-Item -Path "C:\Windows\System32\catroot2" -NewName "C:\Windows\System32\catroot2.old"
}
# Start all Windows update related services
Get-Service -Name BITS | Start-Service
Get-Service -Name CryptSvc | Start-Service
Get-Service -Name CcmExec | Start-Service
Get-Service -Name wuauserv | Start-Service

# Rescan for updates
# Software Update Scan Cycle
Invoke-CIMMethod -Namespace root\ccm -ClassName SMS_CLIENT -MethodName "TriggerSchedule" -Arguments @{ sScheduleID = '{00000000-0000-0000-0000-000000000113}'}
# Send Unsent State Message
# Invoke-CIMMethod -Namespace root\ccm -ClassName SMS_CLIENT -MethodName "TriggerSchedule" -Arguments @{ sScheduleID = '{00000000-0000-0000-0000-000000000111}'}
# Machine Policy Assignments Request
Invoke-CIMMethod -Namespace root\ccm -ClassName SMS_CLIENT -MethodName "TriggerSchedule" -Arguments @{ sScheduleID = '{00000000-0000-0000-0000-000000000021}'}
# Machine Policy Evaluation
Invoke-CIMMethod -Namespace root\ccm -ClassName SMS_CLIENT -MethodName "TriggerSchedule" -Arguments @{ sScheduleID = '{00000000-0000-0000-0000-000000000022}'}
# Software Updates Assignments Evaluation Cycle
Invoke-CIMMethod -Namespace root\ccm -ClassName SMS_CLIENT -MethodName "TriggerSchedule" -Arguments @{ sScheduleID = '{00000000-0000-0000-0000-000000000108}'}
# Software Update Deployment Evaluation Cycle (Update Store Policy)
Invoke-CIMMethod -Namespace root\ccm -ClassName SMS_CLIENT -MethodName "TriggerSchedule" -Arguments @{ sScheduleID = '{00000000-0000-0000-0000-000000000114}'}
# Send Unsent State Message
# Invoke-CIMMethod -Namespace root\ccm -ClassName SMS_CLIENT -MethodName "TriggerSchedule" -Arguments @{ sScheduleID = '{00000000-0000-0000-0000-000000000111}'}

<#
### Other patching solutions ###
# Run ccmrepair.exe
cd C:\Windows\CCM
ccmrepair.exe
# Reboot (Did you try turning it off and on again?)
Restart-Computer
# Install a Windows feature that requires a reboot (such as Windows Defender Antivirus), reboot, then uninstall feature

### Free up disk space on C:\ ###
# Empty all recycle bins
Clear-RecycleBin -Force -ErrorAction:Ignore
# Delete CCM cache
Get-ChildItem "C:\Windows\ccmcache" -Recurse | foreach {
    Remove-Item $_.fullname -Recurse -Force -Confirm:$False
}
# Delete files/folders older than 365 days in inetpub (take ownership?)
$age = (Get-Date).AddDays(-365)
Get-ChildItem "C:\inetpub" -Recurse | foreach {
    if ($_.CreationTime -le $age){
        Remove-Item $_.fullname -Recurse -Force -Confirm:$False
    }
}
# Clear temp folder
Remove-Item -Path $env:TEMP\* -Recurse -Force -ErrorAction SilentlyContinue
#>