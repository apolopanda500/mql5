//+------------------------------------------------------------------+
//| RW_DiagDeal.mq5                                                  |
//| Diagnostico: confere os campos reais de um fecho, para garantir   |
//| que o texto do RiskWatch ("resultado = bruto + swap + comissao +  |
//| taxa") usa valores verdadeiros e nao inventados.                  |
//+------------------------------------------------------------------+
#property strict
#property description "Confere os campos de um fecho real (deals), sem negociar"
#property version   "1.00"

//+------------------------------------------------------------------+
void OnStart()
  {
   const datetime now = TimeCurrent();

   if(!HistorySelect(now - 7 * 24 * 60 * 60, now + 60))
     {
      PrintFormat("[RW][DIAG] HistorySelect falhou | erro=%d", GetLastError());
      return;
     }

   const int total = HistoryDealsTotal();
   int found = 0;

   for(int i = total - 1; i >= 0 && found < 3; i--)
     {
      const ulong ticket = HistoryDealGetTicket(i);

      if(ticket == 0)
         continue;

      const long entry = HistoryDealGetInteger(ticket, DEAL_ENTRY);

      if(entry != DEAL_ENTRY_OUT && entry != DEAL_ENTRY_OUT_BY)
         continue;

      const string sym  = HistoryDealGetString(ticket, DEAL_SYMBOL);
      const double vol  = HistoryDealGetDouble(ticket, DEAL_VOLUME);
      const double prof = HistoryDealGetDouble(ticket, DEAL_PROFIT);
      const double swap = HistoryDealGetDouble(ticket, DEAL_SWAP);
      const double comm = HistoryDealGetDouble(ticket, DEAL_COMMISSION);
      const double fee  = HistoryDealGetDouble(ticket, DEAL_FEE);
      const double net  = prof + swap + comm + fee;

      PrintFormat("[RW][DIAG] #%I64u %s %.2f lotes | bruto %.2f | swap %.2f | comissao %.2f | taxa %.2f | resultado %.2f",
                  ticket, sym, vol, prof, swap, comm, fee, net);
      found++;
     }

   if(found == 0)
      Print("[RW][DIAG] nenhum fecho nos ultimos 7 dias");
   else
      PrintFormat("[RW][DIAG] fechos conferidos=%d | resultado = bruto + swap + comissao + taxa", found);
  }
//+------------------------------------------------------------------+
