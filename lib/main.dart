import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

// ======================== MODELS ========================
class CryptoPrice {
  final String symbol;
  final double price;
  final double change24h;
  final double marketCap;
  final double volume24h;
  final DateTime timestamp;

  CryptoPrice({
    required this.symbol,
    required this.price,
    required this.change24h,
    required this.marketCap,
    required this.volume24h,
    required this.timestamp,
  });

  String get formattedPrice => '\$${price.toStringAsFixed(2)}';
  String get formattedChange => '${change24h > 0 ? '+' : ''}${change24h.toStringAsFixed(2)}%';
  String get formattedMarketCap => '\$${(marketCap / 1e9).toStringAsFixed(2)}B';

  Color get priceColor => change24h >= 0 ? Colors.green : Colors.red;
}

class ChatMessage {
  final String id;
  final String text;
  final bool isUser;
  final DateTime timestamp;
  final String? messageType; // 'analysis', 'price', 'news', 'alert'

  ChatMessage({
    required this.id,
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.messageType,
  });

  String get formattedTime => DateFormat('HH:mm').format(timestamp);
}

class PortfolioAsset {
  final String symbol;
  final double quantity;
  final double buyPrice;
  final DateTime purchaseDate;

  PortfolioAsset({
    required this.symbol,
    required this.quantity,
    required this.buyPrice,
    required this.purchaseDate,
  });

  double getTotalValue(double currentPrice) => quantity * currentPrice;
  double getProfit(double currentPrice) => (currentPrice - buyPrice) * quantity;
  double getProfitPercentage(double currentPrice) => ((currentPrice - buyPrice) / buyPrice) * 100;
}

// ======================== PROVIDERS ========================
class CryptoProvider extends ChangeNotifier {
  final Map<String, CryptoPrice> _cryptoPrices = {};
  final List<PortfolioAsset> _portfolio = [];
  bool _isLoading = false;
  String? _error;

  Map<String, CryptoPrice> get cryptoPrices => _cryptoPrices;
  List<PortfolioAsset> get portfolio => _portfolio;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchCryptoPrices(List<String> symbols) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      for (String symbol in symbols) {
        await Future.delayed(const Duration(milliseconds: 300));
        // Mock crypto data
        _cryptoPrices[symbol] = CryptoPrice(
          symbol: symbol,
          price: _getMockPrice(symbol),
          change24h: (DateTime.now().millisecond % 10 - 5) * 0.5,
          marketCap: _getMockMarketCap(symbol),
          volume24h: _getMockVolume(symbol),
          timestamp: DateTime.now(),
        );
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void addPortfolioAsset(PortfolioAsset asset) {
    _portfolio.add(asset);
    notifyListeners();
  }

  void removePortfolioAsset(String symbol) {
    _portfolio.removeWhere((asset) => asset.symbol == symbol);
    notifyListeners();
  }

  double getPortfolioValue(Map<String, CryptoPrice> prices) {
    double total = 0;
    for (var asset in _portfolio) {
      if (prices.containsKey(asset.symbol)) {
        total += asset.getTotalValue(prices[asset.symbol]!.price);
      }
    }
    return total;
  }

  double _getMockPrice(String symbol) {
    final prices = {
      'BTC': 45000.0,
      'ETH': 2500.0,
      'BNB': 600.0,
      'SOL': 150.0,
      'ADA': 0.85,
      'XRP': 0.52,
    };
    return prices[symbol] ?? 100.0;
  }

  double _getMockMarketCap(String symbol) {
    final caps = {
      'BTC': 900e9,
      'ETH': 300e9,
      'BNB': 100e9,
      'SOL': 50e9,
    };
    return caps[symbol] ?? 10e9;
  }

  double _getMockVolume(String symbol) {
    return DateTime.now().millisecond * 1e6;
  }
}

class ChatAIProvider extends ChangeNotifier {
  final List<ChatMessage> _messages = [];
  bool _isLoading = false;
  String? _error;

  List<ChatMessage> get messages => _messages;
  bool get isLoading => _isLoading;
  String? get error => _error;

  void addMessage(ChatMessage message) {
    _messages.add(message);
    notifyListeners();
  }

  Future<void> sendMessage(String text, CryptoProvider cryptoProvider) async {
    addMessage(ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: text,
      isUser: true,
      timestamp: DateTime.now(),
    ));

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await Future.delayed(const Duration(seconds: 1));

      final response = _generateAIResponse(text, cryptoProvider);

      addMessage(ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        text: response,
        isUser: false,
        timestamp: DateTime.now(),
        messageType: _detectMessageType(text),
      ));
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  String _generateAIResponse(String userMessage, CryptoProvider cryptoProvider) {
    final lower = userMessage.toLowerCase();

    if (lower.contains('price') || lower.contains('btc') || lower.contains('eth')) {
      final btcPrice = cryptoProvider.cryptoPrices['BTC'];
      if (btcPrice != null) {
        return 'Bitcoin is currently trading at ${btcPrice.formattedPrice} with a 24h change of ${btcPrice.formattedChange}. '
            'The market cap stands at ${btcPrice.formattedMarketCap}.';
      }
    }

    if (lower.contains('portfolio')) {
      final value = cryptoProvider.getPortfolioValue(cryptoProvider.cryptoPrices);
      return 'Your portfolio contains ${cryptoProvider.portfolio.length} assets with a total value of \$${value.toStringAsFixed(2)}.';
    }

    if (lower.contains('analysis') || lower.contains('trend')) {
      return 'Based on current market data, Bitcoin shows strong support at \$40,000 level. '
          'Ethereum is consolidating above \$2,400. Consider dollar-cost averaging for long-term positions.';
    }

    if (lower.contains('risk') || lower.contains('manage')) {
      return 'Risk management tips: 1) Diversify across assets 2) Use stop-loss orders 3) Never invest more than you can afford to lose '
          '4) Keep 30% in stablecoins 5) Rebalance quarterly.';
    }

    return 'I\'m your crypto AI assistant. I can help you with: price tracking, portfolio management, market analysis, '
        'trading strategies, and risk management. What would you like to know?';
  }

  String _detectMessageType(String message) {
    final lower = message.toLowerCase();
    if (lower.contains('price')) return 'price';
    if (lower.contains('portfolio')) return 'analysis';
    if (lower.contains('alert')) return 'alert';
    return 'news';
  }

  void clearMessages() {
    _messages.clear();
    notifyListeners();
  }
}

// ======================== SCREENS ========================
void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CryptoProvider()),
        ChangeNotifierProvider(create: (_) => ChatAIProvider()),
      ],
      child: MaterialApp(
        title: 'Crypto AI Bot',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.amber),
          useMaterial3: true,
          appBarTheme: const AppBarTheme(
            elevation: 0,
            centerTitle: false,
            backgroundColor: Color(0xFF1A1A1A),
            foregroundColor: Colors.white,
          ),
          scaffoldBackgroundColor: const Color(0xFF0F0F0F),
        ),
        darkTheme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.amber,
            brightness: Brightness.dark,
          ),
          useMaterial3: true,
        ),
        themeMode: ThemeMode.dark,
        home: const CryptoAIBotScreen(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}

// ======================== MAIN SCREEN ========================
class CryptoAIBotScreen extends StatefulWidget {
  const CryptoAIBotScreen({Key? key}) : super(key: key);

  @override
  State<CryptoAIBotScreen> createState() => _CryptoAIBotScreenState();
}

class _CryptoAIBotScreenState extends State<CryptoAIBotScreen> with TickerProviderStateMixin {
  late TextEditingController _messageController;
  late ScrollController _scrollController;
  late TabController _tabController;

  final List<String> cryptoSymbols = ['BTC', 'ETH', 'BNB', 'SOL', 'ADA', 'XRP'];

  @override
  void initState() {
    super.initState();
    _messageController = TextEditingController();
    _scrollController = ScrollController();
    _tabController = TabController(length: 3, vsync: this);

    Future.microtask(() {
      context.read<CryptoProvider>().fetchCryptoPrices(cryptoSymbols);
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _sendMessage() {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    _messageController.clear();

    final cryptoProvider = context.read<CryptoProvider>();
    final chatProvider = context.read<ChatAIProvider>();

    chatProvider.sendMessage(text, cryptoProvider);
    _scrollToBottom();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('💰 Crypto AI Bot', style: TextStyle(fontWeight: FontWeight.bold)),
          bottom: TabBar(
            controller: _tabController,
            tabs: const [
              Tab(text: 'Chat', icon: Icon(Icons.chat)),
              Tab(text: 'Prices', icon: Icon(Icons.trending_up)),
              Tab(text: 'Portfolio', icon: Icon(Icons.wallet)),
            ],
          ),
        ),
        body: TabBarView(
          controller: _tabController,
          children: [
            _buildChatTab(),
            _buildPricesTab(),
            _buildPortfolioTab(),
          ],
        ),
      ),
    );
  }

  // ======================== CHAT TAB ========================
  Widget _buildChatTab() {
    return Consumer2<ChatAIProvider, CryptoProvider>(
      builder: (context, chatProvider, cryptoProvider, _) {
        return Column(
          children: [
            Expanded(
              child: chatProvider.messages.isEmpty
                  ? _buildEmptyChat()
                  : ListView.builder(
                      controller: _scrollController,
                      itemCount: chatProvider.messages.length,
                      itemBuilder: (context, index) {
                        final message = chatProvider.messages[index];
                        return _buildChatBubble(message);
                      },
                    ),
            ),
            if (chatProvider.isLoading)
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  children: [
                    SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation(Colors.amber[400]),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text('AI is thinking...', style: TextStyle(color: Colors.amber[400])),
                  ],
                ),
              ),
            _buildMessageInput(),
          ],
        );
      },
    );
  }

  Widget _buildEmptyChat() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.chat_bubble_outline, size: 64, color: Colors.amber[400]),
          const SizedBox(height: 16),
          Text('Start Crypto Conversation', style: TextStyle(fontSize: 18, color: Colors.amber[400])),
          const SizedBox(height: 8),
          Text('Ask about prices, portfolio, or trading strategies', style: TextStyle(color: Colors.grey[500])),
        ],
      ),
    );
  }

  Widget _buildChatBubble(ChatMessage message) {
    final isUser = message.isUser;
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isUser ? Colors.amber[700] : Colors.grey[800],
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(isUser ? 18 : 4),
            bottomRight: Radius.circular(isUser ? 4 : 18),
          ),
        ),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message.text,
              style: TextStyle(color: isUser ? Colors.black : Colors.white, fontSize: 15),
            ),
            const SizedBox(height: 4),
            Text(
              message.formattedTime,
              style: TextStyle(fontSize: 11, color: isUser ? Colors.black54 : Colors.grey[500]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageInput() {
    return Container(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 8,
        bottom: MediaQuery.of(context).viewInsets.bottom + 8,
      ),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: Colors.grey[800]!, width: 1)),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _messageController,
              decoration: InputDecoration(
                hintText: 'Ask about crypto...',
                hintStyle: TextStyle(color: Colors.grey[600]),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(24)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                filled: true,
                fillColor: Colors.grey[900],
              ),
              style: const TextStyle(color: Colors.white),
            ),
          ),
          const SizedBox(width: 8),
          FloatingActionButton(
            mini: true,
            backgroundColor: Colors.amber[600],
            onPressed: _sendMessage,
            child: const Icon(Icons.send, color: Colors.black),
          ),
        ],
      ),
    );
  }

  // ======================== PRICES TAB ========================
  Widget _buildPricesTab() {
    return Consumer<CryptoProvider>(
      builder: (context, cryptoProvider, _) {
        if (cryptoProvider.isLoading) {
          return Center(
            child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation(Colors.amber[400])),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: cryptoProvider.cryptoPrices.length,
          itemBuilder: (context, index) {
            final symbol = cryptoProvider.cryptoPrices.keys.toList()[index];
            final price = cryptoProvider.cryptoPrices[symbol]!;

            return Card(
              color: Colors.grey[900],
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(symbol, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.amber)),
                        Text(price.formattedPrice, style: const TextStyle(fontSize: 16, color: Colors.white)),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(price.formattedChange, style: TextStyle(fontSize: 16, color: price.priceColor, fontWeight: FontWeight.bold)),
                        Text('Vol: ${(price.volume24h / 1e9).toStringAsFixed(2)}B', style: TextStyle(fontSize: 12, color: Colors.grey[500])),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  // ======================== PORTFOLIO TAB ========================
  Widget _buildPortfolioTab() {
    return Consumer<CryptoProvider>(
      builder: (context, cryptoProvider, _) {
        final portfolio = cryptoProvider.portfolio;

        if (portfolio.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.wallet_outlined, size: 64, color: Colors.amber[400]),
                const SizedBox(height: 16),
                Text('No Assets Yet', style: TextStyle(fontSize: 18, color: Colors.amber[400])),
                const SizedBox(height: 24),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.amber[600]),
                  onPressed: () => _showAddAssetDialog(),
                  child: const Text('Add Asset', style: TextStyle(color: Colors.black)),
                ),
              ],
            ),
          );
        }

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              color: Colors.amber[700],
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Portfolio Value', style: TextStyle(color: Colors.black, fontSize: 14)),
                    Text(
                      '\$${cryptoProvider.getPortfolioValue(cryptoProvider.cryptoPrices).toStringAsFixed(2)}',
                      style: const TextStyle(color: Colors.black, fontSize: 28, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            ...portfolio.map((asset) {
              final price = cryptoProvider.cryptoPrices[asset.symbol];
              final currentValue = price?.price ?? 0;
              final totalValue = asset.getTotalValue(currentValue);
              final profit = asset.getProfit(currentValue);
              final profitPct = asset.getProfitPercentage(currentValue);

              return Card(
                color: Colors.grey[900],
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(asset.symbol, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.amber)),
                          Text('${asset.quantity} coins', style: TextStyle(color: Colors.grey[400])),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Value: \$${totalValue.toStringAsFixed(2)}', style: const TextStyle(color: Colors.white)),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(profit >= 0 ? '+\$${profit.toStringAsFixed(2)}' : '-\$${profit.abs().toStringAsFixed(2)}',
                                style: TextStyle(color: profit >= 0 ? Colors.green : Colors.red),
                              ),
                              Text('${profitPct.toStringAsFixed(2)}%',
                                style: TextStyle(fontSize: 12, color: profitPct >= 0 ? Colors.green : Colors.red),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: 16),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.amber[600]),
              onPressed: () => _showAddAssetDialog(),
              child: const Text('Add Asset', style: TextStyle(color: Colors.black)),
            ),
          ],
        );
      },
    );
  }

  void _showAddAssetDialog() {
    final symbolController = TextEditingController();
    final quantityController = TextEditingController();
    final priceController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey[900],
        title: const Text('Add Crypto Asset', style: TextStyle(color: Colors.amber)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: symbolController,
              decoration: const InputDecoration(labelText: 'Symbol (BTC, ETH, etc.)', labelStyle: TextStyle(color: Colors.white)),
              style: const TextStyle(color: Colors.white),
            ),
            TextField(
              controller: quantityController,
              decoration: const InputDecoration(labelText: 'Quantity', labelStyle: TextStyle(color: Colors.white)),
              style: const TextStyle(color: Colors.white),
              keyboardType: TextInputType.number,
            ),
            TextField(
              controller: priceController,
              decoration: const InputDecoration(labelText: 'Buy Price', labelStyle: TextStyle(color: Colors.white)),
              style: const TextStyle(color: Colors.white),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.amber[600]),
            onPressed: () {
              final asset = PortfolioAsset(
                symbol: symbolController.text.toUpperCase(),
                quantity: double.parse(quantityController.text),
                buyPrice: double.parse(priceController.text),
                purchaseDate: DateTime.now(),
              );
              context.read<CryptoProvider>().addPortfolioAsset(asset);
              Navigator.pop(context);
            },
            child: const Text('Add', style: TextStyle(color: Colors.black)),
          ),
        ],
      ),
    );
  }
}

