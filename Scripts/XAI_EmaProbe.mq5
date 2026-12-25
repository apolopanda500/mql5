//+------------------------------------------------------------------+
//| XAI_EmaProbe.mq5 - sonda de LEITURA (nao negocia, nao altera nada)|
//|                                                                  |
//| v1.2.197 - P1.3595: replica EXACTAMENTE o que o EA faz em        |
//| Core/SignalCore.mqh -> SignalEmaFromCloses(), e conta quantas     |
//| barras da propria serie estao FORA da banda de 25% contra o bid.  |
//|                                                                  |
//| MEDIDO em 10/11/2026 15:50:17, na instancia USDSGD (quem mediu != |
//| simbolo, o mesmo caso do EA):                                     |
//|   USDBRL | copiadas=810 | min=4.98330 | max=89658.77740          |
//|   USDCOP | copiadas=810 | min=0.08000 | max=8965790.44000        |
//| A semente da EMA200 e SANE (USDBRL 5.17614, USDCOP 3675.14030) e  |
//| a EMA final e LIXO (3045.43740 e 58284.59990): ha barras          |
//| corrompidas DENTRO do bloco copiado, e tanto a EMA do handle como  |
//| a EMA dos fechos saem do mesmo lixo. A contagem e o saneamento    |
//| sao o que este script mede.                                      |
//+------------------------------------------------------------------+
#property script_show_inputs
#property version   "1.00"

input string Symbols  = "USDBRL,USDCOP,USDCNH,USDSGD,XAUUSD";
input int    Janela   = 200;   // mesmo SlowEMA do EA
input int    Precisos = 810;   // mesmo calculo do EA: janela*4+10

//+------------------------------------------------------------------+
void EmaFechos(const string s)
  {
   double fechos[];
   ArraySetAsSeries(fechos, false);

   int copiadas = CopyClose(s, PERIOD_H1, 0, Precisos, fechos);
   int erro     = GetLastError();
   int n        = ArraySize(fechos);
   double bid   = SymbolInfoDouble(s, SYMBOL_BID);

   Print("[EPROBE] ", s, " | copiadas=", copiadas, " | size=", n, " | erro=", erro,
         " | bid=", DoubleToString(bid, _Digits), " | digits=", _Digits,
         " | bars=", Bars(s, PERIOD_H1));

   if(copiadas <= 0)
      return;

   string prim = "";
   int kp = (int)MathMin(copiadas, 5);
   for(int i = 0; i < kp; i++)
      prim += DoubleToString(fechos[i], 5) + " ";

   string ult = "";
   for(int i = (int)MathMax(0, copiadas - 3); i < copiadas; i++)
      ult += DoubleToString(fechos[i], 5) + " ";

   double mn = fechos[0];
   double mx = fechos[0];
   for(int i = 1; i < copiadas; i++)
     {
      if(fechos[i] < mn) mn = fechos[i];
      if(fechos[i] > mx) mx = fechos[i];
     }

   Print("[EPROBE] ", s, " | primeiros=", prim, " | ultimos=", ult,
         " | min=", DoubleToString(mn, 5), " | max=", DoubleToString(mx, 5));

   int jan = Janela;
   double kk = 2.0 / (jan + 1.0);

   if(copiadas < jan + 3)
     {
      Print("[EPROBE] ", s, " | janela nao cabe | copiadas=", copiadas, " | janela=", jan);
      return;
     }

   // --- replica literal do EA (sem saneamento) ---
   double soma = 0.0;
   for(int c = 0; c < jan; c++)
      soma += fechos[c];

   double ema0 = soma / jan;
   double ema1 = ema0;
   double ema2 = ema0;

   for(int c = jan; c < copiadas; c++)
     {
      ema2 = ema1;
      ema1 = ema0;
      ema0 = fechos[c] * kk + ema0 * (1.0 - kk);
     }

   Print("[EPROBE] ", s, " | EMA", jan, " CRUA | semente=", DoubleToString(soma / jan, 5),
         " | ema1=", DoubleToString(ema1, 5), " | ema2=", DoubleToString(ema2, 5),
         " | desvio%= ", DoubleToString(bid > 0.0 ? (MathAbs(ema1 - bid) / bid * 100.0) : 0.0, 2));

   // --- quantas barras da PROPRIA serie estao fora da banda de 25% ---
   double lo = bid * 0.75;
   double hi = bid * 1.25;
   int fora = 0;
   int primeiroFora = -1;
   int ultimoFora = -1;
   string culpados = "";

   for(int i = 0; i < copiadas; i++)
     {
      if(fechos[i] < lo || fechos[i] > hi)
        {
         fora++;
         if(primeiroFora < 0)
            primeiroFora = i;
         ultimoFora = i;
         if(fora <= 6)
            culpados += "[" + IntegerToString(i) + "]=" + DoubleToString(fechos[i], 5) + " ";
        }
     }

   Print("[EPROBE] ", s, " | fora da banda=", fora, " de ", copiadas,
         " | primeiro=", primeiroFora, " | ultimo=", ultimoFora,
         " | indice 0 = mais antiga | exemplos=", culpados);

   // --- EMA sobre a SUBSERIE SANA (mesma janela, so barras dentro da banda) ---
   int sanas = copiadas - fora;

   if(sanas < jan + 3)
     {
      Print("[EPROBE] ", s, " | EMA", jan, " SANEADA | barras sanas insuficientes | sanas=", sanas,
            " | janela=", jan);
      return;
     }

   double sane[];
   ArrayResize(sane, sanas);
   int j = 0;

   for(int i = 0; i < copiadas; i++)
      if(fechos[i] >= lo && fechos[i] <= hi)
         sane[j++] = fechos[i];

   double soma2 = 0.0;
   for(int c = 0; c < jan; c++)
      soma2 += sane[c];

   double e0 = soma2 / jan;
   double e1 = e0;
   double e2 = e0;

   for(int c = jan; c < sanas; c++)
     {
      e2 = e1;
      e1 = e0;
      e0 = sane[c] * kk + e0 * (1.0 - kk);
     }

   Print("[EPROBE] ", s, " | EMA", jan, " SANEADA | sanas=", sanas,
         " | ema1=", DoubleToString(e1, 5), " | ema2=", DoubleToString(e2, 5),
         " | desvio%= ", DoubleToString(bid > 0.0 ? (MathAbs(e1 - bid) / bid * 100.0) : 0.0, 2));
  }

//+------------------------------------------------------------------+
void OnStart()
  {
   string parts[];
   int n = StringSplit(Symbols, ',', parts);

   Print("[EPROBE] inicio | quem mediu=", _Symbol, " | periodo do grafico=", (int)Period(),
         " | simbolos=", n);

   for(int i = 0; i < n; i++)
     {
      string s = parts[i];
      StringTrimLeft(s);
      StringTrimRight(s);

      if(s == "")
         continue;

      EmaFechos(s);
     }

   Print("[EPROBE] FIM");
  }
//+------------------------------------------------------------------+
