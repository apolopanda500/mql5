//+------------------------------------------------------------------+
//| XAI_LogGateVars.mq5 - leitura das variaveis globais do gate de log|
//| SO LEITURA: lista GlobalVariables XAI_LG_* e a hora que cada uma  |
//| guarda. Nao negocia, nao escreve, nao altera o gate.              |
//| MOTIVO (20/12/2026): "[AI] MODELO DE CLASSE RECUSADO" saiu duas   |
//| vezes em 3.5 s para BTCUSD com janela de 3600 s. O gate usa       |
//| GlobalVariableSetOnCondition("XAI_LG_"+tag); sem ver o valor nao  |
//| se sabe se a janela estava ocupada.                               |
//+------------------------------------------------------------------+
#property script_show_inputs

input string InpPrefixo = "XAI_LG_";   // prefixo das chaves do gate

void OnStart()
  {
   int total   = GlobalVariablesTotal();
   int achados = 0;

   PrintFormat("[LGVARS] ARRANQUE | TimeLocal=%s | globais no terminal=%d | prefixo=%s",
               TimeToString(TimeLocal(), TIME_DATE|TIME_SECONDS), total, InpPrefixo);

   for(int i = 0; i < total; i++)
     {
      string nome = GlobalVariableName(i);

      if(StringFind(nome, InpPrefixo) != 0)
         continue;

      achados++;

      datetime quando = (datetime)(long)GlobalVariableGet(nome);

      PrintFormat("[LGVARS] %s = %s | agora-ultimo=%ds",
                  nome,
                  (quando > 0 ? TimeToString(quando, TIME_DATE|TIME_SECONDS) : "0"),
                  (quando > 0 ? (int)(TimeLocal() - quando) : -1));
     }

   PrintFormat("[LGVARS] FIM | chaves com o prefixo=%d", achados);
  }
//+------------------------------------------------------------------+
