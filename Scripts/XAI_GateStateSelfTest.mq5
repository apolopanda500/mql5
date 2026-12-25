// XAI_GateStateSelfTest v1.1 - prova isolada de Core/GateState.mqh (P1.3743)
//
// NAO negocia nada: nao abre, fecha, altera nem avalia ordem nenhuma. Trabalha
// com simbolos ficticios GATETEST* que nao existem em Market Watch, para que o
// latch de um simbolo real nunca seja tocado por este teste.
//
// T1 CAMINHO FELIZ: grava, le, apaga as GlobalVariable (que e o que a recarga
//    do EA faz), restaura do ficheiro e confirma as tres chaves.
// T2 OUTRA CONTA: um ficheiro gravado com outro login nao e lido nem
//    restaurado nesta conta (o login esta no nome E dentro do ficheiro).
// T3 FICHEIRO CORROMPIDO: conteudo invalido nao e lido como estado valido.
// T4 ESTADO EXPIRADO: vela com 3 dias nao e restaurada (GATE_STATE_MAX_AGE).
// Limpa tudo no fim (variaveis e ficheiros).
#property strict
#property version   "1.100"
#property script_show_inputs

#include "..\Experts\XAU_AI_PRO\Core\GateState.mqh"

#define T_LATCH "XAI_PRO_LATCH_"
#define T_CLAIM "XAI_PRO_OPENCLAIM_"
#define T_LAST  "XAI_PRO_LASTTRADE_"

bool ChaveExiste(string prefixo, string simbolo, long login, datetime vela)
{
   if(prefixo == T_LATCH)
      return(GlobalVariableCheck(prefixo + simbolo + "_" +
                                 IntegerToString((long)vela)));

   return(GlobalVariableCheck(prefixo + simbolo + "_" +
                              IntegerToString(login)));
}

void LimparSimbolo(string simbolo, long login, datetime vela)
{
   GlobalVariableDel(T_LATCH + simbolo + "_" + IntegerToString((long)vela));
   GlobalVariableDel(T_CLAIM + simbolo + "_" + IntegerToString(login));
   GlobalVariableDel(T_LAST  + simbolo + "_" + IntegerToString(login));
   FileDelete(GateStateFileName(simbolo, login), FILE_COMMON);
}

void OnStart()
{
   long     login  = (long)AccountInfoInteger(ACCOUNT_LOGIN);
   datetime agora  = TimeCurrent();
   datetime vela   = (datetime)((((long)agora / 300) * 300) - 300);
   int      falhas = 0;

   Print("[GATETEST] inicio | conta=", login, " | vela=",
         TimeToString(vela, TIME_DATE|TIME_MINUTES));

   //================== T1: caminho feliz ==================
   {
      string sym = "GATETEST";
      LimparSimbolo(sym, login, vela);

      bool gravou = GateStateSave(sym, login, (double)vela, (double)vela,
                                  (double)agora);
      double lb = 0.0, cb = 0.0, lt = 0.0;
      bool   leu = GateStateLoad(sym, login, lb, cb, lt);
      bool   igual = (leu && (long)lb == (long)vela && (long)cb == (long)vela);

      GlobalVariableDel(T_LATCH + sym + "_" + IntegerToString((long)vela));
      GlobalVariableDel(T_CLAIM + sym + "_" + IntegerToString(login));
      GlobalVariableDel(T_LAST  + sym + "_" + IntegerToString(login));

      int restaurados = GateStateRestoreAll(T_LATCH, T_CLAIM, T_LAST, login);

      bool ok = ChaveExiste(T_LATCH, sym, login, vela)
                && ChaveExiste(T_CLAIM, sym, login, vela)
                && ChaveExiste(T_LAST,  sym, login, vela);

      if(!gravou || !igual || !ok)
         falhas++;

      Print("[GATETEST] T1 caminho feliz | gravou=", (gravou ? "SIM" : "NAO"),
            " | leu=", (leu ? "SIM" : "NAO"),
            " | leitura igual=", (igual ? "SIM" : "NAO"),
            " | restaurados=", restaurados,
            " | tres chaves=", (ok ? "SIM" : "NAO"),
            " | ", ((gravou && igual && ok) ? "PASS" : "FALHA"));

      LimparSimbolo(sym, login, vela);
   }

   //================== T2: ficheiro de outra conta ==================
   {
      string sym       = "GATETEST2";
      long   outraConta = 999999999;

      LimparSimbolo(sym, outraConta, vela);
      GateStateSave(sym, outraConta, (double)vela, (double)vela, (double)agora);

      double lb = 0.0, cb = 0.0, lt = 0.0;
      bool   leu = GateStateLoad(sym, login, lb, cb, lt);

      GlobalVariableDel(T_LATCH + sym + "_" + IntegerToString((long)vela));
      GlobalVariableDel(T_CLAIM + sym + "_" + IntegerToString(login));
      GlobalVariableDel(T_LAST  + sym + "_" + IntegerToString(login));

      GateStateRestoreAll(T_LATCH, T_CLAIM, T_LAST, login);

      bool criou = ChaveExiste(T_LATCH, sym, login, vela)
                   || ChaveExiste(T_CLAIM, sym, login, vela)
                   || ChaveExiste(T_LAST,  sym, login, vela);

      if(leu || criou)
         falhas++;

      Print("[GATETEST] T2 outra conta | leu estado alheio=",
            (leu ? "SIM (defeito)" : "NAO"),
            " | semeou chave nesta conta=", (criou ? "SIM (defeito)" : "NAO"),
            " | ", ((!leu && !criou) ? "PASS" : "FALHA"));

      LimparSimbolo(sym, outraConta, vela);
   }

   //================== T3: ficheiro corrompido ==================
   {
      string sym = "GATETEST3";
      LimparSimbolo(sym, login, vela);

      int h = FileOpen(GateStateFileName(sym, login),
                       FILE_WRITE|FILE_BIN|FILE_COMMON);

      if(h != INVALID_HANDLE)
        {
         FileWriteInteger(h, 123456789, INT_VALUE);   // tag invalida
         FileWriteInteger(h, 99,        INT_VALUE);   // versao invalida
         FileWriteLong(h, login);
         FileWriteDouble(h, (double)vela);
         FileWriteDouble(h, (double)vela);
         FileWriteDouble(h, (double)agora);
         FileClose(h);
        }

      double lb = 0.0, cb = 0.0, lt = 0.0;
      bool   leu = GateStateLoad(sym, login, lb, cb, lt);

      GlobalVariableDel(T_LATCH + sym + "_" + IntegerToString((long)vela));
      GateStateRestoreAll(T_LATCH, T_CLAIM, T_LAST, login);

      bool criou = ChaveExiste(T_LATCH, sym, login, vela);

      if(leu || criou)
         falhas++;

      Print("[GATETEST] T3 ficheiro corrompido | leu=",
            (leu ? "SIM (defeito)" : "NAO"),
            " | semeou chave=", (criou ? "SIM (defeito)" : "NAO"),
            " | ", ((!leu && !criou) ? "PASS" : "FALHA"));

      LimparSimbolo(sym, login, vela);
   }

   //================== T4: estado expirado ==================
   {
      string   sym    = "GATETEST4";
      datetime velha  = (datetime)((long)vela - 3 * 86400);   // 3 dias
      datetime velho  = (datetime)((long)agora - 3 * 86400);

      LimparSimbolo(sym, login, velha);
      GateStateSave(sym, login, (double)velha, (double)velha, (double)velho);

      GlobalVariableDel(T_LATCH + sym + "_" + IntegerToString((long)velha));
      GateStateRestoreAll(T_LATCH, T_CLAIM, T_LAST, login);

      bool criou = ChaveExiste(T_LATCH, sym, login, velha);

      if(criou)
         falhas++;

      Print("[GATETEST] T4 estado expirado | vela=",
            TimeToString(velha, TIME_DATE|TIME_MINUTES),
            " | semeou chave=", (criou ? "SIM (defeito)" : "NAO"),
            " | ", (criou ? "FALHA" : "PASS"));

      LimparSimbolo(sym, login, velha);
   }

   Print("[GATETEST] RESUMO | testes=4 | falhas=", falhas, " | RESULTADO=",
         (falhas == 0 ? "PASS" : "FALHA"));
}