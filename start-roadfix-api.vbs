Set WshShell = CreateObject("WScript.Shell")
WshShell.CurrentDirectory = "D:\app\new\road detection system\road-damage-detection-system\backend\RoadFix.Api"
WshShell.Run "cmd /c dotnet run --urls http://localhost:5098", 0, False
