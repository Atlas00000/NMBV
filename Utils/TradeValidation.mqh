//+------------------------------------------------------------------+
//| TradeValidation.mqh                                              |
//+------------------------------------------------------------------+
#ifndef NMBV_UTILS_TRADEVALIDATION_MQH
#define NMBV_UTILS_TRADEVALIDATION_MQH

class CNmbvTradeValidation
  {
public:
   bool EnvironmentOk(const string sym, string &reason) const
     {
      if(!TerminalInfoInteger(TERMINAL_TRADE_ALLOWED))
        {
         reason = "terminal trade disabled";
         return false;
        }
      const long mode = SymbolInfoInteger(sym, SYMBOL_TRADE_MODE);
      if(mode == SYMBOL_TRADE_MODE_DISABLED)
        {
         reason = "symbol trade disabled";
         return false;
        }
      return true;
     }

   bool SpreadOk(const string sym, const int maxSpreadPoints, string &reason) const
     {
      if(maxSpreadPoints <= 0)
         return true;
      const int spread = (int)SymbolInfoInteger(sym, SYMBOL_SPREAD);
      if(spread > maxSpreadPoints)
        {
         reason = StringFormat("spread %d > max %d", spread, maxSpreadPoints);
         return false;
        }
      return true;
     }

   bool BalanceOk(const string sym, const double minBalance, string &reason) const
     {
      if(minBalance <= 0.0)
         return true;
      const double bal = AccountInfoDouble(ACCOUNT_BALANCE);
      if(bal < minBalance)
        {
         reason = StringFormat("%s balance %.2f < min %.2f", sym, bal, minBalance);
         return false;
        }
      return true;
     }

   bool FreeMarginOk(const string sym, const double minFreeMarginPct, string &reason) const
     {
      if(minFreeMarginPct <= 0.0)
         return true;
      const double equity = AccountInfoDouble(ACCOUNT_EQUITY);
      const double free = AccountInfoDouble(ACCOUNT_MARGIN_FREE);
      if(equity <= 0.0)
         return true;
      const double pct = 100.0 * free / equity;
      if(pct < minFreeMarginPct)
        {
         reason = StringFormat("%s free margin %.1f%% < min %.1f%%", sym, pct, minFreeMarginPct);
         return false;
        }
      return true;
     }
  };

#endif // NMBV_UTILS_TRADEVALIDATION_MQH
