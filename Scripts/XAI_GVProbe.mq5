//+------------------------------------------------------------------+
//|  XAI_GVProbe.mq5 - sonda de diagnostico (nao negocia, nao escreve)|
//|  Mede o estado real das variaveis globais do terminal usadas pelo |
//|  AccountLogGate (XAI_LG_*). So leitura e impressao.              |
//+------------------------------------------------------------------+
#property script_show_inputs
#property version   "1.00"

void OnStart()
  {
   Print("[GVP] inicio | TimeLocal=", TimeToString(TimeLocal(), TIME_DATE | TIME_SECONDS),
         " | TimeCurrent=", TimeToString(TimeCurrent(), TIME_DATE | TIME_SECONDS),
         " | total=", GlobalVariablesTotal());

   int total = GlobalVariablesTotal();
   int achados = 0;

   for(int i = 0; i < total; i++)
     {
      string nome = GlobalVariableName(i);

      if(StringFind(nome, "XAI_LG_") != 0 && StringFind(nome, "datasaved") < 0)
         continue;

      double v = GlobalVariableGet(nome);
      achados++;
      Print("[GVP] ", nome, " = ", DoubleToString(v, 0),
            " (", (v > 1000000.0 ? TimeToString((datetime)(long)v, TIME_DATE | TIME_SECONDS) : "n/a"), ")");
     }

   Print("[GVP] filtradas=", achados, " de ", total);

   string alvos[3] = {"XAI_LG_datasaved_BTCUSD", "XAI_LG_datasaved_ETHUSD", "XAI_LG_datasaved_SOLUSD"};

   for(int k = 0; k < 3; k++)
     {
      bool existe = GlobalVariableCheck(alvos[k]);
      double v = existe ? GlobalVariableGet(alvos[k]) : 0.0;
      Print("[GVP] alvo ", alvos[k], " | existe=", (existe ? "SIM" : "NAO"),
            " | valor=", DoubleToString(v, 0),
            " | quando=", (v > 1000000.0 ? TimeToString((datetime)(long)v, TIME_DATE | TIME_SECONDS) : "n/a"),
            " | idade_seg=", (v > 1000000.0 ? (long)(TimeLocal() - (datetime)(long)v) : -1));
     }

   Print("[GVP] fim");
  }
//+------------------------------------------------------------------+
