// XAI_ReconCheck v1.0 - relatorio de reconciliacao (GATE F2, item F2.7)
//
// SOMENTE LEITURA: nao abre, fecha, altera nem avalia ordem nenhuma; nao escreve
// em GlobalVariable nem em ficheiro; nao toca em inputs do EA. Mostra, para a
// conta ligada, o que o EA tem de facto em maos e o que esta gravado nas
// guardas de entrada, para que qualquer divergencia depois de uma recarga seja
// visivel em vez de suposta.
//
// Serve para responder, em 10 segundos e sem interpretar 4 000 linhas de
// journal, as perguntas do F2.7:
//   - quantas posicoes deste magic existem, com que SL/TP/volume/ticket;
//   - quantas posicoes ALHEIAS estao abertas no mesmo simbolo (guarda manual);
//   - quantas ordens pendentes sao deste magic e quantas nao;
//   - que latch/claim/ultimo trade estao gravados em disco por simbolo e se a
//     chave viva no cliente concorda com o ficheiro;
//   - quanto intervalo minimo ainda falta por simbolo;
//   - margem em uso, equity e o teto de exposicao em vigor.
#property strict
#property version   "1.000"
#property script_show_inputs

#include "..\Experts\XAU_AI_PRO\Core\GateState.mqh"

#define R_LATCH "XAI_PRO_LATCH_"
#define R_CLAIM "XAI_PRO_OPENCLAIM_"
#define R_LAST  "XAI_PRO_LASTTRADE_"

input long   MagicEA                = 2026001;   // magic do EA (configuracao viva)
input double MaxExposurePercentRef  = 20.0;      // so para calcular o teto mostrado
input int    MinSecondsBetweenTradesRef = 60;    // idem, para mostrar a folga

void OnStart()
{
   long     login   = (long)AccountInfoInteger(ACCOUNT_LOGIN);
   datetime agora   = TimeCurrent();
   string   sufixo  = "_" + IntegerToString(login);

   Print("[RECON] inicio | conta=", login, " | magic=", MagicEA,
         " | servidor=", TimeToString(agora, TIME_DATE|TIME_SECONDS));

   //=================== POSICOES ===================
   int proprias = 0, alheias = 0;

   for(int i = PositionsTotal() - 1; i >= 0; i--)
     {
      ulong tk = PositionGetTicket(i);

      if(tk == 0 || !PositionSelectByTicket(tk))
         continue;

      bool   minha = ((long)PositionGetInteger(POSITION_MAGIC) == MagicEA);
      string sym   = PositionGetString(POSITION_SYMBOL);
      long   tipo  = PositionGetInteger(POSITION_TYPE);

      Print("[RECON] posicao ", (minha ? "PROPRIA" : "ALHEIA"), " #", tk,
            " | ", sym, " | ", (tipo == POSITION_TYPE_BUY ? "BUY" : "SELL"),
            " | vol=", DoubleToString(PositionGetDouble(POSITION_VOLUME), 2),
            " | open=", DoubleToString(PositionGetDouble(POSITION_PRICE_OPEN), 2),
            " | sl=", DoubleToString(PositionGetDouble(POSITION_SL), 2),
            " | tp=", DoubleToString(PositionGetDouble(POSITION_TP), 2),
            " | lucro=", DoubleToString(PositionGetDouble(POSITION_PROFIT), 2));

      if(minha)
         proprias++;
      else
         alheias++;
     }

   Print("[RECON] posicoes | proprias=", proprias, " | alheias=", alheias);

   //=================== ORDENS PENDENTES ===================
   int pendProprias = 0, pendAlheias = 0;

   for(int i = OrdersTotal() - 1; i >= 0; i--)
     {
      ulong tk = OrderGetTicket(i);

      if(tk == 0)
         continue;

      bool   minha = ((long)OrderGetInteger(ORDER_MAGIC) == MagicEA);
      string sym   = OrderGetString(ORDER_SYMBOL);

      Print("[RECON] ordem ", (minha ? "PROPRIA" : "ALHEIA"), " #", tk,
            " | ", sym,
            " | tipo=", (int)OrderGetInteger(ORDER_TYPE),
            " | vol=", DoubleToString(OrderGetDouble(ORDER_VOLUME_CURRENT), 2),
            " | preco=", DoubleToString(OrderGetDouble(ORDER_PRICE_OPEN), 2),
            " | motivo=", (int)OrderGetInteger(ORDER_REASON));

      if(minha)
         pendProprias++;
      else
         pendAlheias++;
     }

   Print("[RECON] ordens | proprias=", pendProprias,
         " | alheias=", pendAlheias);

   //=================== ESTADO GRAVADO EM DISCO ===================
   string found = "";
   long   fh    = FileFindFirst(GATE_STATE_FOLDER + "\\gate_*.bin", found, FILE_COMMON);

   int vistos = 0, desteLogin = 0;

   if(fh == INVALID_HANDLE)
      Print("[RECON] disco | sem ficheiros de guarda nesta pasta");
   else
     {
      do
        {
         vistos++;

         string base = found;
         int    p1   = StringFind(base, "gate_");

         if(p1 < 0)
            continue;

         string resto = StringSubstr(base, p1 + 5);
         int    p2    = StringFind(resto, "_");

         if(p2 <= 0)
            continue;

         string sym   = StringSubstr(resto, 0, p2);
         string dono  = StringSubstr(resto, p2 + 1);

         double lb = 0.0, cb = 0.0, lt = 0.0;
         bool   leu = GateStateLoad(sym, (long)StringToInteger(dono), lb, cb, lt);

         if(!leu)
           {
            Print("[RECON] disco | ", found, " | ilegivel ou de outro formato");
            continue;
           }

         if(dono != IntegerToString(login))
           {
            Print("[RECON] disco | ", found,
                  " | de OUTRA conta (", dono, ") - nao se aplica a esta");
            continue;
           }

         desteLogin++;

         bool   latchVivo = (lb > 0.0)
                            && GlobalVariableCheck(R_LATCH + sym + "_" +
                                                   IntegerToString((long)lb));
         double claimVivo = 0.0;

         if(GlobalVariableCheck(R_CLAIM + sym + sufixo))
            claimVivo = GlobalVariableGet(R_CLAIM + sym + sufixo);

         long falta = 0;

         if(lt > 0.0)
            falta = MinSecondsBetweenTradesRef - ((long)agora - (long)lt);

         Print("[RECON] guarda | ", sym,
               " | latch=", (lb > 0.0 ? TimeToString((datetime)((long)lb), TIME_DATE|TIME_MINUTES) : "sem"),
               " | viva=", (latchVivo ? "SIM" : "NAO"),
               " | claim=", (cb > 0.0 ? TimeToString((datetime)((long)cb), TIME_DATE|TIME_MINUTES) : "livre"),
               " | claim vivo=", DoubleToString(claimVivo, 0),
               " | ultimo trade=", (lt > 0.0 ? IntegerToString((long)agora - (long)lt) + "s atras" : "sem registo"),
               " | folga intervalo=", IntegerToString(falta > 0 ? falta : 0), "s");
        }
      while(FileFindNext(fh, found));

      FileFindClose(fh);
     }

   Print("[RECON] disco | ficheiros=", vistos, " | desta conta=", desteLogin);

   //=================== CONTA ===================
   double equity   = AccountInfoDouble(ACCOUNT_EQUITY);
   double saldo    = AccountInfoDouble(ACCOUNT_BALANCE);
   double margem   = AccountInfoDouble(ACCOUNT_MARGIN);
   double livre    = AccountInfoDouble(ACCOUNT_MARGIN_FREE);
   double tetoExp  = equity * MaxExposurePercentRef / 100.0;

   Print("[RECON] conta | saldo=", DoubleToString(saldo, 2),
         " | equity=", DoubleToString(equity, 2),
         " | margem em uso=", DoubleToString(margem, 2),
         " | margem livre=", DoubleToString(livre, 2),
         " | teto exposicao=", DoubleToString(tetoExp, 2),
         " (", DoubleToString(MaxExposurePercentRef, 2), "% do equity)",
         " | dentro do teto=", (margem < tetoExp ? "SIM" : "NAO"));

   //=================== PERMISSAO DE NEGOCIACAO ===================
   // O bloqueio do P1.3748 nao se ve nos numeros da conta: ve-se aqui.
   bool mqlOk  = (bool)MQLInfoInteger(MQL_TRADE_ALLOWED);
   bool termOk = (bool)TerminalInfoInteger(TERMINAL_TRADE_ALLOWED);
   bool acctOk = (bool)AccountInfoInteger(ACCOUNT_TRADE_ALLOWED);
   bool expOk  = (bool)AccountInfoInteger(ACCOUNT_TRADE_EXPERT);

   string causa = "nenhuma";
   if(!mqlOk)
   {
      if(termOk && acctOk && expOk)
         causa = "bit POR GRAFICO desligado (F7 > Comum > Permitir negociacao algoritmica)";
      else
         causa = "terminal ou conta sem permissao";
   }

   Print("[RECON] permissao | MQL_TRADE_ALLOWED=", (int)mqlOk,
         " TERMINAL_TRADE_ALLOWED=", (int)termOk,
         " ACCOUNT_TRADE_ALLOWED=", (int)acctOk,
         " ACCOUNT_TRADE_EXPERT=", (int)expOk,
         " | ESTE PROGRAMA (script) pode negociar=", (mqlOk ? "SIM" : "NAO"),
         " | causa=", causa,
         " | aviso=para o EA o bit e POR GRAFICO - confirmar em [DIAGSCAN]/[TRADE BLOCK] no journal do EA");

   //=================== VEREDITO ===================
   string veredito = "RECONCILIADO";

   if(proprias > 0 && desteLogin == 0)
      veredito = "DIVERGENCIA: ha posicao do EA sem guarda gravada";

   if(proprias == 0 && pendProprias == 0 && alheias > 0)
      veredito = "SEM POSICAO PROPRIA (conta com posicao alheia)";

   Print("[RECON] veredito | ", veredito,
         " | proprias=", proprias,
         " | alheias=", alheias,
         " | pendentes proprias=", pendProprias);
   Print("[RECON] fim | nenhuma ordem enviada, alterada ou fechada");
}