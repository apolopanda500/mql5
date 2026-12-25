//+------------------------------------------------------------------+
//|                                              XAI_EventProbe.mq5  |
//|  Sonda do canal de eventos do XAU_AI_PRO (somente leitura/escrita)|
//|                                                                  |
//|  PORQUE EXISTE: em 12/11/2026 o stream `forward_test_events.csv`  |
//|  ficou 1h45 sem uma unica linha depois das 22:56:21 do servidor.  |
//|  Silencio pode ser (a) canal VIVO e sem eventos para emitir ou    |
//|  (b) canal MORTO. As duas coisas tem o mesmo sintoma no ficheiro  |
//|  e as metricas do forward de 30 dias (trades, PF) saem daqui.     |
//|  Esta sonda escreve UMA linha PROBE pelo caminho oficial           |
//|  (EventEmitter -> EventLock -> CSV) e publica o resultado.        |
//|                                                                  |
//|  NAO decide nada, NAO negoceia, NAO altera risco, NAO toca em      |
//|  posicoes. Escreve 1 linha com a etiqueta PROBE e sai.            |
//+------------------------------------------------------------------+
#property script_show_inputs
#property version   "1.000"
#property description "Sonda do canal Data\\forward_test_events.csv"

#include "..\\Experts\\XAU_AI_PRO\\Monitoring\\EventEmitter.mqh"

void OnStart()
{
   bool init = EventInit();
   bool ok   = EventEmit("PROBE",
                         EV_SEV_INFO, _Symbol, "DIAG",
                         "Sonda do canal de eventos", "probe=v1", "PROBE", 0);

   PrintFormat("[EVENTPROBE] init=%s escrita=%s | arquivo=%s | escrito=%d | dropped=%d | %s",
               (init ? "OK" : "FALHOU"),
               (ok   ? "OK" : "FALHOU"),
               EV_FILE, g_ev_written, g_ev_dropped, EventLockStats());

   double token = 0.0;
   if(GlobalVariableCheck("XAI_PRO_EVENT_LOCK"))
      token = GlobalVariableGet("XAI_PRO_EVENT_LOCK");
   PrintFormat("[EVENTPROBE] lock=%s | EV_VERSION_STRING=%s",
               (token == 0.0 ? "livre" : DoubleToString(token, 6)),
               EV_VERSION_STRING);
}
