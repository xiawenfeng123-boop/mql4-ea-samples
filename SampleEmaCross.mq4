//+------------------------------------------------------------------+
//|                                             SampleEmaCross.mq4   |
//|  Reference sample: EMA cross, fixed lot, ATR stop, new-bar entry |
//|  Research sample only - not trading advice, not for live accounts|
//+------------------------------------------------------------------+
#property copyright "Wenfeng Xia"
#property link      ""
#property version   "1.00"
#property strict

// --- Inputs -------------------------------------------------------------
input int    FastEMAPeriod    = 10;       // Fast EMA period
input int    SlowEMAPeriod    = 30;       // Slow EMA period
input int    ATRPeriod        = 14;       // ATR period for stops
input double ATRStopMultiple  = 2.0;      // Stop loss distance = ATR * multiple
input double TakeProfitMultiple = 3.0;    // Take profit distance = ATR * multiple
input double FixedLotSize     = 0.01;     // Fixed lot size (no risk sizing)
input int    MagicNumber      = 20260101; // Magic number for this EA
input int    MaxSlippagePoints = 10;      // Max slippage in points

// --- State --------------------------------------------------------------
datetime g_lastBarTime = 0;

//+------------------------------------------------------------------+
//| Validate inputs on startup                                       |
//+------------------------------------------------------------------+
int OnInit()
{
   if (FastEMAPeriod < 1 || SlowEMAPeriod <= FastEMAPeriod)
   {
      Print("Init failed: FastEMAPeriod must be >= 1 and smaller than SlowEMAPeriod");
      return(INIT_PARAMETERS_INCORRECT);
   }
   if (FixedLotSize <= 0.0 || ATRStopMultiple <= 0.0)
   {
      Print("Init failed: lot size and ATR multiple must be positive");
      return(INIT_PARAMETERS_INCORRECT);
   }
   return(INIT_SUCCEEDED);
}

//+------------------------------------------------------------------+
//| Tick handler: signal is evaluated once per new bar only         |
//+------------------------------------------------------------------+
void OnTick()
{
   // Closed-bar gate: ignore every tick of the bar already processed.
   if (Time[0] == g_lastBarTime) return;
   g_lastBarTime = Time[0];

   // One position at a time, only positions opened by this EA.
   if (HasOpenPosition()) return;

   double atr = iATR(NULL, 0, ATRPeriod, 1);   // closed bar only
   if (atr <= 0.0) return;

   double fastPrev = iMA(NULL, 0, FastEMAPeriod, 0, MODE_EMA, PRICE_CLOSE, 2);
   double slowPrev = iMA(NULL, 0, SlowEMAPeriod, 0, MODE_EMA, PRICE_CLOSE, 2);
   double fastLast = iMA(NULL, 0, FastEMAPeriod, 0, MODE_EMA, PRICE_CLOSE, 1);
   double slowLast = iMA(NULL, 0, SlowEMAPeriod, 0, MODE_EMA, PRICE_CLOSE, 1);

   bool crossUp   = (fastPrev <= slowPrev) && (fastLast > slowLast);
   bool crossDown = (fastPrev >= slowPrev) && (fastLast < slowLast);

   if (crossUp)
      OpenTrade(OP_BUY, atr);
   else if (crossDown)
      OpenTrade(OP_SELL, atr);
}

//+------------------------------------------------------------------+
//| Open a market order with server-side stop loss and take profit   |
//+------------------------------------------------------------------+
void OpenTrade(int direction, double atr)
{
   double lot   = NormalizeLot(FixedLotSize);
   double price = (direction == OP_BUY) ? Ask : Bid;
   double stopDistance   = atr * ATRStopMultiple;
   double targetDistance = atr * TakeProfitMultiple;

   double stopLoss, takeProfit;
   if (direction == OP_BUY)
   {
      stopLoss   = NormalizeDouble(price - stopDistance, Digits);
      takeProfit = NormalizeDouble(price + targetDistance, Digits);
   }
   else
   {
      stopLoss   = NormalizeDouble(price + stopDistance, Digits);
      takeProfit = NormalizeDouble(price - targetDistance, Digits);
   }

   string tag = (direction == OP_BUY) ? "EMA-CROSS-BUY" : "EMA-CROSS-SELL";
   int ticket = OrderSend(Symbol(), direction, lot, NormalizeDouble(price, Digits),
                          MaxSlippagePoints, stopLoss, takeProfit, tag,
                          MagicNumber, 0, (direction == OP_BUY) ? clrBlue : clrRed);
   if (ticket < 0)
      Print("OrderSend failed: code=", GetLastError(), " dir=", direction, " lot=", lot);
}

//+------------------------------------------------------------------+
//| True when this EA already holds a position on the symbol        |
//+------------------------------------------------------------------+
bool HasOpenPosition()
{
   for (int i = OrdersTotal() - 1; i >= 0; i--)
   {
      if (!OrderSelect(i, SELECT_BY_POS, MODE_TRADES)) continue;
      if (OrderSymbol() != Symbol())                   continue;
      if (OrderMagicNumber() != MagicNumber)           continue;
      if (OrderType() == OP_BUY || OrderType() == OP_SELL) return true;
   }
   return false;
}

//+------------------------------------------------------------------+
//| Round lot to the broker's volume step, clamped to min/max        |
//+------------------------------------------------------------------+
double NormalizeLot(double lot)
{
   double step = MarketInfo(Symbol(), MODE_LOTSTEP);
   double minLot = MarketInfo(Symbol(), MODE_MINLOT);
   double maxLot = MarketInfo(Symbol(), MODE_MAXLOT);
   if (step <= 0.0) step = 0.01;
   double rounded = MathFloor(lot / step + 0.5) * step;
   if (rounded < minLot) rounded = minLot;
   if (rounded > maxLot) rounded = maxLot;
   return NormalizeDouble(rounded, 2);
}
//+------------------------------------------------------------------+