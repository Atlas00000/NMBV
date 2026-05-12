# Roadmap — Phase 1 automated execution engine (NMBV)

This roadmap builds **only** the configurable execution stack described in `concept.md`: indicators → signal evaluation → risk → market orders → basic state and safety. **Single symbol, single chart timeframe, closed-bar logic, one evaluation per new candle.**

Testing methodology, Strategy Tester presets, and symbol choice stay **out of this document** (you own that); validation uses **one symbol** per Phase 1 assumption.

---

## Principles (avoid overengineering and scope creep)

- **Ship vertical slices**: each week ends with the **same main EA file** (`NMBV.mq5` or the chosen compile root) building successfully and runnable in the terminal. No parallel “framework” that the EA does not call yet.
- **No speculative layers**: no plugin registries, no strategy factory, no JSON config loaders, no HTF, no sessions, no news, no portfolio, no AI, no multi-symbol loops, no scoring engines.
- **Three engines + glue**: Signal, Risk, Execution (+ thin State/Logger/Validation helpers). If a new file does not serve one of those on the tick path, defer it.
- **Stubs compile**: if a capability is not ready mid-week, keep a **minimal stub** (e.g. signal returns `NONE`, risk returns “no trade”) so the tree never breaks—then replace the stub in the same week before the weekly compile.
- **One compile before you test**: at the end of each week, integrate everything for that week, fix includes once, press **Compile once** (F7), then run your tests. Do not start a test pass on a half-merged branch with known compile errors.

---

## Out of scope for Phase 1 (do not implement)

| Area | Examples |
|------|----------|
| Alpha refinement | MACD, Keltner, volume spike, retest entries, HTF bias |
| Trade management | Trailing stop, breakeven, partials, signal-based exits |
| Scheduling | Session filters, London/NY windows, economic calendar |
| Scale | Multi-symbol, cross-EA communication, portfolio allocation |
| “Platform” features | Dynamic indicator loading, remote config, databases |

Revisit only after the execution path is **stable and explainable via logs**.

---

## Target architecture (minimal)

High-level call chain (matches `concept.md`):

`OnInit` → create handles, validate symbol/trade mode  
`OnTick` → if not new bar, return → protections (spread, equity, cooldown, max positions, direction permission) → signal → risk (size, SL/TP, stops level) → execution (market + `OrderCheck`) → state update  
`OnDeinit` → release handles, optional lightweight persistence if already specified

Folder layout: follow the **Gap answered** section in `concept.md` (`Core`, `Signals`, `Indicators`, `Execution`, `Risk`, `State`, `Utils`, `Config`). Keep **flat includes** from the EA root to avoid circular dependencies.

---

## Weekly implementation plan

Each week below is written so you can **merge to a single working tree, compile once, then test**. Use a master switch in inputs (e.g. `InpEnableLiveOrders` or `InpDryRun`) only when you need to validate logic without sending orders; default it safely for first tester runs.

### Week 1 — Scaffolding and compile contract

**Goal**: Repository layout + main EA compiles and loads on chart with no indicators and no trading.

- Create folder skeleton and empty or minimal `.mqh` modules: `Core`, `Config` (enums/constants), `Utils` (one `Log`/`Validate` placeholder).
- Wire `NMBV.mq5` → thin `Core` entry: `OnInit` / `OnTick` / `OnDeinit` delegate to one `CoreEngine` class or free functions (pick one style and keep it).
- Add **inputs group** shells only (signals / risk / execution / safety / debug)—no full logic yet.
- **Exit criterion**: One F7 compile; attach EA to chart; journal shows clean init/deinit.

### Week 2 — Indicators and “new bar only” data path

**Goal**: All Phase 1 handles live; data read only on new candle; still **no orders**.

- `Indicators` module: create handles in `OnInit` for chart symbol/TF: EMA20, EMA50, Bands, ATR, RSI (per `concept.md`).
- On new bar: `CopyBuffer` for required buffers; basic sanity checks (bars available, copy success).
- Optional: log last-bar snapshot keys (EMA, RSI, ATR) behind a debug flag.
- **Exit criterion**: One compile; visual mode or journal confirms buffers update once per bar without errors.

### Week 3 — Risk and validation (pre-trade only)

**Goal**: Compute lot size, SL/TP prices, spread filter, stops-level normalization—**without** sending orders.

- `Risk`: fixed lot and/or percent-risk path (document formula in code comments only as needed); SL from ATR × multiplier; TP from R:R or fixed points; enforce `SYMBOL_TRADE_STOPS_LEVEL` / freeze if applicable.
- `Utils`: symbol trade checks, max spread, equity/balance floor inputs (behavior: block new entries when breached).
- Wire `Core` so after signal placeholder (`NONE`) you could still call risk for a **hypothetical** trade in logs (optional); or skip risk call when no signal—either is fine if compile stays clean.
- **Exit criterion**: One compile; logs or tester show SL/TP distances are valid for the broker when you temporarily force a fake signal in code (remove before Week 4 end) *or* unit-style manual check in `OnTester`/commented block—**do not** leave forced signals enabled.

### Week 4 — Execution engine and order path

**Goal**: Real **market** `Buy`/`Sell` with validation, magic, slippage, deviation; respect buy/sell permissions and max open trades.

- `Execution`: wrap `CTrade` (or trade functions), `OrderCheck`, return codes, retries policy **simple** (e.g. single retry or none—avoid complex backoff).
- `State`: count positions with magic; enforce max simultaneous trades.
- Gate with input: **allow/disallow real sends** so you can compile once and first run stays safe.
- **Exit criterion**: One compile; with allow flag **off**, full tick path runs; with allow **on** (demo/small risk), a **deliberately simplified** signal (e.g. always `NONE` still, or one-shot test you revert) proves orders work—prefer proving with the smallest possible test harness then revert to `NONE` before Week 5.

### Week 5 — Signal engine (Phase 1 rules only)

**Goal**: Implement **only** the agreed v1 rules: EMA alignment, BB squeeze state, range breakout on **closed** bar, RSI bias, ATR expansion; optional displacement rule last.

- `Signals`: single function or small struct: output `NONE` / `BUY` / `SELL` + optional debug strings.
- Integrate with `Core`: evaluate **once per new bar**; execute at open of next bar per `concept.md` (first tick after bar close—match your spec exactly in one place).
- Remove any temporary “force trade” code from Week 4.
- **Exit criterion**: One compile; Strategy Tester or demo shows entries only when rule set is satisfied; logs explain the decision in one line per evaluation.

### Week 6 — Cooldown, logging polish, hardening

**Goal**: Production-style **minimum** hardening for Phase 1 completion.

- `State`: cooldown from last entry time (or last close—pick one, document in `concept.md` if not already).
- `Utils` / `Logger`: consistent message format; log blocks (spread, equity, cooldown, signal miss) at debug level to avoid spam.
- Re-read `concept.md` **Weakness Handling**: spread cap in; news/out-of-scope unchanged.
- **Exit criterion**: One compile; full pipeline on **one symbol**; no known crash paths on init/deinit; inputs grouped and ready for optimization passes **you** will design later.

---

## Definition of done (Phase 1 execution engine)

- [ ] Single EA, single symbol/TF, closed-bar evaluation, market entries, SL/TP exits only  
- [ ] Configurable inputs for indicators, risk, execution, safety, debug  
- [ ] Spread cap, slippage/deviation, magic, max trades, cooldown, direction filter, equity/balance guard  
- [ ] `OrderCheck` (or equivalent) before send; stops normalized to broker rules  
- [ ] Explainable logs per trade decision  
- [ ] No features from the **Out of scope** table above  

---

## Weekly “compile once” checklist (repeat end of every week)

1. Merge or copy all changed `.mqh` / `.mq5` into the **one** tree MetaEditor compiles.  
2. Close broken experiments; stubs must match real signatures.  
3. Press **Compile** once on the EA; fix errors until **0 errors**.  
4. Attach or run Strategy Tester **once** for that week’s acceptance check.  
5. Tag or note git commit / folder snapshot for the weekly baseline (optional but useful).

---

## After Phase 1

Only after the checklist above is stable: consider Phase 2 items from `concept.md` (MACD, Keltner, volume, retest, HTF bias, sessions) **one at a time**, each behind inputs and each ending with the same **single compile → test** discipline.
