# Backtest conventions

Every backtest result quoted from these samples must state the following, otherwise the number is not comparable to anything.

## Fixed assumptions

| Item | Value | Why |
|---|---|---|
| Starting balance | 1,000 USD | Small account, forces the result to survive fixed costs |
| Lot size | Fixed `0.01` | No sizing curve hiding drawdown; no martingale |
| Entry price | Next bar open after the signal bar closes | The only fill a retail account can realistically get |
| Spread / commission | Stated explicitly in USD per lot round turn | Free trades make a losing system look profitable |
| Sample split | First 70% in-sample, last 30% out-of-sample | Parameter choice never sees the test segment |
| Bar source | Broker history, snapshot date and hash recorded | Two machines must produce the same report |

## Reporting checklist

1. Trade count, win rate, average win / average loss, profit factor
2. Max drawdown (absolute and percent) — from the equity curve, not from closed trades
3. Year-by-year return table — one good year out of five is not an edge
4. Parameter sensitivity — nearby parameter values must still be positive on the test segment
5. Buy-and-hold comparison on the same instrument and period

## Common traps these conventions prevent

- **Look-ahead:** using the signal bar's close to enter at that same close
- **Repainting signals:** indicators that change on the forming bar
- **Survivorship of the search:** reporting only the best of thousands of parameter combinations
- **Cost blindness:** grids and frequent flips that only work with zero spread
- **Silent garbage:** NaN returns or dropped bars that quietly distort the equity curve