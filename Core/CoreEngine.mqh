//+------------------------------------------------------------------+
//| CoreEngine.mqh — OnInit / OnTick orchestration                   |
//+------------------------------------------------------------------+
#ifndef NMBV_CORE_COREENGINE_MQH
#define NMBV_CORE_COREENGINE_MQH

#include "../Config/Inputs.mqh"
#include "../Utils/Logger.mqh"
#include "../Utils/TradeValidation.mqh"
#include "../Indicators/IndicatorManager.mqh"
#include "../Signals/SignalEngine.mqh"
#include "../Risk/RiskEngine.mqh"
#include "../Execution/ExecutionEngine.mqh"
#include "../State/StateManager.mqh"

class CCoreEngine
  {
public:
   CCoreEngine(): m_sym(""), m_tf(PERIOD_CURRENT), m_lastBarOpen(0), m_ind_ready(false) {}

   int OnInit()
     {
      m_sym = _Symbol;
      m_tf  = (ENUM_TIMEFRAMES)_Period;
      m_lastBarOpen = 0;
      m_ind_ready = false;

      m_log.Init(InpLogLevel);

      string rs;
      if(!m_valid.EnvironmentOk(m_sym, rs))
        {
         m_log.Log(NMBV_LOG_ERROR, "init failed: " + rs);
         return INIT_FAILED;
        }

      if(!m_ind.Init(m_sym, m_tf))
        {
         m_log.Log(NMBV_LOG_ERROR, "indicator init failed");
         return INIT_FAILED;
        }
      m_ind_ready = true;

      m_state.Init(InpMagic);
      m_state.UpdatePeakEquity();

      m_log.Log(NMBV_LOG_INFO, "NMBV init ok " + m_sym);
      if(MQLInfoInteger(MQL_TESTER) != 0)
         m_log.Log(NMBV_LOG_INFO, StringFormat("Strategy Tester: InpAllowOrders=%s (must be true to open positions)",
                  InpAllowOrders ? "true" : "false"));
      return INIT_SUCCEEDED;
     }

   void OnDeinit(const int reason)
     {
      if(m_ind_ready)
         m_ind.Deinit();
      m_ind_ready = false;
      m_log.Log(NMBV_LOG_INFO, StringFormat("NMBV deinit reason=%d", reason));
     }

   void OnTick()
     {
      m_state.UpdatePeakEquity();

      const datetime curBar = iTime(m_sym, m_tf, 0);
      if(curBar == 0)
         return;
      if(curBar == m_lastBarOpen)
         return;
      m_lastBarOpen = curBar;

      string r;
      if(!m_valid.SpreadOk(m_sym, InpMaxSpreadPoints, r))
        {
         m_log.Log(NMBV_LOG_DEBUG, "skip " + r);
         return;
        }
      if(!m_valid.BalanceOk(m_sym, InpMinBalanceMoney, r))
        {
         m_log.Log(NMBV_LOG_DEBUG, "skip " + r);
         return;
        }
      if(!m_valid.FreeMarginOk(m_sym, InpMinFreeMarginPct, r))
        {
         m_log.Log(NMBV_LOG_DEBUG, "skip " + r);
         return;
        }

      if(InpMaxFloatingDDPct > 0.0 && m_state.FloatingDdBlocked(InpMaxFloatingDDPct))
        {
         m_log.Log(NMBV_LOG_DEBUG, "skip floating drawdown vs peak equity");
         return;
        }

      SNmbvIndicatorSnapshot snap;
      if(!m_ind.BuildSnapshot(snap))
        {
         m_log.Log(NMBV_LOG_DEBUG, "snapshot not ready");
         return;
        }

      string sreason;
      const ENUM_NMBV_SIGNAL sig = m_sig.Evaluate(snap, sreason);
      if(sig == NMBV_SIGNAL_NONE)
        {
         m_log.Log(NMBV_LOG_DEBUG, sreason);
         return;
        }

      if(sig == NMBV_SIGNAL_BUY && InpTradePermission == NMBV_PERM_SELL_ONLY)
        {
         m_log.Log(NMBV_LOG_DEBUG, "skip buy (sell-only mode)");
         return;
        }
      if(sig == NMBV_SIGNAL_SELL && InpTradePermission == NMBV_PERM_BUY_ONLY)
        {
         m_log.Log(NMBV_LOG_DEBUG, "skip sell (buy-only mode)");
         return;
        }

      if(m_state.CountEaPositions(m_sym, InpMagic) >= InpMaxOpenTrades)
        {
         m_log.Log(NMBV_LOG_DEBUG, "max open trades");
         return;
        }

      if(m_state.CooldownActive(InpCooldownSeconds))
        {
         m_log.Log(NMBV_LOG_DEBUG, "cooldown");
         return;
        }

      if(!InpAllowOrders)
        {
         m_log.Log(NMBV_LOG_INFO, StringFormat("signal=%d suppressed (orders disabled): %s", (int)sig, sreason));
         return;
        }

      SNmbvOrderPlan plan;
      if(!m_risk.BuildPlan(m_sym, sig, snap.atr_1, plan) || !plan.valid)
        {
         m_log.Log(NMBV_LOG_WARNING, "risk: " + plan.reason);
         return;
        }

      m_log.Log(NMBV_LOG_INFO, StringFormat("send %s vol=%.4f sl=%.5f tp=%.5f | %s",
               (sig == NMBV_SIGNAL_BUY ? "BUY" : "SELL"),
               plan.volume, plan.sl, plan.tp, sreason));

      if(!m_exec.OpenMarket(m_sym, plan.type, plan.volume, plan.sl, plan.tp,
                            InpMagic, InpDeviationPoints, InpOrderComment))
        {
         m_log.Log(NMBV_LOG_ERROR, StringFormat("OrderSend failed ret=%u %s",
                  m_exec.LastRetcode(), m_exec.LastRetcodeDesc()));
         return;
        }

      m_state.TouchLastOpen();
      m_log.Log(NMBV_LOG_INFO, "order accepted");
     }

private:
   CNmbvLogger            m_log;
   CNmbvTradeValidation   m_valid;
   CNmbvIndicatorManager  m_ind;
   CNmbvSignalEngine      m_sig;
   CNmbvRiskEngine        m_risk;
   CNmbvExecutionEngine  m_exec;
   CNmbvStateManager      m_state;
   string                 m_sym;
   ENUM_TIMEFRAMES        m_tf;
   datetime               m_lastBarOpen;
   bool                   m_ind_ready;
  };

#endif // NMBV_CORE_COREENGINE_MQH
