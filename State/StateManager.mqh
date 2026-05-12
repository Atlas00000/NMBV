//+------------------------------------------------------------------+
//| StateManager.mqh — positions, cooldown, peak equity (GV)        |
//+------------------------------------------------------------------+
#ifndef NMBV_STATE_STATEMANAGER_MQH
#define NMBV_STATE_STATEMANAGER_MQH

class CNmbvStateManager
  {
public:
   CNmbvStateManager(): m_key_peak(""), m_key_last("") {}

   void Init(const ulong magic)
     {
      m_key_peak = "NMBV_PeakEq_" + IntegerToString((long)magic);
      m_key_last = "NMBV_LastOpen_" + IntegerToString((long)magic);
     }

   void UpdatePeakEquity()
     {
      const double eq = AccountInfoDouble(ACCOUNT_EQUITY);
      double peak = eq;
      if(GlobalVariableCheck(m_key_peak))
         peak = MathMax(GlobalVariableGet(m_key_peak), eq);
      else
         peak = eq;
      peak = MathMax(peak, eq);
      GlobalVariableSet(m_key_peak, peak);
     }

   bool FloatingDdBlocked(const double maxDdPct) const
     {
      if(maxDdPct <= 0.0)
         return false;
      if(!GlobalVariableCheck(m_key_peak))
         return false;
      const double peak = GlobalVariableGet(m_key_peak);
      const double eq = AccountInfoDouble(ACCOUNT_EQUITY);
      if(peak <= 0.0)
         return false;
      const double dd = 100.0 * (peak - eq) / peak;
      return dd > maxDdPct;
     }

   bool CooldownActive(const int seconds) const
     {
      if(seconds <= 0)
         return false;
      if(!GlobalVariableCheck(m_key_last))
         return false;
      const datetime last = (datetime)GlobalVariableGet(m_key_last);
      return (TimeCurrent() - last) < seconds;
     }

   void TouchLastOpen()
     {
      GlobalVariableSet(m_key_last, (double)TimeCurrent());
     }

   int CountEaPositions(const string sym, const ulong magic) const
     {
      int cnt = 0;
      const int total = PositionsTotal();
      for(int i = total - 1; i >= 0; i--)
        {
         const ulong ticket = PositionGetTicket(i);
         if(ticket == 0)
            continue;
         if(!PositionSelectByTicket(ticket))
            continue;
         if(PositionGetString(POSITION_SYMBOL) != sym)
            continue;
         if((ulong)PositionGetInteger(POSITION_MAGIC) != magic)
            continue;
         cnt++;
        }
      return cnt;
     }

private:
   string m_key_peak;
   string m_key_last;
  };

#endif // NMBV_STATE_STATEMANAGER_MQH
