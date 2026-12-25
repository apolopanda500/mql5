@echo off
setlocal
rem =====================================================================
rem  gateway-substituto.cmd  -  lançador para o AGENDADOR DE TAREFAS
rem  Re-aponta a tarefa de arranque para este .cmd (o autostart real
rem  fica em C:\Users\Micro\AppData\Local\XAU_AI_PRO\ e morre na 9011).
rem  Exit 0 = gateway a servir; Exit 1 = falhou.
rem =====================================================================
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0gateway-substituto.ps1"
set "RC=%ERRORLEVEL%"
endlocal & exit /b %RC%
