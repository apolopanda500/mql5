@echo off
rem =====================================================================
rem  gateway-heartbeat.cmd  -  um passo do batimento do gateway de IA
rem  Chamado pela tarefa agendada "XAU_AI_PRO Gateway Heartbeat" (5 min).
rem  Nao liga nenhum gate de ordem. Sai com o codigo do .ps1:
rem    0 = gateway OK (ou recuperado)   2 = token recusado
rem    3 = morto e nao recuperou        4 = limite de reinicios por hora
rem =====================================================================
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0gateway-heartbeat.ps1" -Once
exit /b %ERRORLEVEL%