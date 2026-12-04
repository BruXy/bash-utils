
REM (╯°□°）╯︵ ┻━┻
REM Settings for Windows to be able to run VirtualBox with Linux :-)
REM ¯\_(ツ)_/¯

@echo off

REM ============================================================
REM Disable Virtualization-Based Security (VBS) / Device Guard
REM ============================================================

REM Disable System Guard
reg add "HKLM\SYSTEM\CurrentControlSet\Control\DeviceGuard\Scenarios\SystemGuard" /v Enabled /t REG_DWORD /d 0 /f

REM Disable Virtualization-Based Security (VBS)
reg add "HKLM\SYSTEM\CurrentControlSet\Control\DeviceGuard" /v EnableVirtualizationBasedSecurity /t REG_DWORD /d 0 /f

REM Do not require platform security features / mandatory HVCI
reg add "HKLM\SYSTEM\CurrentControlSet\Control\DeviceGuard" /v RequirePlatformSecurityFeatures /t REG_DWORD /d 0 /f
reg add "HKLM\SYSTEM\CurrentControlSet\Control\DeviceGuard" /v HVCIMandatory /t REG_DWORD /d 0 /f

REM Disable HVCI (Memory Integrity / Core Isolation)
reg add "HKLM\SYSTEM\CurrentControlSet\Control\DeviceGuard\Scenarios\HypervisorEnforcedCodeIntegrity" /v Enabled /t REG_DWORD /d 0 /f

REM Disable Credential Guard configuration
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Lsa" /v LsaCfgFlags /t REG_DWORD /d 0 /f
reg add "HKLM\SYSTEM\CurrentControlSet\Control\DeviceGuard\Scenarios\CredentialGuard" /v Enabled /t REG_DWORD /d 0 /f

REM Prevent Group Policy from re-enabling VBS
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\DeviceGuard" /v EnableVirtualizationBasedSecurity /t REG_DWORD /d 0 /f


REM ============================================================
REM Prevent Windows hypervisor and Virtual Secure Mode from
REM starting during boot
REM ============================================================

REM Disable Hyper-V hypervisor launch at boot
bcdedit.exe /set hypervisorlaunchtype off

REM Disable Virtual Secure Mode (VSM) launch at boot
bcdedit.exe /set vsmlaunchtype Off


REM ============================================================
REM Disable Windows virtualization optional features
REM ============================================================

REM Disable Microsoft Hyper-V and its components
dism /online /disable-feature /featurename:Microsoft-Hyper-V-All /norestart

REM Disable Virtual Machine Platform (used by WSL2 and other virtualization)
dism /online /disable-feature /featurename:VirtualMachinePlatform /norestart

REM Disable Windows Hypervisor Platform
dism /online /disable-feature /featurename:HypervisorPlatform /norestart

REM Disable Windows Sandbox, containers and Application Guard (all use the hypervisor)
dism /online /disable-feature /featurename:Containers-DisposableClientVM /norestart
dism /online /disable-feature /featurename:Containers /norestart
dism /online /disable-feature /featurename:Windows-Defender-ApplicationGuard /norestart


REM ============================================================
REM A reboot is required for the changes above to take effect
REM
REM Run this script from an Administrator prompt.
REM Errors for features missing on your edition (e.g. Hyper-V on
REM Windows Home) are harmless.
REM
REM If VBS / Credential Guard was enabled with "UEFI lock", registry
REM changes are not enough; use Microsoft's Device Guard and
REM Credential Guard Readiness Tool and confirm at the boot prompt.
REM
REM Also check manually: Smart App Control (Windows 11), Docker
REM Desktop WSL2 backend, and BIOS/UEFI VT-x/AMD-V settings.
REM
REM Verify after reboot: msinfo32 -> "Virtualization-based security"
REM should be "Not enabled"; VirtualBox should show no green turtle.
REM ============================================================

