Add-Type @"
using System;
using System.Runtime.InteropServices;
using System.Diagnostics;
public class FM {
  [DllImport("user32.dll")] public static extern short GetAsyncKeyState(int vk);
  [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
  [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
  [DllImport("user32.dll")] public static extern void keybd_event(byte vk, byte scan, uint flags, UIntPtr extra);

  // Set "Select Edit" in the game's keybinds to this key (G)
  public const byte SELECT_KEY = 0x47;
  public const byte SELECT_SCAN = 0x22;

  public static bool Fortnite() {
    uint pid; GetWindowThreadProcessId(GetForegroundWindow(), out pid);
    try { return Process.GetProcessById((int)pid).ProcessName.StartsWith("FortniteClient-Win64-Shipping", StringComparison.OrdinalIgnoreCase); }
    catch { return false; }
  }

  public static void Run() {
    bool down = false, held = false;
    while (true) {
      bool e = (GetAsyncKeyState(0x45) & 0x8000) != 0;
      if (e && !down) {
        down = true;
        if (Fortnite()) {
          System.Threading.Thread.Sleep(20);                        // wait for the editor to open
          keybd_event(SELECT_KEY, SELECT_SCAN, 0, UIntPtr.Zero);    // select key down = start selecting
          held = true;
        }
      } else if (!e && down) {
        down = false;
        if (held) {
          keybd_event(SELECT_KEY, SELECT_SCAN, 2, UIntPtr.Zero);    // select key up = confirm edit
          held = false;
        }
      }
      System.Threading.Thread.Sleep(1);
    }
  }
}
"@
Write-Host "FortniteMacro is running."
Write-Host "Hold E = edit + select, release E = confirm."
Write-Host "Close this window to stop."
[FM]::Run()
