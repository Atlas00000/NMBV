//+------------------------------------------------------------------+
//| Logger.mqh                                                       |
//+------------------------------------------------------------------+
#ifndef NMBV_UTILS_LOGGER_MQH
#define NMBV_UTILS_LOGGER_MQH

#include "../Config/Enums.mqh"

class CNmbvLogger
  {
public:
   void Init(const ENUM_NMBV_LOG_LEVEL level) { m_level = level; }

   void SetLevel(const ENUM_NMBV_LOG_LEVEL level) { m_level = level; }

   void Log(const ENUM_NMBV_LOG_LEVEL lvl, const string msg) const
     {
      if(lvl > m_level)
         return;
      const string pfx = (lvl == NMBV_LOG_ERROR ? "[ERR] " :
                          lvl == NMBV_LOG_WARNING ? "[WRN] " :
                          lvl == NMBV_LOG_INFO ? "[INF] " : "[DBG] ");
      Print(pfx, msg);
     }

private:
   ENUM_NMBV_LOG_LEVEL m_level;
  };

#endif // NMBV_UTILS_LOGGER_MQH
