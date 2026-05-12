//+------------------------------------------------------------------+
//| RiskEngine.mqh — lots, SL/TP, broker stops                       |
//+------------------------------------------------------------------+
#ifndef NMBV_RISK_RISKENGINE_MQH
#define NMBV_RISK_RISKENGINE_MQH

#include "../Config/Enums.mqh"
#include "../Config/Inputs.mqh"

struct SNmbvOrderPlan
  {
   bool              valid;
   ENUM_ORDER_TYPE   type;
   double            volume;
   double            sl;
   double            tp;
   string            reason;
  };

class CNmbvRiskEngine
  {
public:
   bool BuildPlan(const string sym, const ENUM_NMBV_SIGNAL sig, const double atr_closed,
                  SNmbvOrderPlan &plan) const
     {
      ZeroMemory(plan);
      plan.valid = false;
      plan.reason = "";

      if(sig != NMBV_SIGNAL_BUY && sig != NMBV_SIGNAL_SELL)
        {
         plan.reason = "no signal";
         return false;
        }

      plan.type = (sig == NMBV_SIGNAL_BUY) ? ORDER_TYPE_BUY : ORDER_TYPE_SELL;

      MqlTick tk;
      if(!SymbolInfoTick(sym, tk))
        {
         plan.reason = "no tick";
         return false;
        }

      const double point = SymbolInfoDouble(sym, SYMBOL_POINT);
      if(point <= 0.0)
        {
         plan.reason = "bad point";
         return false;
        }

      const double ask = tk.ask;
      const double bid = tk.bid;
      const double entry = (plan.type == ORDER_TYPE_BUY) ? ask : bid;

      const double atrv = atr_closed;
      if(atrv <= 0.0)
        {
         plan.reason = "bad atr";
         return false;
        }

      const double rawSlDist = atrv * InpSL_ATR_Mult;
      if(rawSlDist < point)
        {
         plan.reason = "sl dist too small";
         return false;
        }

      double slprice = entry;
      if(plan.type == ORDER_TYPE_BUY)
         slprice = entry - rawSlDist;
      else
         slprice = entry + rawSlDist;

      slprice = NormalizeStops(sym, plan.type, slprice);

      const double slDist = MathAbs(entry - slprice);
      if(slDist < point)
        {
         plan.reason = "sl dist after normalize";
         return false;
        }

      double tpprice = entry;
      if(InpTPFixedPoints > 0)
        {
         const double off = InpTPFixedPoints * point;
         if(plan.type == ORDER_TYPE_BUY)
            tpprice = entry + off;
         else
            tpprice = entry - off;
        }
      else
        {
         const double tpoff = slDist * InpTP_RiskReward;
         if(plan.type == ORDER_TYPE_BUY)
            tpprice = entry + tpoff;
         else
            tpprice = entry - tpoff;
        }

      tpprice = NormalizeStopsTp(sym, plan.type, entry, tpprice);

      double vol = InpFixedLots;
      if(InpUseRiskPercent)
        {
         const double riskMoney = AccountInfoDouble(ACCOUNT_BALANCE) * (InpRiskPercent / 100.0);
         double plPerLot = 0.0;
         if(!OrderCalcProfit(plan.type, sym, 1.0, entry, slprice, plPerLot))
           {
            plan.reason = "OrderCalcProfit failed";
            return false;
           }
         const double lossAbs = MathAbs(plPerLot);
         if(lossAbs < 1e-8)
           {
            plan.reason = "zero loss per lot";
            return false;
           }
         vol = riskMoney / lossAbs;
        }

      vol = NormalizeVolume(sym, vol);
      if(vol <= 0.0)
        {
         plan.reason = "volume normalized to zero";
         return false;
        }

      plan.volume = vol;
      plan.sl = slprice;
      plan.tp = tpprice;
      plan.valid = true;
      plan.reason = "ok";
      return true;
     }

private:
   double NormalizeVolume(const string sym, const double lots) const
     {
      const double step = SymbolInfoDouble(sym, SYMBOL_VOLUME_STEP);
      const double vmin = SymbolInfoDouble(sym, SYMBOL_VOLUME_MIN);
      const double vmax = SymbolInfoDouble(sym, SYMBOL_VOLUME_MAX);
      if(step <= 0.0)
         return 0.0;
      double v = MathFloor((lots + 1e-12) / step) * step;
      if(v + 1e-12 < vmin)
         return 0.0;
      if(v > vmax)
         v = vmax;
      return v;
     }

   double NormalizeStops(const string sym, const ENUM_ORDER_TYPE type, const double slIn) const
     {
      const double point = SymbolInfoDouble(sym, SYMBOL_POINT);
      const int digits = (int)SymbolInfoInteger(sym, SYMBOL_DIGITS);
      const long stops = SymbolInfoInteger(sym, SYMBOL_TRADE_STOPS_LEVEL);
      const double minPts = (double)stops * point;
      double sl = NormalizeDouble(slIn, digits);

      if(type == ORDER_TYPE_BUY)
        {
         const double bid = SymbolInfoDouble(sym, SYMBOL_BID);
         if(bid - sl < minPts)
            sl = NormalizeDouble(bid - minPts - point, digits);
        }
      else
        {
         const double ask = SymbolInfoDouble(sym, SYMBOL_ASK);
         if(sl - ask < minPts)
            sl = NormalizeDouble(ask + minPts + point, digits);
        }
      return sl;
     }

   double NormalizeStopsTp(const string sym, const ENUM_ORDER_TYPE type,
                            const double entry, const double tpIn) const
     {
      const double point = SymbolInfoDouble(sym, SYMBOL_POINT);
      const int digits = (int)SymbolInfoInteger(sym, SYMBOL_DIGITS);
      const long stops = SymbolInfoInteger(sym, SYMBOL_TRADE_STOPS_LEVEL);
      const double minPts = (double)stops * point;
      double tp = NormalizeDouble(tpIn, digits);

      if(type == ORDER_TYPE_BUY)
        {
         if(tp - entry < minPts)
            tp = NormalizeDouble(entry + minPts + point, digits);
        }
      else
        {
         if(entry - tp < minPts)
            tp = NormalizeDouble(entry - minPts - point, digits);
        }
      return tp;
     }
  };

#endif // NMBV_RISK_RISKENGINE_MQH
