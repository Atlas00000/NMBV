//+------------------------------------------------------------------+
//| Enums.mqh                                                       |
//+------------------------------------------------------------------+
#ifndef NMBV_CONFIG_ENUMS_MQH
#define NMBV_CONFIG_ENUMS_MQH

enum ENUM_NMBV_SIGNAL
  {
   NMBV_SIGNAL_NONE = 0,
   NMBV_SIGNAL_BUY  = 1,
   NMBV_SIGNAL_SELL = -1
  };

enum ENUM_NMBV_TRADE_PERM
  {
   NMBV_PERM_BOTH      = 0,
   NMBV_PERM_BUY_ONLY  = 1,
   NMBV_PERM_SELL_ONLY = 2
  };

enum ENUM_NMBV_LOG_LEVEL
  {
   NMBV_LOG_ERROR   = 0,
   NMBV_LOG_WARNING = 1,
   NMBV_LOG_INFO    = 2,
   NMBV_LOG_DEBUG   = 3
  };

#endif // NMBV_CONFIG_ENUMS_MQH
