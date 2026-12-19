' dsh-task-toast-summary launcher (no console window).
'
' Windows starts this through the HKCU protocol registration
'   HKCU\Software\Classes\dsh-task-toast-summary\shell\open\command
' when the user clicks a notification. A pending-interaction toast carries a
' one-shot token in its URI; write only that token to the handoff file, then
' focus DSH. The in-app client consumes the token through the protected Host
' endpoint and opens the waiting session. Invalid URIs never write a file.
Option Explicit

Dim shell, fso, qt, protocolKey, protocolPrefix, libDir, dataDir
Dim targetExe, script, psExe, command, uri, token, clickFile, tempFile
Dim stream, hex, i, amp, valid, ch
qt = Chr(34)
protocolKey = "HKCU\Software\Classes\dsh-task-toast-summary"
protocolPrefix = "dsh-task-toast-summary://attention?id="
libDir = ""
dataDir = ""
targetExe = ""
uri = ""
token = ""

Set shell = CreateObject("WScript.Shell")
Set fso = CreateObject("Scripting.FileSystemObject")

On Error Resume Next
libDir = shell.RegRead(protocolKey & "\DshWinNotifyLibDir")
dataDir = shell.RegRead(protocolKey & "\DshWinNotifyDataDir")
targetExe = shell.RegRead(protocolKey & "\TargetExecutable")
If WScript.Arguments.Count > 0 Then uri = CStr(WScript.Arguments(0))
On Error GoTo 0

If libDir = "" Or Not fso.FileExists(libDir & "\focus-window.ps1") Then
  WScript.Quit 3
End If

If Len(uri) > Len(protocolPrefix) Then
  If LCase(Left(uri, Len(protocolPrefix))) = LCase(protocolPrefix) Then
    token = Mid(uri, Len(protocolPrefix) + 1)
    amp = InStr(token, "&")
    If amp > 0 Then token = Left(token, amp - 1)
    If Len(token) = 36 Then
      hex = "0123456789abcdef"
      valid = True
      For i = 1 To Len(token)
        ch = LCase(Mid(token, i, 1))
        If InStr(1, hex, ch, 1) = 0 Then
          valid = False
          Exit For
        End If
      Next
      If Not valid Then token = ""
    Else
      token = ""
    End If
  End If
End If

If token <> "" Then
  On Error Resume Next
  If dataDir = "" Then dataDir = fso.GetParentFolderName(libDir)
  If dataDir <> "" Then
    If Not fso.FolderExists(dataDir) Then fso.CreateFolder(dataDir)
    clickFile = dataDir & "\attention-click.txt"
    tempFile = clickFile & ".tmp"
    Set stream = fso.CreateTextFile(tempFile, True)
    stream.WriteLine token
    stream.Close
    If fso.FileExists(clickFile) Then fso.DeleteFile clickFile, True
    fso.MoveFile tempFile, clickFile
  End If
  On Error GoTo 0
End If

script = libDir & "\focus-window.ps1"
psExe = shell.ExpandEnvironmentStrings("%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe")
If Not fso.FileExists(psExe) Then
  WScript.Quit 4
End If

command = qt & psExe & qt & " -NoProfile -NonInteractive -ExecutionPolicy Bypass -WindowStyle Hidden -File " & qt & script & qt
If targetExe <> "" Then
  command = command & " -TargetExecutable " & qt & targetExe & qt
End If
shell.Run command, 0, False
