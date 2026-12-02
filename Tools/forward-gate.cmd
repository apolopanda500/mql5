@echo off
REM Wrapper da tarefa agendada "XAU_AI_PRO Forward Gate".
REM Mede o forward de 30 dias uma vez por dia e deixa o resultado em:
REM   Experts\XAU_AI_PRO\EQUIPE\FORWARD\medicao.jsonl   (estado do canal)
REM   Experts\XAU_AI_PRO\EQUIPE\FORWARD\trades.jsonl     (trades/PF/DD reais)
REM   Experts\XAU_AI_PRO\EQUIPE\FORWARD\FORWARD.md       (tabela viva)
REM Sai com codigo 2 se o MD5 divergir (janela perdida).
REM
REM P1.3597 (12/11/2026): este .cmd mantinha `ultima_medicao.log` aberto com
REM `>` e `>>` enquanto o forward-gate.ps1 escrevia o MESMO ficheiro -> o gate
REM falhava a escrita ("sendo usado por outro processo") e o log diario ficava
REM truncado. Agora as metricas G11 vao para um log proprio e o gate escreve o
REM `ultima_medicao.log` dele sem concorrencia.
setlocal
set "ROOT=C:\Users\Micro\AppData\Roaming\MetaQuotes\Terminal\D0E8209F77C8CF37AD8BF550E51FF075\MQL5"
set "PY=%ROOT%\Files\XAU_AI_PRO\.venv\Scripts\python.exe"
REM Janela ancorada em D-175 (DONO, 10/11 18:08): Dia 1 = 11/11 -> janela de
REM servidor comeca em 2026-11-11. O DECLARADO.json actual abre em 12/11 21:01
REM (servidor); 11/11 mantem o historico do dia anterior visivel nas metricas.
set "JANELA=2026-11-11"
REM Saldo de referencia do DD% = saldo na abertura da janela (medido, nao escrito a mao).
set "SALDO=12728.17"
set "FWD=%ROOT%\Experts\XAU_AI_PRO\EQUIPE\FORWARD"
set "G11LOG=%FWD%\ultimas_metricas_g11.log"

REM 1) METRICAS DO G11 a partir do stream de trades do proprio EA (PF, DD, trades).
REM    Sao os numeros que o GATE_REAL exige: PF >= 1.2, DD <= 8%%, >= 30 trades.
echo [%date% %time%] --- metricas G11 --- > "%G11LOG%"
"%PY%" "%ROOT%\Tools\g11-metrics.py" --janela %JANELA% --saldo %SALDO% >> "%G11LOG%" 2>&1

REM 2) ESTADO DO CANAL: MD5 do binario, versao em memoria, funil, cobertura de IA.
REM    O gate escreve ele proprio o `ultima_medicao.log` - nao redireccionar aqui.
powershell -NoProfile -ExecutionPolicy Bypass -File "%ROOT%\Tools\forward-gate.ps1"
set "RC=%ERRORLEVEL%"
echo exit=%RC% >> "%G11LOG%"
exit /b %RC%
