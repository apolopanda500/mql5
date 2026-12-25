//+------------------------------------------------------------------+
//| RW_ClearCooldown.mq5                                             |
//| Limpa o cooldown persistido pelos alertas do RiskWatch.           |
//|                                                                  |
//| O cooldown de cada alerta fica numa GlobalVariable "RW_cd_*" para  |
//| sobreviver a reinicios. Este script apaga essas variaveis, de modo |
//| que os alertas possam voltar a disparar imediatamente.            |
//|                                                                  |
//| Nao negocia nem altera posicoes: so apaga variaveis globais com    |
//| o prefixo RW_cd_.                                                 |
//+------------------------------------------------------------------+
#property copyright "RiskWatch"
#property version   "1.00"
#property description "Apaga o cooldown RW_cd_* dos alertas do RiskWatch."

#define RW_CD_PREFIX "RW_cd_"

void OnStart()
  {
   const int total = GlobalVariablesTotal();
   string victims[];
   int found = 0;

   for(int i = 0; i < total; i++)
     {
      const string name = GlobalVariableName(i);

      if(StringFind(name, RW_CD_PREFIX) != 0)
         continue;

      ArrayResize(victims, found + 1);
      victims[found] = name;
      found++;
     }

   int deleted = 0;

   for(int i = 0; i < found; i++)
     {
      if(GlobalVariableDel(victims[i]))
         deleted++;
      else
         PrintFormat("[RW] falha ao apagar %s | erro=%d", victims[i], GetLastError());
     }

   PrintFormat("[RW] cooldown limpo | encontrados=%d | apagados=%d", found, deleted);
  }
//+------------------------------------------------------------------+