//+------------------------------------------------------------------+
//|  XAI_ChartFlagProbe.mq5                                          |
//|  SONDA: o terminal expoe alguma propriedade de grafico que ligue/  |
//|  desligue o bit "Permitir negociacao algoritmica" do EA?           |
//|  Se compilar, o bit e programavel; se nao, e so' GUI (F7).         |
//+------------------------------------------------------------------+
#property version   "1.000"
#property script_show_inputs

input bool Aplicar = false;   // false = so' LER (nao altera nada)

void OnStart()
{
   long selo = ChartGetInteger(0, CHART_EXPERT_TRADE_ENABLED, 0);
   PrintFormat("[FLAGPROBE] CHART_EXPERT_TRADE_ENABLED lido=%d", (int)selo);

   if(Aplicar)
   {
      ResetLastError();
      bool ok = ChartSetInteger(0, CHART_EXPERT_TRADE_ENABLED, true);
      PrintFormat("[FLAGPROBE] set=true ok=%d err=%d agora=%d",
                  (int)ok, GetLastError(),
                  (int)ChartGetInteger(0, CHART_EXPERT_TRADE_ENABLED, 0));
   }

   PrintFormat("[FLAGPROBE] MQL_TRADE_ALLOWED=%d TERMINAL_TRADE_ALLOWED=%d",
               (int)MQLInfoInteger(MQL_TRADE_ALLOWED),
               (int)TerminalInfoInteger(TERMINAL_TRADE_ALLOWED));
}
//+------------------------------------------------------------------+
