//+------------------------------------------------------------------+
//| RW_DiagGlobals.mq5                                               |
//| Diagnostico das GlobalVariables usadas pelo cooldown do RiskWatch.|
//|                                                                  |
//| Escreve uma variavel de teste, le de volta, confirma se persiste e |
//| apaga-a no fim. Nao toca em posicoes nem em ordens.               |
//+------------------------------------------------------------------+
#property copyright "RiskWatch"
#property version   "1.00"
#property description "Testa escrita/leitura de GlobalVariable no terminal."

#define DIAG_NAME "RW_diag_probe"

void OnStart()
  {
   const double value = (double)(long)TimeLocal();

   PrintFormat("[DIAG] TimeLocal=%I64d | total_variaveis=%d", (long)value, GlobalVariablesTotal());

   const datetime written = GlobalVariableSet(DIAG_NAME, value);

   if(written == 0)
     {
      PrintFormat("[DIAG] GlobalVariableSet FALHOU | erro=%d", GetLastError());
      return;
     }

   Sleep(1500);

   const bool exists = GlobalVariableCheck(DIAG_NAME);
   const double back = (exists ? GlobalVariableGet(DIAG_NAME) : -1.0);
   const datetime lastTime = GlobalVariableTime(DIAG_NAME);

   PrintFormat("[DIAG] existe=%s | valor_escrito=%.0f | valor_lido=%.0f | igual=%s | gravado_em=%s",
               (exists ? "sim" : "nao"), value, back,
               (MathAbs(back - value) < 0.5 ? "sim" : "nao"),
               TimeToString(lastTime, TIME_DATE | TIME_SECONDS));

   if(GlobalVariableDel(DIAG_NAME))
      PrintFormat("[DIAG] variavel de teste apagada | RESULTADO: %s",
                  (exists && MathAbs(back - value) < 0.5 ? "GLOBALS OK" : "GLOBALS COM PROBLEMA"));
   else
      PrintFormat("[DIAG] falha ao apagar a variavel de teste | erro=%d", GetLastError());
  }
//+------------------------------------------------------------------+