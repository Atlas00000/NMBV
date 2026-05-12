//+------------------------------------------------------------------+
//| NMBV.mq5 — momentum / breakout / volatility expansion (Phase 1)|
//+------------------------------------------------------------------+
#property copyright "Copyright 2026, MetaQuotes Ltd."
#property link      "https://www.mql5.com"
#property version   "1.00"
#property description "NMBV execution engine — single symbol, closed-bar signals."
#property description "If backtest shows 0 trades: set InpAllowOrders=true and InpLogLevel=DEBUG to see signal blocks."

#include "Config/Inputs.mqh"
#include "Core/CoreEngine.mqh"

CCoreEngine ExtCoreEngine;

//+------------------------------------------------------------------+
int OnInit()
  {
   return ExtCoreEngine.OnInit();
  }

//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   ExtCoreEngine.OnDeinit(reason);
  }

//+------------------------------------------------------------------+
void OnTick()
  {
   ExtCoreEngine.OnTick();
  }

//+------------------------------------------------------------------+
