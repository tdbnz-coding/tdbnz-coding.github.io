Option Explicit

Dim shell, fso, app, tempFile, file, ps
Dim shortcut, desktop, adminCheck

Set shell = CreateObject("WScript.Shell")
Set fso = CreateObject("Scripting.FileSystemObject")
Set app = CreateObject("Shell.Application")

' Check administrator permissions
adminCheck = shell.Run("cmd /c net session >nul 2>&1", 0, True)

If adminCheck <> 0 Then
    app.ShellExecute "wscript.exe", """" & WScript.ScriptFullName & """", "", "runas", 1
    WScript.Quit
End If

' Create desktop shortcut
desktop = shell.SpecialFolders("Desktop")
Set shortcut = shell.CreateShortcut(desktop & "\ZL3TOM WiFi Rescue.lnk")

shortcut.TargetPath = "wscript.exe"
shortcut.Arguments = """" & WScript.ScriptFullName & """"
shortcut.WorkingDirectory = fso.GetParentFolderName(WScript.ScriptFullName)
shortcut.IconLocation = shell.ExpandEnvironmentStrings("%SystemRoot%\System32\shell32.dll") & ",168"
shortcut.Description = "ZL3TOM WiFi Rescue - NordVPN Emergency Stop"
shortcut.Save

' Create graphical interface
tempFile = shell.ExpandEnvironmentStrings("%TEMP%") & "\ZL3TOM_WiFi_Rescue.hta"

Set file = fso.CreateTextFile(tempFile, True)

file.WriteLine "<html>"
file.WriteLine "<head>"
file.WriteLine "<title>ZL3TOM WiFi Rescue</title>"
file.WriteLine "<HTA:APPLICATION ID='rescue' APPLICATIONNAME='ZL3TOM WiFi Rescue' BORDER='thin' CAPTION='yes' SHOWINTASKBAR='yes' SINGLEINSTANCE='yes' SCROLL='no' />"

file.WriteLine "<style>"
file.WriteLine "body { background:#151923; color:white; font-family:Segoe UI,Arial; text-align:center; margin:0; padding:25px; }"
file.WriteLine "h1 { color:#59aaff; font-size:29px; margin:10px 0 2px; }"
file.WriteLine ".subtitle { color:#8995a8; font-size:12px; letter-spacing:3px; }"
file.WriteLine ".status { margin:30px 0; padding:15px; background:#202938; border-radius:8px; color:#70e69b; font-size:15px; font-weight:bold; }"
file.WriteLine ".stop { background:#d52d3c; color:white; border:0; border-radius:10px; padding:23px 35px; font-size:19px; font-weight:bold; cursor:pointer; width:90%; }"
file.WriteLine ".stop:hover { background:#ff4655; }"
file.WriteLine ".stop:disabled { background:#555; cursor:default; }"
file.WriteLine ".info { color:#aab5c5; margin-top:25px; font-size:13px; }"
file.WriteLine ".footer { color:#5485b5; margin-top:35px; font-size:11px; letter-spacing:1px; }"
file.WriteLine "</style>"

file.WriteLine "<script language='javascript'>"

file.WriteLine "function stopNord() {"

file.WriteLine "var btn=document.getElementById('stop');"
file.WriteLine "var status=document.getElementById('status');"
file.WriteLine "var info=document.getElementById('info');"
file.WriteLine "var sh=new ActiveXObject('WScript.Shell');"

file.WriteLine "btn.disabled=true;"
file.WriteLine "status.innerText='STOPPING NORDVPN...';"
file.WriteLine "status.style.color='#ffaa44';"
file.WriteLine "info.innerText='Please wait while NordVPN is shut down.';"

file.WriteLine "var commands=["
file.WriteLine "'sc stop nordvpn-service',"
file.WriteLine "'sc stop NordVPNService',"
file.WriteLine "'taskkill /F /IM NordVPN.exe',"
file.WriteLine "'taskkill /F /IM NordLynx.exe',"
file.WriteLine "'taskkill /F /IM nordvpn-service.exe',"
file.WriteLine "'taskkill /F /IM NordVPN.Service.exe',"
file.WriteLine "'taskkill /F /IM NordSecUpdateService.exe',"
file.WriteLine "'taskkill /F /IM NordUpdateService.exe'"
file.WriteLine "];"

file.WriteLine "for(var i=0;i<commands.length;i++){"
file.WriteLine "sh.Run('cmd.exe /c '+commands[i]+' >nul 2>&1',0,true);"
file.WriteLine "}"

file.WriteLine "status.innerText='SHUTDOWN COMMANDS COMPLETED';"
file.WriteLine "status.style.color='#70e69b';"
file.WriteLine "info.innerText='Try connecting to your free WiFi now!';"
file.WriteLine "btn.innerText='SHUTDOWN COMPLETE';"

file.WriteLine "}"

file.WriteLine "</script>"
file.WriteLine "</head>"

file.WriteLine "<body>"

file.WriteLine "<h1>ZL3TOM</h1>"
file.WriteLine "<div class='subtitle'>WIFI RESCUE CONTROL CENTRE</div>"

file.WriteLine "<div class='status' id='status'>SYSTEM READY</div>"

file.WriteLine "<button class='stop' id='stop' onclick='stopNord()'>STOP ALL NORDVPN</button>"

file.WriteLine "<div class='info' id='info'>Emergency shutdown for public WiFi connections.</div>"

file.WriteLine "<div class='footer'>ZL3TOM.COM | WINDOWS NETWORK TOOLS</div>"

file.WriteLine "</body>"
file.WriteLine "</html>"

file.Close

' Launch graphical window
shell.Run "mshta.exe """ & tempFile & """", 1, False