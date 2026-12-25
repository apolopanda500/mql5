//+------------------------------------------------------------------+
//|                                          XAU_MagicZeroAudit.mq5  |
//|  Auditor READ-ONLY de posicoes e ordens com magic 0 (P1.3639).   |
//+------------------------------------------------------------------+
// PORQUE EXISTE
// ------------
// MEDIDO em 13/11/2026: o adaptador externo `mascote-copilot\mt5_adapter`
// enviou ordens reais na conta 113568614 com magic 0 (11381095235 as
// 05:02:49 e 11381273395 as 05:18:58, EURUSD buy 0,01). O EA so conhece
// as posicoes com o seu proprio magic (2026001), por isso uma posicao
// magic 0 fica INVISIVEL ao RealGuardCountUnarmedPositions, ao envelope
// de risco aberto (RiscoAbertoUSD), ao MaxOpenPositions e ao orcamento
// do dia. Este script existe para tornar isso visivel, e nada mais.
//
// O QUE ESTE SCRIPT NAO FAZ (por desenho, nao por esquecimento)
// -----------------------------------------------------------
//   - nao abre, fecha, modifica nem cancela ordem nenhuma;
//   - nao chama OrderSend, CTrade, PositionClose nem OrderDelete;
//   - nao escreve no EA, no .ex5, no DECLARADO.json nem nos .chr;
//   - nao toca em inputs, graficos ou perfis.
//
// O QUE FAZ
// ---------
//   - le posicoes e ordens da conta ligada;
//   - separa magic 0 (nao declarado) de magic != 0;
//   - escreve CSV em MQL5\Files (uma linha por posicao/ordem);
//   - imprime no journal um resumo com a contagem e o simbolo.
//
// Correr: arrastar para um grafico qualquer. Nao precisa de grafico do
// simbolo auditado. O ficheiro sai em MQL5\Files\<OutFile>.
//+------------------------------------------------------------------+
#property copyright "XAU_AI_PRO"
#property version   "1.00"
#property script_show_inputs
#property strict

input string OutFile      = "magic_zero_audit.csv"; // ficheiro CSV em MQL5\Files
input bool   IncludeOther = true;                   // true = inclui tambem as magic != 0 no CSV

// Magic do EA XAU_AI_PRO declarado em DECLARADO.json (inputs.MagicNumber).
// Constante de leitura: se o EA mudar de magic, mudar aqui tambem.
#define EA_MAGIC 2026001

//+------------------------------------------------------------------+
void WriteCsvHeader(int h)
{
   FileWrite(h,
             "tipo",            // POSITION | ORDER
             "ticket",
             "simbolo",
             "lado",            // buy | sell | buy_limit ...
             "volume",
             "preco_abertura",
             "preco_atual",
             "sl",
             "tp",
             "magic",
             "comentario",
             "hora_servidor",
             "lucro",
             "declarado_pelo_ea"); // true quando magic == EA_MAGIC
}

//+------------------------------------------------------------------+
//| Lado de uma POSICAO. Existe separado porque ENUM_POSITION_TYPE e |
//| ENUM_ORDER_TYPE partilham os valores 0/1: um switch unico da      |
//| 'case value already used'.                                       |
//+------------------------------------------------------------------+
string PositionSideToString(long ptype)
{
   if(ptype == (long)POSITION_TYPE_BUY)  return("buy");
   if(ptype == (long)POSITION_TYPE_SELL) return("sell");
   return("desconhecido");
}

//+------------------------------------------------------------------+
//| Lado de uma ORDEM (inclui os tipos pendentes).                   |
//+------------------------------------------------------------------+
string OrderSideToString(long otype)
{
   if(otype == (long)ORDER_TYPE_BUY)              return("buy");
   if(otype == (long)ORDER_TYPE_SELL)             return("sell");
   if(otype == (long)ORDER_TYPE_BUY_LIMIT)        return("buy_limit");
   if(otype == (long)ORDER_TYPE_SELL_LIMIT)       return("sell_limit");
   if(otype == (long)ORDER_TYPE_BUY_STOP)         return("buy_stop");
   if(otype == (long)ORDER_TYPE_SELL_STOP)        return("sell_stop");
   if(otype == (long)ORDER_TYPE_BUY_STOP_LIMIT)   return("buy_stop_limit");
   if(otype == (long)ORDER_TYPE_SELL_STOP_LIMIT)  return("sell_stop_limit");
   return("desconhecido");
}

//+------------------------------------------------------------------+
int DigitsOf(const string sym)
{
   long d = SymbolInfoInteger(sym, SYMBOL_DIGITS);
   if(d <= 0 || d > 10)
      return(5);
   return((int)d);
}

//+------------------------------------------------------------------+
void OnStart()
{
   int    totalPos    = PositionsTotal();
   int    totalOrd    = OrdersTotal();
   int    posZero     = 0;
   int    ordZero     = 0;
   int    posDeclar   = 0;
   string simbolosZero = "";

   int h = FileOpen(OutFile, FILE_WRITE|FILE_CSV|FILE_ANSI, ';');
   if(h == INVALID_HANDLE)
   {
      Print("[AUDIT] nao consegui escrever ", OutFile, " | erro=", GetLastError());
      return;
   }
   WriteCsvHeader(h);

   //---------------- POSICOES ----------------
   for(int i = 0; i < totalPos; i++)
   {
      ulong ticket = PositionGetTicket(i);
      if(ticket == 0)
         continue;

      long   magic = (long)PositionGetInteger(POSITION_MAGIC);
      string sym   = PositionGetString(POSITION_SYMBOL);
      bool   doEa  = (magic == (long)EA_MAGIC);

      if(magic == 0)
      {
         posZero++;
         if(StringLen(simbolosZero) < 200 && StringFind(simbolosZero, sym) < 0)
            simbolosZero = simbolosZero + sym + " ";
      }
      else if(doEa)
         posDeclar++;

      if(magic == 0 || IncludeOther)
      {
         int dg = DigitsOf(sym);
         FileWrite(h, "POSITION",
                   (string)ticket,
                   sym,
                   PositionSideToString((long)PositionGetInteger(POSITION_TYPE)),
                   DoubleToString(PositionGetDouble(POSITION_VOLUME), 2),
                   DoubleToString(PositionGetDouble(POSITION_PRICE_OPEN), dg),
                   DoubleToString(PositionGetDouble(POSITION_PRICE_CURRENT), dg),
                   DoubleToString(PositionGetDouble(POSITION_SL), dg),
                   DoubleToString(PositionGetDouble(POSITION_TP), dg),
                   (string)magic,
                   PositionGetString(POSITION_COMMENT),
                   TimeToString((datetime)PositionGetInteger(POSITION_TIME), TIME_DATE|TIME_SECONDS),
                   DoubleToString(PositionGetDouble(POSITION_PROFIT), 2),
                   (doEa ? "true" : "false"));
      }
   }

   //---------------- ORDENS PENDENTES ----------------
   for(int i = 0; i < totalOrd; i++)
   {
      ulong ticket = OrderGetTicket(i);
      if(ticket == 0)
         continue;

      long   magic = (long)OrderGetInteger(ORDER_MAGIC);
      string sym   = OrderGetString(ORDER_SYMBOL);
      bool   doEa  = (magic == (long)EA_MAGIC);

      if(magic == 0)
      {
         ordZero++;
         if(StringLen(simbolosZero) < 200 && StringFind(simbolosZero, sym) < 0)
            simbolosZero = simbolosZero + sym + " ";
      }

      if(magic == 0 || IncludeOther)
      {
         int dg = DigitsOf(sym);
         FileWrite(h, "ORDER",
                   (string)ticket,
                   sym,
                   OrderSideToString((long)OrderGetInteger(ORDER_TYPE)),
                   DoubleToString(OrderGetDouble(ORDER_VOLUME_CURRENT), 2),
                   DoubleToString(OrderGetDouble(ORDER_PRICE_OPEN), dg),
                   "",
                   DoubleToString(OrderGetDouble(ORDER_SL), dg),
                   DoubleToString(OrderGetDouble(ORDER_TP), dg),
                   (string)magic,
                   OrderGetString(ORDER_COMMENT),
                   TimeToString((datetime)OrderGetInteger(ORDER_TIME_SETUP), TIME_DATE|TIME_SECONDS),
                   "",
                   (doEa ? "true" : "false"));
      }
   }

   FileClose(h);

   Print("[AUDIT] posicoes=", totalPos, " | com magic 0=", posZero,
         " | do EA (magic ", (string)EA_MAGIC, ")=", posDeclar,
         " | ordens=", totalOrd, " | ordens com magic 0=", ordZero,
         " | simbolos com magic 0: ", (StringLen(simbolosZero) > 0 ? simbolosZero : "nenhum"));
   Print("[AUDIT] CSV escrito em MQL5\\Files\\", OutFile,
         " | este script NAO enviou, alterou nem cancelou nada");
}
//+------------------------------------------------------------------+
