param([int]$X = 725, [int]$Y = 454)
Add-Type @"
using System;
using System.Runtime.InteropServices;
public class M3 {
  [DllImport("user32.dll")] public static extern bool SetCursorPos(int X, int Y);
  [DllImport("user32.dll")] public static extern void mouse_event(uint f, uint dx, uint dy, uint d, UIntPtr e);
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
  [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h, int n);
}
"@
$p = Get-Process RobloxStudioBeta -ErrorAction SilentlyContinue | Select-Object -First 1
if ($p) { [M3]::ShowWindow($p.MainWindowHandle, 9) | Out-Null; [M3]::SetForegroundWindow($p.MainWindowHandle) | Out-Null; Start-Sleep -Milliseconds 500 }
[M3]::SetCursorPos($X, $Y) | Out-Null; Start-Sleep -Milliseconds 200
[M3]::mouse_event(2, 0, 0, 0, [UIntPtr]::Zero); Start-Sleep -Milliseconds 60; [M3]::mouse_event(4, 0, 0, 0, [UIntPtr]::Zero)
Start-Sleep -Milliseconds 1500
Write-Output "clicou $X,$Y"
