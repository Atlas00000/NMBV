//+------------------------------------------------------------------+
//| Inputs.mqh — all EA inputs (included once from NMBV.mq5)        |
//+------------------------------------------------------------------+
#ifndef NMBV_CONFIG_INPUTS_MQH
#define NMBV_CONFIG_INPUTS_MQH

#include "Enums.mqh"

input group "Signals"
// Defaults tuned for M1/M5: shorter periods + looser squeeze/RSI/ATR vs prior bar for more samples.
input int               InpEMAFastPeriod       = 12;
input int               InpEMASlowPeriod       = 34;
input int               InpRSIPeriod           = 10;
input double            InpRSIBuyAbove         = 46.0;
input double            InpRSISellBelow        = 54.0;
input int               InpATRPeriod           = 10;
input int               InpATRMABars           = 24;
input double            InpATRMinRatioToMA     = 0.92;
input int               InpBandsPeriod         = 14;
input double            InpBandsDeviation      = 1.9;
input int               InpConsolidationBars   = 8;
input int               InpSqueezeLookbackBars = 8;
input double            InpSqueezeBandMaxRatio = 0.055;
input int               InpBreakoutSlackPoints = 3;
input double            InpDisplacementAtrMult = 0.0;

input group "Risk"
input bool              InpUseRiskPercent      = false;
input double            InpRiskPercent         = 1.0;
input double            InpFixedLots           = 0.01;
input double            InpSL_ATR_Mult         = 1.5;
input double            InpTP_RiskReward       = 1.5;
input int               InpTPFixedPoints       = 0;

input group "Execution"
input ulong             InpMagic               = 20260501;
input int               InpDeviationPoints     = 20;
input bool              InpAllowOrders         = true;
input string            InpOrderComment        = "NMBV";

input group "Safety"
input int               InpMaxSpreadPoints     = 40;
input int               InpMaxOpenTrades       = 1;
input int               InpCooldownSeconds     = 180;
input ENUM_NMBV_TRADE_PERM InpTradePermission  = NMBV_PERM_BOTH;
input double            InpMinBalanceMoney     = 0.0;
input double            InpMaxFloatingDDPct  = 0.0;
input double            InpMinFreeMarginPct    = 0.0;

input group "Debug"
input ENUM_NMBV_LOG_LEVEL InpLogLevel          = NMBV_LOG_INFO;

#endif // NMBV_CONFIG_INPUTS_MQH
