# Clica em "Não salvar" no diálogo do Roblox Studio (UIAutomation + fallback por mouse).
# Nomes montados por char code para funcionar mesmo se o .ps1 for lido como ANSI.
Add-Type -AssemblyName UIAutomationClient, UIAutomationTypes
Add-Type @"
using System;
using System.Runtime.InteropServices;
public class M2 {
  [DllImport("user32.dll")] public static extern bool SetCursorPos(int X, int Y);
  [DllImport("user32.dll")] public static extern void mouse_event(uint f, uint dx, uint dy, uint d, UIntPtr e);
}
"@
$nao1 = "N" + [char]0x00E3 + "o salvar"
$nao2 = "N" + [char]0x01CE + "o salvar"
$names = @($nao1, $nao2, "Nao salvar", "Don't Save", "No guardar")
$root = [System.Windows.Automation.AutomationElement]::RootElement
for ($i = 0; $i -lt 60; $i++) {
  foreach ($n in $names) {
    $cond = New-Object System.Windows.Automation.PropertyCondition([System.Windows.Automation.AutomationElement]::NameProperty, $n)
    $btn = $root.FindFirst([System.Windows.Automation.TreeScope]::Descendants, $cond)
    if ($btn) {
      try {
        $btn.GetCurrentPattern([System.Windows.Automation.InvokePattern]::Pattern).Invoke()
        Write-Output "clicou:$n"
        exit 0
      } catch {
        $r = $btn.Current.BoundingRectangle
        [M2]::SetCursorPos([int]($r.Left + $r.Width / 2), [int]($r.Top + $r.Height / 2)) | Out-Null
        Start-Sleep -Milliseconds 100
        [M2]::mouse_event(2, 0, 0, 0, [UIntPtr]::Zero); Start-Sleep -Milliseconds 50; [M2]::mouse_event(4, 0, 0, 0, [UIntPtr]::Zero)
        Write-Output "clicou-mouse:$n"
        exit 0
      }
    }
  }
  # fallback: depois de ~9 s tenta o botão "Não salvar" pela posição conhecida (tela 1360x768)
  if ($i -eq 18) {
    [M2]::SetCursorPos(725, 454) | Out-Null
    Start-Sleep -Milliseconds 120
    [M2]::mouse_event(2, 0, 0, 0, [UIntPtr]::Zero); Start-Sleep -Milliseconds 50; [M2]::mouse_event(4, 0, 0, 0, [UIntPtr]::Zero)
  }
  Start-Sleep -Milliseconds 500
}
Write-Output "nao achou"
