We are building an MT5 Expert Advisor (EA) centred around the following trading concept and system architecture:
[Momentum + Breakout + Volatility Expansion
(Highest Potential for Modern CFD/Forex Scalping)
Core Behavioral Edge
volatility compression,
followed by directional expansion,
sustained by momentum continuation.
This is one of the strongest modern intraday edges.

Best Indicator Blend
Structure Layer
Range High/Low
Session High/Low
Consolidation zones
Trend Layer
EMA 20 / EMA 50
Optional HTF EMA 200 bias
Momentum Layer
RSI > 50 / < 50
MACD histogram expansion
Volatility Layer
Bollinger Band squeeze
Keltner Channel squeeze
ATR expansion
Confirmation Layer
Volume spike
Candle displacement
Break-and-retest

Core Identity
This system hunts:
energy release after compression.

Best Conditions
London open
NY open
pre-news compression
post-consolidation markets

Weakness
fake breakouts,
low liquidity,
news spikes without continuation.

]
Current Development Scope (Phase 1):
The focus right now is strictly on building the automated execution engine based on the selected indicators and signal logic. We are intentionally keeping the system lightweight and modular at this stage.
Important:
Do NOT introduce advanced filtering, AI layers, session filters, portfolio management, adaptive optimisation, or overengineered logic yet.
Do NOT add unnecessary complexity outside the core execution workflow.
The goal is simply to automate trade execution reliably using the selected indicators and trading conditions.
Core Objective:
Build a configurable execution engine capable of:
Reading indicator values and market conditions in real time
Evaluating entry conditions
Executing buy/sell trades automatically
Managing basic trade risk
Providing clean parameter configuration for optimization and future scaling
Execution Engine Requirements:
Configurable indicator inputs
Configurable entry conditions
Buy/sell execution logic
Support for market orders initially
Clean order validation before execution
Low-latency and lightweight processing
Modular architecture for future expansion
Basic Risk Management & Position Sizing:
Include foundational risk and trade management features only, such as the following:
Fixed lot size input
Optional risk-based position sizing (% (risk per trade)
Stop Loss (fixed points/pips or ATR-based if applicable)
Take Profit configuration
Risk-to-reward ratio support
Maximum spread filter
Slippage control
Maximum simultaneous open trades
Basic cooldown between trades
Magic number management
Equity/balance safety checks
Configurable trading permissions (buy only / sell only / both)
One Symbol vs Multi-Symbol
Use:
Single symbol
Single timeframe
Based strictly on the current chart
This is the correct decision for Phase 1.
Benefits:
Simpler execution flow
Easier debugging
Lower CPU usage
Cleaner state management
More reliable order tracking
Avoids synchronization complexity
Architecture assumption:
One EA instance per chart
One symbol context
One timeframe context
Avoid for now:
multi-symbol scanning
centralized portfolio engine
cross-chart communication
symbol routing
correlation logic
Future extensibility:
Your modular structure should still isolate the following:
signal engine
execution engine
risk engine
This makes future multi-symbol expansion possible without rewriting the core.
The EA should:
Be modular and extensible
Use clean separation of concerns
Support future integration of:
filters
session logic
AI optimization
volatility layers
portfolio controls
advanced trade management
multi-strategy routing
Architecture Goals:
Clean and maintainable codebase
Production-style folder structure
Clear module responsibilities
Configurable engine design
Scalable architecture without premature complexity
High execution reliability
Easy debugging and testing
Suggested Focus Areas:
Signal evaluation pipeline
Indicator management system
Trade execution module
Risk management module
Position sizing engine
Configuration/input management
Logging and debugging utilities
State and trade tracking
What I need from you:
Design the execution engine architecture
Define module responsibilities and execution workflow
Recommend an MT5 production-grade folder structure
Suggest industry best practices for EA development
Keep implementation practical, scalable, and efficient
Avoid unnecessary abstraction or feature creep
Prioritize configurability, maintainability, and execution reliability
The current objective is NOT strategy perfection or advanced intelligence.
The objective is building a strong, configurable execution foundation first.


Gap answered 
Minimal Signal Set for Phase 1
Keep v1 intentionally small and deterministic.
Recommended Phase 1 stack:
EMA 20 / EMA 50 trend alignment
Bollinger Band squeeze detection
ATR expansion confirmation
RSI directional confirmation
Simple breakout structure (range high/low breakout)
Optional but still acceptable in v1:
Candle displacement threshold
Defer to Phase 2+:
MACD histogram expansion
Keltner squeeze confirmation
Volume spike logic
Break-and-retest entries
HTF EMA bias
Session intelligence
News awareness
Multi-confirmation scoring
Reason:
You want execution reliability first.
Too many conditions early will:
reduce sample size,
complicate debugging,
obscure edge diagnostics.
Recommended Phase 1 Core Entry Logic
Buy conditions:
EMA20 > EMA50
Bollinger squeeze recently active
Current candle closes above consolidation high
RSI > 50
ATR(current) > ATR moving average baseline
Sell:
opposite conditions
Optional displacement rule:
breakout candle body >= X% of ATR
Exact Entry / Exit Semantics
Signal evaluation:
Closed candle only
Never intrabar/tick-confirm breakout in v1
Processing timing:
Evaluate once on new bar
Execute at first tick of next candle
Reason:
prevents repaint-like behavior,
stabilizes backtests,
simplifies optimization consistency.
Entry type:
Market orders only in v1
Exit methods:
SL
TP
No signal-based exits yet
Defer:
trailing stop
breakeven
scale-outs
reverse-on-signal
Indicator Handles & Timeframe Design
Use:
current chart symbol
current chart timeframe only
Indicator handles created once in OnInit()
Example handles:
iMA
iBands
iATR
iRSI
Refresh:
CopyBuffer only on new candle
No indicator recreation during runtime unless:
timeframe changes,
parameter changes,
reinitialization occurs.
Future-ready design:
indicator manager should already isolate:
symbol,
timeframe,
buffer access.
HTF support deferred.
ATR-Based Stop Loss
Recommended formula:
Buy:
SL = Ask - (ATR * Multiplier)
Sell:
SL = Bid + (ATR * Multiplier)
ATR settings:
ATR(14)
multiplier configurable
recommended default:
1.2–1.8
Broker stop-level handling:
validate against:
SYMBOL_TRADE_STOPS_LEVEL
if SL too close:
auto-expand to minimum allowed distance.
Normalize:
digits,
point size,
tick size.
R:R Implementation
TP derived strictly from SL distance.
Formula:
TP Distance = SL Distance × RR
Example:
20 pip SL
RR = 1.5
TP = 30 pips
No partial closes in Phase 1.
No dynamic TP logic.
No trailing logic.
Keep trade lifecycle deterministic.
Risk % Position Sizing
Inputs:
fixed lot OR
risk %
Risk sizing uses:
account balance/equity
stop distance
tick value
contract size
symbol volume step
Core formula:
Risk Amount = Account × Risk %
Lots = Risk Amount / SL monetary value
Required handling:
volume min/max
volume step normalization
invalid tick values
exotic CFD contract differences
If exact risk impossible:
round DOWN to nearest valid lot step.
Never round upward.
Cooldown Definition
Recommended:
per symbol + per magic number
Cooldown timer starts:
from last OPEN trade time
Applies regardless of win/loss.
Interaction with max trades:
both conditions must pass.
Example:
max trades = 1
cooldown = 10 mins
after close:
still waits until cooldown expires.
Equity / Balance Safety
Keep minimal but practical.
Recommended protections:
max spread
max floating DD %
min free margin %
Drawdown source:
peak equity-based
not session-based yet
Recommended action:
block new trades only
Avoid in v1:
forced close-all
dynamic size reduction
emergency liquidation logic
Simpler = safer initially.
State & Persistence
Positions naturally survive restart.
Internal state should rebuild from:
open positions
order history
Persist only:
cooldown timestamps
last processed bar
runtime protection states
Use:
GlobalVariableSet()
or lightweight file persistence if necessary.
Avoid heavy persistence frameworks.
Logging Specification
Logging levels:
INFO
WARNING
ERROR
DEBUG
Log targets:
Experts log
optional CSV export
Log:
signal pass/fail reasons
spread rejection
lot calculation
SL/TP values
broker retcodes
order fills
execution latency
cooldown blocks
Optimization mode:
reduced logging
Live/debug:
verbose logging enabled.
Recommended Production Folder Structure
Main:
MomentumBreakoutEA.mq5
Folders:
/Core
Engine orchestration
/Signals
Signal evaluation
/Indicators
Indicator wrappers
/Execution
Order placement
/Risk
Position sizing
SL/TP logic
/State
Trade tracking
cooldowns
/Utils
Logging
validation
helpers
/Config
enums
constants
inputs
Suggested include flow:
Main EA
CoreEngine
SignalEngine
RiskEngine
ExecutionEngine
StateManager
Logger
Avoid:
circular includes
giant monolithic files.
Execution Workflow
OnInit()
create indicator handles
validate broker environment
initialize modules
OnTick()
detect new candle
skip if same candle
validate protections
evaluate signal
compute risk
validate execution
send order
update state
OnDeinit()
release handles
persist lightweight state.
Weakness Handling (Minimal Phase 1 Version)
Spread spike handling:
INCLUDED
hard spread cap filter
News handling:
OUT OF SCOPE
Liquidity awareness:
OUT OF SCOPE
Fake breakout handling:
only minimal displacement filter allowed
No:
economic calendar integration
volatility regime classification
orderflow logic
market profile logic
liquidity maps.
Best-Practice Development Decisions
Closed-bar logic only
One signal evaluation per candle
No asynchronous complexity
No multi-symbol loops
Deterministic backtests
Strict separation:
signal generation,
execution,
risk,
state
Inputs grouped cleanly:
signals
risk
execution
safety
debugging
Every trade decision should be explainable via logs.
Recommended Philosophy for Phase 1
Your goal right now is NOT:
maximizing profitability,
AI intelligence,
adaptive filtering.
Your goal IS:
execution correctness,
stable architecture,
reliable order handling,
deterministic behavior,
optimization-ready infrastructure.
If Phase 1 becomes:
stable,
testable,
modular,
reproducible,
then future alpha layers become dramatically easier to build.