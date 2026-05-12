//+------------------------------------------------------------------+
//| ExecutionEngine.mqh                                              |
//+------------------------------------------------------------------+
#ifndef NMBV_EXECUTION_EXECUTIONENGINE_MQH
#define NMBV_EXECUTION_EXECUTIONENGINE_MQH

#include <Trade/Trade.mqh>
#include "../Config/Inputs.mqh"

class CNmbvExecutionEngine
  {
public:
   CNmbvExecutionEngine(): m_last_retcode(0), m_last_desc("") {}

   ENUM_ORDER_TYPE_FILLING FillingForSymbol(const string sym) const
     {
      const uint mask = (uint)SymbolInfoInteger(sym, SYMBOL_FILLING_MODE);
      if((mask & SYMBOL_FILLING_FOK) == SYMBOL_FILLING_FOK)
         return ORDER_FILLING_FOK;
      if((mask & SYMBOL_FILLING_IOC) == SYMBOL_FILLING_IOC)
         return ORDER_FILLING_IOC;
      return ORDER_FILLING_RETURN;
     }

   bool OpenMarket(const string sym, const ENUM_ORDER_TYPE type, const double vol,
                   const double sl, const double tp, const ulong magic,
                   const int deviation, const string comment)
     {
      m_trade.SetExpertMagicNumber((long)magic);
      m_trade.SetDeviationInPoints((uint)MathMax(0, deviation));
      m_trade.SetTypeFilling(FillingForSymbol(sym));
      m_trade.SetAsyncMode(false);

      MqlTradeRequest       req;
      MqlTradeCheckResult   chk;
      ZeroMemory(req);
      ZeroMemory(chk);

      req.action = TRADE_ACTION_DEAL;
      req.symbol = sym;
      req.volume = vol;
      req.type = type;
      req.price = (type == ORDER_TYPE_BUY) ? SymbolInfoDouble(sym, SYMBOL_ASK)
                    : SymbolInfoDouble(sym, SYMBOL_BID);
      req.sl = sl;
      req.tp = tp;
      req.deviation = (uint)MathMax(0, deviation);
      req.magic = (long)magic;
      req.comment = StringSubstr(comment, 0, 31);
      req.type_filling = FillingForSymbol(sym);

      if(!OrderCheck(req, chk))
        {
         m_last_retcode = chk.retcode;
         m_last_desc = chk.comment;
         return false;
        }

      const bool ok = (type == ORDER_TYPE_BUY)
                      ? m_trade.Buy(vol, sym, 0.0, sl, tp, StringSubstr(comment, 0, 31))
                      : m_trade.Sell(vol, sym, 0.0, sl, tp, StringSubstr(comment, 0, 31));
      m_last_retcode = m_trade.ResultRetcode();
      m_last_desc = m_trade.ResultRetcodeDescription();
      return ok;
     }

   uint LastRetcode() const { return m_last_retcode; }
   string LastRetcodeDesc() const { return m_last_desc; }

private:
   CTrade m_trade;
   uint   m_last_retcode;
   string m_last_desc;
  };

#endif // NMBV_EXECUTION_EXECUTIONENGINE_MQH
