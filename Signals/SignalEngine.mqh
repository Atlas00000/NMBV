//+------------------------------------------------------------------+
//| SignalEngine.mqh — Phase 1 closed-bar rules                      |
//+------------------------------------------------------------------+
#ifndef NMBV_SIGNALS_SIGNALENGINE_MQH
#define NMBV_SIGNALS_SIGNALENGINE_MQH

#include "../Config/Inputs.mqh"
#include "../Indicators/IndicatorManager.mqh"

class CNmbvSignalEngine
  {
public:
   ENUM_NMBV_SIGNAL Evaluate(const SNmbvIndicatorSnapshot &s, string &note) const
     {
      note = "";
      if(!s.valid)
        {
         note = "snapshot invalid";
         return NMBV_SIGNAL_NONE;
        }

      const bool buyTrend  = (s.ema_fast_1 > s.ema_slow_1);
      const bool sellTrend = (s.ema_fast_1 < s.ema_slow_1);

      const double pt = SymbolInfoDouble(_Symbol, SYMBOL_POINT);
      const double slack = (double)MathMax(0, InpBreakoutSlackPoints) * pt;
      const bool buyBreak  = (s.close1 > s.consolidation_high - slack);
      const bool sellBreak = (s.close1 < s.consolidation_low + slack);

      const bool buyMom    = (s.rsi_1 > InpRSIBuyAbove);
      const bool sellMom   = (s.rsi_1 < InpRSISellBelow);

      const double atrMult = MathMax(0.1, InpATRMinRatioToMA);
      const bool atrOk     = (s.atr_1 >= s.atr_ma_1 * atrMult);

      bool buyDisp = true;
      bool sellDisp = true;
      if(InpDisplacementAtrMult > 0.0 && s.atr_1 > 0.0)
        {
         const double body = MathAbs(s.close1 - s.open1);
         const double need = InpDisplacementAtrMult * s.atr_1;
         buyDisp  = (s.close1 >= s.open1) && (body >= need);
         sellDisp = (s.close1 <= s.open1) && (body >= need);
        }

      const bool buyOk = buyTrend && s.squeeze_recent && buyBreak && buyMom && atrOk && buyDisp;
      const bool sellOk = sellTrend && s.squeeze_recent && sellBreak && sellMom && atrOk && sellDisp;

      if(buyOk && sellOk)
        {
         note = "ambiguous buy+sell";
         return NMBV_SIGNAL_NONE;
        }
      if(buyOk)
        {
         note = "buy: ema+squeeze+break+rsi+atr";
         return NMBV_SIGNAL_BUY;
        }
      if(sellOk)
        {
         note = "sell: ema+squeeze+break+rsi+atr";
         return NMBV_SIGNAL_SELL;
        }

      note = StringFormat("no signal trend=%s sq=%s br=%s mom=%s atr=%s",
                          (buyTrend || sellTrend) ? "ok" : "no",
                          s.squeeze_recent ? "y" : "n",
                          (buyBreak || sellBreak) ? "y" : "n",
                          (buyMom || sellMom) ? "y" : "n",
                          atrOk ? "y" : "n");
      return NMBV_SIGNAL_NONE;
     }
  };

#endif // NMBV_SIGNALS_SIGNALENGINE_MQH
