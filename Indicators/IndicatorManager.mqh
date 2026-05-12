//+------------------------------------------------------------------+
//| IndicatorManager.mqh                                             |
//+------------------------------------------------------------------+
#ifndef NMBV_INDICATORS_INDICATORMANAGER_MQH
#define NMBV_INDICATORS_INDICATORMANAGER_MQH

#include "../Config/Inputs.mqh"

struct SNmbvIndicatorSnapshot
  {
   bool              valid;
   double            close1;
   double            open1;
   double            high1;
   double            low1;
   double            ema_fast_1;
   double            ema_slow_1;
   double            rsi_1;
   double            atr_1;
   double            atr_ma_1;
   double            bb_upper_1;
   double            bb_lower_1;
   double            bb_mid_1;
   double            consolidation_high;
   double            consolidation_low;
   bool              squeeze_recent;
  };

class CNmbvIndicatorManager
  {
public:
   CNmbvIndicatorManager(): m_sym(""), m_tf(PERIOD_CURRENT),
      m_hEmaFast(INVALID_HANDLE), m_hEmaSlow(INVALID_HANDLE),
      m_hBands(INVALID_HANDLE), m_hAtr(INVALID_HANDLE), m_hRsi(INVALID_HANDLE) {}

   bool Init(const string sym, const ENUM_TIMEFRAMES tf)
     {
      m_sym = sym;
      m_tf  = tf;
      m_hEmaFast = iMA(sym, tf, InpEMAFastPeriod, 0, MODE_EMA, PRICE_CLOSE);
      m_hEmaSlow = iMA(sym, tf, InpEMASlowPeriod, 0, MODE_EMA, PRICE_CLOSE);
      m_hBands   = iBands(sym, tf, InpBandsPeriod, 0, InpBandsDeviation, PRICE_CLOSE);
      m_hAtr     = iATR(sym, tf, InpATRPeriod);
      m_hRsi     = iRSI(sym, tf, InpRSIPeriod, PRICE_CLOSE);
      if(m_hEmaFast == INVALID_HANDLE || m_hEmaSlow == INVALID_HANDLE ||
         m_hBands == INVALID_HANDLE || m_hAtr == INVALID_HANDLE || m_hRsi == INVALID_HANDLE)
         return false;
      return true;
     }

   void Deinit()
     {
      if(m_hEmaFast != INVALID_HANDLE) { IndicatorRelease(m_hEmaFast); m_hEmaFast = INVALID_HANDLE; }
      if(m_hEmaSlow != INVALID_HANDLE) { IndicatorRelease(m_hEmaSlow); m_hEmaSlow = INVALID_HANDLE; }
      if(m_hBands != INVALID_HANDLE) { IndicatorRelease(m_hBands); m_hBands = INVALID_HANDLE; }
      if(m_hAtr != INVALID_HANDLE) { IndicatorRelease(m_hAtr); m_hAtr = INVALID_HANDLE; }
      if(m_hRsi != INVALID_HANDLE) { IndicatorRelease(m_hRsi); m_hRsi = INVALID_HANDLE; }
     }

   bool BuildSnapshot(SNmbvIndicatorSnapshot &snap) const
     {
      ZeroMemory(snap);
      snap.valid = false;

      const int need = 3 + MathMax(InpConsolidationBars, InpSqueezeLookbackBars) + InpATRMABars + 5;
      if(Bars(m_sym, m_tf) < need)
         return false;

      snap.close1 = iClose(m_sym, m_tf, 1);
      snap.open1  = iOpen(m_sym, m_tf, 1);
      snap.high1  = iHigh(m_sym, m_tf, 1);
      snap.low1   = iLow(m_sym, m_tf, 1);

      snap.consolidation_high = -DBL_MAX;
      snap.consolidation_low  = DBL_MAX;
      const int cr = MathMax(1, InpConsolidationBars);
      for(int k = 2; k <= 1 + cr; k++)
        {
         snap.consolidation_high = MathMax(snap.consolidation_high, iHigh(m_sym, m_tf, k));
         snap.consolidation_low  = MathMin(snap.consolidation_low, iLow(m_sym, m_tf, k));
        }

      double ef[], es[], ru[], rl[], rm[], ar[], rs[];
      ArraySetAsSeries(ef, true);
      ArraySetAsSeries(es, true);
      ArraySetAsSeries(ru, true);
      ArraySetAsSeries(rl, true);
      ArraySetAsSeries(rm, true);
      ArraySetAsSeries(ar, true);
      ArraySetAsSeries(rs, true);

      if(CopyBuffer(m_hEmaFast, 0, 1, 2, ef) < 1) return false;
      if(CopyBuffer(m_hEmaSlow, 0, 1, 2, es) < 1) return false;
      if(CopyBuffer(m_hBands, 1, 1, 2, ru) < 1) return false;
      if(CopyBuffer(m_hBands, 2, 1, 2, rl) < 1) return false;
      if(CopyBuffer(m_hBands, 0, 1, 2, rm) < 1) return false;
      if(CopyBuffer(m_hAtr, 0, 1, InpATRMABars + 1, ar) < InpATRMABars) return false;
      if(CopyBuffer(m_hRsi, 0, 1, 1, rs) < 1) return false;

      snap.ema_fast_1 = ef[0];
      snap.ema_slow_1 = es[0];
      snap.bb_upper_1 = ru[0];
      snap.bb_lower_1 = rl[0];
      snap.bb_mid_1   = rm[0];
      snap.rsi_1      = rs[0];
      snap.atr_1      = ar[0];

      double asum = 0.0;
      const int ac = MathMax(1, InpATRMABars);
      for(int i = 0; i < ac; i++)
         asum += ar[i];
      snap.atr_ma_1 = asum / (double)ac;

      snap.squeeze_recent = false;
      const int slb = MathMax(1, InpSqueezeLookbackBars);
      double ubuf[], lbuf[], mbuf[];
      ArraySetAsSeries(ubuf, true);
      ArraySetAsSeries(lbuf, true);
      ArraySetAsSeries(mbuf, true);
      const int bc = slb + 3;
      if(CopyBuffer(m_hBands, 1, 2, bc, ubuf) >= 1 &&
         CopyBuffer(m_hBands, 2, 2, bc, lbuf) >= 1 &&
         CopyBuffer(m_hBands, 0, 2, bc, mbuf) >= 1)
        {
         const int n = MathMin(slb, ArraySize(ubuf));
         for(int j = 0; j < n; j++)
           {
            const double mid = mbuf[j];
            if(mid == 0.0)
               continue;
            const double ratio = (ubuf[j] - lbuf[j]) / mid;
            if(ratio < InpSqueezeBandMaxRatio)
              {
               snap.squeeze_recent = true;
               break;
              }
           }
        }

      snap.valid = true;
      return true;
     }

private:
   string            m_sym;
   ENUM_TIMEFRAMES   m_tf;
   int               m_hEmaFast;
   int               m_hEmaSlow;
   int               m_hBands;
   int               m_hAtr;
   int               m_hRsi;
  };

#endif // NMBV_INDICATORS_INDICATORMANAGER_MQH
