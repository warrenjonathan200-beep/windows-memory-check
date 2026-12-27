@echo off
rem Memory check: only reads, changes nothing. Writes memory_check.txt next to this file.
net session >nul 2>&1
if errorlevel 1 (
  powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
  exit /b
)
set "MC_DIR=%~dp0."
set "MC_SELF=%~f0"
echo Checking memory, about 20 seconds...
powershell -NoProfile -ExecutionPolicy Bypass -Command "$t=[IO.File]::ReadAllText($env:MC_SELF); $i=$t.LastIndexOf('#PS-START'); Invoke-Expression $t.Substring($i)"
exit /b
#PS-START
$ErrorActionPreference='SilentlyContinue'
$o="$env:MC_DIR\memory_check.txt"
$tmp=& {
"time $(Get-Date)  admin=$(([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole('Administrators'))"
$os=Get-CimInstance Win32_OperatingSystem
"boot $($os.LastBootUpTime)"
"total GB {0:n1}  free GB {1:n1}" -f ($os.TotalVisibleMemorySize/1MB),($os.FreePhysicalMemory/1MB)
$m=Get-CimInstance Win32_PerfFormattedData_PerfOS_Memory
"MB committed $($m.CommittedBytes/1MB) limit $($m.CommitLimit/1MB) paged $($m.PoolPagedBytes/1MB) nonpaged $($m.PoolNonpagedBytes/1MB) cache $($m.CacheBytes/1MB) standby $(($m.StandbyCacheNormalPriorityBytes+$m.StandbyCacheReserveBytes+$m.StandbyCacheCoreBytes)/1MB) modified $($m.ModifiedPageListBytes/1MB) driver $($m.SystemDriverResidentBytes/1MB)"
"`n== by program (MB)"
$p=Get-Process
$p|Group-Object ProcessName|%{[pscustomobject]@{Name=$_.Name;Count=$_.Count;PrivateMB=[int](($_.Group|measure PrivateMemorySize64 -Sum).Sum/1MB);WorkingMB=[int](($_.Group|measure WorkingSet64 -Sum).Sum/1MB)}}|sort PrivateMB -Desc|select -First 25|ft -Auto|Out-String -Width 160
"== biggest single processes"
$par=@{};Get-CimInstance Win32_Process|%{$par[[int]$_.ProcessId]=[int]$_.ParentProcessId}
$n=@{};$p|%{$n[$_.Id]=$_.ProcessName}
$p|sort PrivateMemorySize64 -Desc|select -First 20 Id,ProcessName,@{n='PrivMB';e={[int]($_.PrivateMemorySize64/1MB)}},@{n='WorkMB';e={[int]($_.WorkingSet64/1MB)}},Handles,StartTime,@{n='Parent';e={$n[$par[$_.Id]]}}|ft -Auto|Out-String -Width 200
"== chrome parents"
$p|?{$_.ProcessName -match 'chrome'}|%{$n[$par[$_.Id]]}|group|ft Count,Name -Auto|Out-String
"== virtual machines"
Get-VM|select Name,State,@{n='AssignedMB';e={$_.MemoryAssigned/1MB}},@{n='StartupMB';e={$_.MemoryStartup/1MB}},DynamicMemoryEnabled,@{n='MaxMB';e={$_.MemoryMaximum/1MB}},AutomaticStartAction,Uptime|ft -Auto|Out-String -Width 220
"== wslconfig"
if(Test-Path "$env:USERPROFILE\.wslconfig"){Get-Content "$env:USERPROFILE\.wslconfig"}else{'none'}
"`n== page file"
Get-CimInstance Win32_PageFileUsage|select Name,AllocatedBaseSize,CurrentUsage,PeakUsage|ft -Auto|Out-String
"== starts with Windows (names)"
Get-CimInstance Win32_StartupCommand|select Name,Location|ft -Auto|Out-String -Width 160
Get-ScheduledTask|?{$_.TaskPath -notlike '\Microsoft*'}|select TaskName,State|ft -Auto|Out-String -Width 160
"== DONE"
}
$tmp|Out-File $o -Encoding utf8
