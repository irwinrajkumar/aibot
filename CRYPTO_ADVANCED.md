# Crypto AI Bot - Advanced Guide & Quick Reference

## 🎯 Quick Reference

### Key Methods

```dart
// CryptoProvider Methods
CryptoProvider cryptoProvider = context.read<CryptoProvider>();

cryptoProvider.fetchCryptoPrices(['BTC', 'ETH']); // Fetch prices
cryptoProvider.addPortfolioAsset(asset);          // Add asset
cryptoProvider.removePortfolioAsset('BTC');       // Remove asset
cryptoProvider.getPortfolioValue(prices);         // Get total value
```

```dart
// ChatAIProvider Methods
ChatAIProvider chatProvider = context.read<ChatAIProvider>();

chatProvider.sendMessage(text, cryptoProvider);   // Send message
chatProvider.addMessage(message);                 // Add message
chatProvider.clearMessages();                     // Clear history
```

### Accessing Data from UI

```dart
// Using Consumer
Consumer<CryptoProvider>(
  builder: (context, provider, _) {
    return Text(provider.cryptoPrices['BTC']?.formattedPrice ?? 'N/A');
  },
)

// Using watch (Dart 3.0+)
context.watch<CryptoProvider>().messages

// Using read (one-time access)
context.read<CryptoProvider>().fetchCryptoPrices(['BTC']);
```

---

## 🔄 State Management Flow

### Adding a Crypto Asset

```
User fills form in _showAddAssetDialog()
         ↓
Creates PortfolioAsset object
         ↓
Calls context.read<CryptoProvider>().addPortfolioAsset(asset)
         ↓
CryptoProvider adds to _portfolio list
         ↓
CryptoProvider calls notifyListeners()
         ↓
Consumer<CryptoProvider> rebuilds
         ↓
Portfolio UI updates with new asset
```

### Sending a Chat Message

```
User types message and presses send
         ↓
_sendMessage() is triggered
         ↓
ChatAIProvider.sendMessage(text, cryptoProvider)
         ↓
User message added to _messages
         ↓
notifyListeners() → UI updates
         ↓
AI generates response
         ↓
AI response added to _messages
         ↓
notifyListeners() → UI updates
         ↓
Message displays in chat
```

---

## 💡 Advanced Features

### Feature 1: Price Alerts

```dart
class PriceAlert {
  final String symbol;
  final double targetPrice;
  final AlertType type; // ABOVE, BELOW
  
  bool shouldTrigger(double currentPrice) {
    if (type == AlertType.above) {
      return currentPrice >= targetPrice;
    } else {
      return currentPrice <= targetPrice;
    }
  }
}

// Usage in CryptoProvider
List<PriceAlert> _alerts = [];

void checkAlerts() {
  for (var alert in _alerts) {
    final price = _cryptoPrices[alert.symbol]?.price ?? 0;
    if (alert.shouldTrigger(price)) {
      _showNotification('Alert: ${alert.symbol} hit target price');
    }
  }
}
```

### Feature 2: Portfolio Performance Tracking

```dart
class PortfolioStats {
  double totalInvested = 0;
  double totalValue = 0;
  double totalProfit = 0;
  double profitPercentage = 0;
  
  void calculate(List<PortfolioAsset> portfolio, Map<String, CryptoPrice> prices) {
    totalInvested = 0;
    totalValue = 0;
    
    for (var asset in portfolio) {
      totalInvested += asset.buyPrice * asset.quantity;
      final currentPrice = prices[asset.symbol]?.price ?? 0;
      totalValue += currentPrice * asset.quantity;
    }
    
    totalProfit = totalValue - totalInvested;
    profitPercentage = (totalProfit / totalInvested) * 100;
  }
}

// Usage
final stats = PortfolioStats();
stats.calculate(portfolio, cryptoPrices);
```

### Feature 3: Market Analysis

```dart
class MarketAnalysis {
  final String symbol;
  final double rsi; // 0-100
  final String trend; // BULLISH, BEARISH, NEUTRAL
  final double resistance;
  final double support;
  
  String getAnalysis() {
    if (rsi > 70) return 'Overbought - Consider selling';
    if (rsi < 30) return 'Oversold - Consider buying';
    if (trend == 'BULLISH') return 'Strong uptrend - Buy signal';
    if (trend == 'BEARISH') return 'Strong downtrend - Sell signal';
    return 'Neutral - Wait for confirmation';
  }
}
```

### Feature 4: Enhanced AI Responses

```dart
String _generateAdvancedAIResponse(String userMessage, CryptoProvider cryptoProvider) {
  final lower = userMessage.toLowerCase();
  
  // Sentiment Analysis
  if (lower.contains('bullish')) {
    return 'Market sentiment is positive. Consider:\n'
        '1. Accumulating on dips\n'
        '2. Dollar-cost averaging\n'
        '3. Setting profit targets at resistance levels';
  }
  
  // Risk Assessment
  if (lower.contains('risk') || lower.contains('portfolio')) {
    final allocation = _analyzePortfolioRisk(cryptoProvider.portfolio);
    return 'Your portfolio risk score: $allocation\n'
        'Recommendation: ${_getRiskRecommendation(allocation)}';
  }
  
  // Technical Analysis Request
  if (lower.contains('support') || lower.contains('resistance')) {
    return _generateTechnicalAnalysis();
  }
  
  return 'Analysis complete. Ask specific questions for more detailed insights.';
}

String _analyzePortfolioRisk(List<PortfolioAsset> portfolio) {
  // Risk calculation logic
  return 'Moderate';
}

String _getRiskRecommendation(String riskLevel) {
  const recommendations = {
    'Low': 'Current allocation is safe. Consider increasing positions.',
    'Moderate': 'Good balance. Maintain current allocation.',
    'High': 'Consider reducing position sizes to manage risk.',
  };
  return recommendations[riskLevel] ?? 'Analyze portfolio composition.';
}

String _generateTechnicalAnalysis() {
  return 'BTC Technical Analysis:\n'
      'Support: \$40,000\n'
      'Resistance: \$45,000\n'
      'RSI: 55 (Neutral)\n'
      'MACD: Bullish\n'
      'Recommendation: Buy on dips, sell at resistance';
}
```

### Feature 5: Real-time Price Updates

```dart
class RealtimeCryptoService {
  late StreamController<Map<String, CryptoPrice>> _priceStream;
  late Timer _updateTimer;
  
  void startRealtimeUpdates(List<String> symbols) {
    _priceStream = StreamController.broadcast();
    
    _updateTimer = Timer.periodic(Duration(seconds: 5), (_) {
      final prices = <String, CryptoPrice>{};
      for (var symbol in symbols) {
        prices[symbol] = CryptoPrice(
          symbol: symbol,
          price: _getLatestPrice(symbol),
          change24h: _get24hChange(symbol),
          marketCap: _getMarketCap(symbol),
          volume24h: _getVolume24h(symbol),
          timestamp: DateTime.now(),
        );
      }
      _priceStream.add(prices);
    });
  }
  
  Stream<Map<String, CryptoPrice>> get priceStream => _priceStream.stream;
  
  void dispose() {
    _updateTimer.cancel();
    _priceStream.close();
  }
}

// Usage in UI
StreamBuilder<Map<String, CryptoPrice>>(
  stream: realtimeService.priceStream,
  builder: (context, snapshot) {
    if (snapshot.hasData) {
      final prices = snapshot.data!;
      return ListView.builder(
        itemCount: prices.length,
        itemBuilder: (context, index) {
          final price = prices.values.toList()[index];
          return PriceCard(price: price);
        },
      );
    }
    return LoadingIndicator();
  },
)
```

### Feature 6: Persistent Portfolio Data

```dart
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class PortfolioPersistence {
  static const String _portfolioKey = 'crypto_portfolio';
  
  Future<void> savePortfolio(List<PortfolioAsset> portfolio) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = portfolio.map((asset) {
      return {
        'symbol': asset.symbol,
        'quantity': asset.quantity,
        'buyPrice': asset.buyPrice,
        'purchaseDate': asset.purchaseDate.toIso8601String(),
      };
    }).toList();
    await prefs.setString(_portfolioKey, jsonEncode(jsonList));
  }
  
  Future<List<PortfolioAsset>> loadPortfolio() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_portfolioKey);
    if (jsonString == null) return [];
    
    final jsonList = jsonDecode(jsonString) as List;
    return jsonList.map((item) {
      return PortfolioAsset(
        symbol: item['symbol'],
        quantity: item['quantity'],
        buyPrice: item['buyPrice'],
        purchaseDate: DateTime.parse(item['purchaseDate']),
      );
    }).toList();
  }
}
```

### Feature 7: Export Portfolio Report

```dart
class PortfolioReporter {
  String generateReport(
    List<PortfolioAsset> portfolio,
    Map<String, CryptoPrice> prices,
  ) {
    final buffer = StringBuffer();
    buffer.writeln('=== PORTFOLIO REPORT ===');
    buffer.writeln('Generated: ${DateTime.now()}');
    buffer.writeln('');
    
    double totalInvested = 0;
    double totalValue = 0;
    
    for (var asset in portfolio) {
      final price = prices[asset.symbol]?.price ?? 0;
      final invested = asset.buyPrice * asset.quantity;
      final value = price * asset.quantity;
      final profit = value - invested;
      final profitPct = (profit / invested) * 100;
      
      totalInvested += invested;
      totalValue += value;
      
      buffer.writeln('${asset.symbol}');
      buffer.writeln('  Quantity: ${asset.quantity}');
      buffer.writeln('  Buy Price: \$${asset.buyPrice}');
      buffer.writeln('  Current Price: \$${price.toStringAsFixed(2)}');
      buffer.writeln('  Invested: \$${invested.toStringAsFixed(2)}');
      buffer.writeln('  Value: \$${value.toStringAsFixed(2)}');
      buffer.writeln('  Profit/Loss: \$${profit.toStringAsFixed(2)} (${profitPct.toStringAsFixed(2)}%)');
      buffer.writeln('');
    }
    
    final totalProfit = totalValue - totalInvested;
    final totalProfitPct = (totalProfit / totalInvested) * 100;
    
    buffer.writeln('=== SUMMARY ===');
    buffer.writeln('Total Invested: \$${totalInvested.toStringAsFixed(2)}');
    buffer.writeln('Total Value: \$${totalValue.toStringAsFixed(2)}');
    buffer.writeln('Total Profit/Loss: \$${totalProfit.toStringAsFixed(2)}');
    buffer.writeln('Return %: ${totalProfitPct.toStringAsFixed(2)}%');
    
    return buffer.toString();
  }
}
```

---

## 🛠️ Customization Examples

### Add More Tab (Watchlist Tab)

```dart
// In CryptoAIBotScreen
@override
void initState() {
  super.initState();
  _tabController = TabController(length: 4, vsync: this); // Change to 4
}

// In build() TabBar
tabs: const [
  Tab(text: 'Chat', icon: Icon(Icons.chat)),
  Tab(text: 'Prices', icon: Icon(Icons.trending_up)),
  Tab(text: 'Portfolio', icon: Icon(Icons.wallet)),
  Tab(text: 'Watchlist', icon: Icon(Icons.bookmark)), // Add this
],

// In build() TabBarView
children: [
  _buildChatTab(),
  _buildPricesTab(),
  _buildPortfolioTab(),
  _buildWatchlistTab(), // Add this
],

// Add new method
Widget _buildWatchlistTab() {
  return Center(
    child: Text('Watchlist coming soon!'),
  );
}
```

### Custom Color Theme

```dart
// In MyApp theme
theme: ThemeData(
  colorScheme: ColorScheme.fromSeed(seedColor: Colors.green), // Change color
  useMaterial3: true,
  scaffoldBackgroundColor: const Color(0xFF1A1A1A), // Lighter dark
)
```

---

## 🐛 Troubleshooting

### Messages not updating
- Check that `notifyListeners()` is called in provider
- Ensure you're using `Consumer` or `watch()` in UI

### Portfolio not saving
- Implement SharedPreferences as shown in Feature 6
- Verify JSON serialization

### Slow AI responses
- Add caching for common queries
- Implement response debouncing

---

## 📚 Resources

- [Provider Package](https://pub.dev/packages/provider)
- [CoinGecko API](https://www.coingecko.com/api)
- [CoinMarketCap API](https://coinmarketcap.com/api)
- [OpenAI API](https://platform.openai.com)
- [Flutter Documentation](https://flutter.dev)

---

**Document Version**: 1.0  
**Last Updated**: February 2026

