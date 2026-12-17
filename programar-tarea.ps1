# Crea (o actualiza) la tarea "Asistente Manana" en el Programador de tareas de Windows:
# todos los días a las 05:30, despierta el PC si está en suspensión y, si estaba apagado,
# la ejecuta en cuanto se encienda. Los lunes el propio /manana añade el análisis semanal.

$proyecto = $PSScriptRoot
$script   = Join-Path $proyecto "ejecutar-manana.ps1"

$accion = New-ScheduledTaskAction -Execute "powershell.exe" `
  -Argument "-NoProfile -ExecutionPolicy Bypass -WindowStyle Minimized -File `"$script`"" `
  -WorkingDirectory $proyecto

$disparador = New-ScheduledTaskTrigger -Daily -At "05:30"

$ajustes = New-ScheduledTaskSettingsSet -WakeToRun -StartWhenAvailable `
  -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries `
  -ExecutionTimeLimit (New-TimeSpan -Minutes 30)

Register-ScheduledTask -TaskName "Asistente Manana" -Action $accion -Trigger $disparador `
  -Settings $ajustes -Description "Parte diario de Alex con Claude Code (/manana)" -Force

Write-Host "Tarea 'Asistente Manana' programada a las 05:30 todos los dias." -ForegroundColor Green
