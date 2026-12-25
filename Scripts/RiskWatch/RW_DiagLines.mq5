//+------------------------------------------------------------------+
//| RW_DiagLines.mq5                                                 |
//| Mostra como o terminal expoe o texto das linhas horizontais.      |
//| Nao altera nada: apenas le os objectos do grafico actual.         |
//+------------------------------------------------------------------+
#property copyright "RiskWatch"
#property version   "1.00"
#property description "Diagnostico das linhas horizontais (texto/tooltip/preco)."

void OnStart()
  {
   const int total = ObjectsTotal(0, 0, OBJ_HLINE);
   PrintFormat("[DIAG] linhas horizontais=%d", total);

   for(int i = 0; i < total; i++)
     {
      const string name = ObjectName(0, i, 0, OBJ_HLINE);

      PrintFormat("[DIAG] %s | text='%s' | tooltip='%s' | preco=%.2f",
                  name,
                  ObjectGetString(0, name, OBJPROP_TEXT),
                  ObjectGetString(0, name, OBJPROP_TOOLTIP),
                  ObjectGetDouble(0, name, OBJPROP_PRICE, 0));
     }
  }
//+------------------------------------------------------------------+