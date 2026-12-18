# MQL4 EA Samples

Small, readable MetaTrader 4 expert advisors used as reference implementations, together with the backtest conventions I hold every EA to.

**Research samples only. Not trading advice. Do not run them on a live account.**

## Samples

| File | Idea |
|---|---|
| [`SampleEmaCross.mq4`](SampleEmaCross.mq4) | Fast/slow EMA cross, fixed lot, ATR-based stop loss and take profit, one position at a time, entries evaluated on new bar only |

## Conventions these samples follow

- **Fixed lot** (`0.01`) — no martingale, no grid, no risk-percent sizing hidden in the lots calculation
- **Closed bars only** — a signal is evaluated once per new bar; no look-ahead, no repainting
- **One position at a time** — a pending signal is ignored while a position is open
- **Server-side SL/TP** — protection is attached to the order at open, not managed by a tick loop that can miss a spike
- **Explicit inputs** — every tunable is an `input` with a comment; nothing is hard-coded in the body

## Backtest conventions

See [`BACKTEST_CONVENTIONS.md`](BACKTEST_CONVENTIONS.md) for the assumptions a result must state before anyone quotes it (starting balance, lot size, fill assumption, spread/commission, sample split).

## License

MIT — see [LICENSE](LICENSE).