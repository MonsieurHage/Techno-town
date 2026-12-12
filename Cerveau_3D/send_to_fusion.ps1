param(
    [Parameter(Mandatory=$true)][string]$Code,
    [switch]$NoToggle
)

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName UIAutomationClient
Add-Type -AssemblyName UIAutomationTypes
Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
public static class WinActivation {
    [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
    [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h, int c);
    [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
    [DllImport("user32.dll")] public static extern bool BringWindowToTop(IntPtr h);
    [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
    [DllImport("kernel32.dll")] public static extern uint GetCurrentThreadId();
    [DllImport("user32.dll")] public static extern bool AttachThreadInput(uint a, uint b, bool attach);
}
'@

$market = 'C:\Users\hager\AppData\Local\Temp\opencode\fusion_cmd_sent.txt'
Set-Clipboard -Value $Code
[System.IO.File]::WriteAllText($market, $Code)

$p = Get-Process -Name Fusion360 | Where-Object { $_.MainWindowHandle -ne 0 } | Select-Object -First 1
if (-not $p) { throw 'Fusion360 fenetre introuvable' }
$h = $p.MainWindowHandle

[WinActivation]::ShowWindow($h, 9) | Out-Null
$dummy = [uint32]0
$tFg = [WinActivation]::GetWindowThreadProcessId([WinActivation]::GetForegroundWindow(), [ref]$dummy)
$tFu = [WinActivation]::GetWindowThreadProcessId($h, [ref]$dummy)
$tMe = [WinActivation]::GetCurrentThreadId()
[WinActivation]::AttachThreadInput($tMe, $tFg, $true) | Out-Null
[WinActivation]::AttachThreadInput($tMe, $tFu, $true) | Out-Null
[WinActivation]::BringWindowToTop($h) | Out-Null
$ok = [WinActivation]::SetForegroundWindow($h)
[WinActivation]::AttachThreadInput($tMe, $tFg, $false) | Out-Null
[WinActivation]::AttachThreadInput($tMe, $tFu, $false) | Out-Null
Start-Sleep -Milliseconds 600

$now = [WinActivation]::GetForegroundWindow()
if ($now -ne $h) { throw "Impossible de focaliser Fusion (foreground=$now, cible=$h)" }

$root = [System.Windows.Automation.AutomationElement]::FromHandle($h)

# Forcer le mode Python du panneau Text Commands
$radioCond = New-Object System.Windows.Automation.PropertyCondition(
    [System.Windows.Automation.AutomationElement]::ControlTypeProperty,
    [System.Windows.Automation.ControlType]::RadioButton)
$radios = $root.FindAll([System.Windows.Automation.TreeScope]::Descendants, $radioCond)
foreach ($r in $radios) {
    if ($r.Current.Name -eq 'Py') {
        $sel = $r.GetCurrentPattern([System.Windows.Automation.SelectionItemPattern]::Pattern)
        $sel.Select()
        Start-Sleep -Milliseconds 200
    }
}

$editCond = New-Object System.Windows.Automation.PropertyCondition(
    [System.Windows.Automation.AutomationElement]::ClassNameProperty, 'QLineEdit')
$input = $root.FindFirst([System.Windows.Automation.TreeScope]::Descendants, $editCond)

if (-not $input) {
    if ($NoToggle) { throw 'Champ Text Commands introuvable' }
    [System.Windows.Forms.SendKeys]::SendWait('^%c')
    Start-Sleep -Milliseconds 1000
    $input = $root.FindFirst([System.Windows.Automation.TreeScope]::Descendants, $editCond)
}
if (-not $input) { throw 'Champ Text Commands toujours introuvable' }

$input.SetFocus()
Start-Sleep -Milliseconds 250
$vp = $input.GetCurrentPattern([System.Windows.Automation.ValuePattern]::Pattern)
$vp.SetValue($Code)
Start-Sleep -Milliseconds 250
[System.Windows.Forms.SendKeys]::SendWait('{ENTER}')
Write-Output "Code envoye a Fusion (activation=$ok)."
