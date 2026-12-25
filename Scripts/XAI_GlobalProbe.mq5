//+------------------------------------------------------------------+
//|                                              XAI_GlobalProbe.mq5 |
//| Sonda de diagnostico. NAO negoceia, NAO escreve ficheiros.        |
//| Le as variaveis globais do terminal (bastao do pipeline, etc.) e  |
//| imprime-as no journal de especialistas.                           |
//+------------------------------------------------------------------+
#property script_show_inputs
#property strict

input string InpPrefixo = "XAI_PRO_";   // Prefixo das variaveis globais

void OnStart()
{
   int total = GlobalVariablesTotal();

   PrintFormat("[GPROBE] inicio | chart=%s | symbol=%s | total_globais=%d | prefixo=%s",
               IntegerToString((long)ChartID()), _Symbol, total, InpPrefixo);

   int achados = 0;

   for(int i = 0; i < total; i++)
     {
      string nome = GlobalVariableName(i);

      if(StringFind(nome, InpPrefixo) != 0)
         continue;

      datetime t = GlobalVariableTime(nome);
      double   v = GlobalVariableGet(nome);

      PrintFormat("[GPROBE] %s = %s | marca=%s | idade_s=%d",
                  nome,
                  DoubleToString(v, 0),
                  TimeToString(t, TIME_DATE | TIME_SECONDS),
                  (int)(TimeLocal() - t));

      achados++;
     }

   PrintFormat("[GPROBE] fim | achados=%d | agora=%s",
               achados, TimeToString(TimeLocal(), TIME_DATE | TIME_SECONDS));
}
//+------------------------------------------------------------------+
