Set shell = CreateObject("WScript.Shell")
Set files = CreateObject("Scripting.FileSystemObject")
folder = files.GetParentFolderName(WScript.ScriptFullName)
exe = shell.ExpandEnvironmentStrings("%SystemRoot%") & "\System32\WindowsPowerShell\v1.0\powershell.exe"
q = Chr(34)
shell.Run q & exe & q & " -NoProfile -STA -WindowStyle Hidden -ExecutionPolicy Bypass -File " & q & folder & "\Clawd.ps1" & q, 0, False
