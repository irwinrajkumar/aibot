import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/chat_provider.dart';
import '../providers/session_provider.dart';
import '../screens/chat_screen.dart';
import '../widgets/session_tile.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _showSidebar = true;

  @override
  void initState() {
    super.initState();
    // Initialize a new session on app start
    Future.microtask(() {
      final sessionProvider = context.read<SessionProvider>();
      sessionProvider.createSession('New Chat');
      context.read<ChatProvider>().initializeNewSession();
    });
  }

  void _showNewSessionDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('New Conversation'),
        content: TextField(
          autofocus: true,
          decoration: InputDecoration(
            hintText: 'Enter conversation title',
            border: OutlineInputBorder(),
          ),
          onSubmitted: (value) {
            context.read<SessionProvider>().createSession(value);
            context.read<ChatProvider>().initializeNewSession();
            Navigator.pop(context);
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<SessionProvider>().createSession('New Chat');
              context.read<ChatProvider>().initializeNewSession();
              Navigator.pop(context);
            },
            child: Text('Create'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return Scaffold(
      appBar: AppBar(
        title: Text('AI Bot Chat'),
        elevation: 0,
        actions: [
          if (isMobile)
            IconButton(
              icon: Icon(_showSidebar ? Icons.close : Icons.menu),
              onPressed: () {
                setState(() => _showSidebar = !_showSidebar);
              },
            ),
          IconButton(
            icon: Icon(Icons.add),
            onPressed: _showNewSessionDialog,
            tooltip: 'New Conversation',
          ),
        ],
      ),
      body: Row(
        children: [
          // Sidebar
          if (_showSidebar || !isMobile)
            Consumer<SessionProvider>(
              builder: (context, sessionProvider, _) => SizedBox(
                width: isMobile ? 250 : 280,
                child: Container(
                  decoration: BoxDecoration(
                    border: Border(
                      right: BorderSide(
                        color: Colors.grey[300]!,
                        width: 1.0,
                      ),
                    ),
                  ),
                  child: Column(
                    children: [
                      // Header
                      Container(
                        padding: EdgeInsets.all(16.0),
                        child: Text(
                          'Conversations',
                          style: TextStyle(
                            fontSize: 18.0,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      // Sessions List
                      Expanded(
                        child: sessionProvider.sessions.isEmpty
                            ? Center(
                                child: Text(
                                  'No conversations yet',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.grey[600],
                                  ),
                                ),
                              )
                            : ListView.builder(
                                itemCount: sessionProvider.sessions.length,
                                itemBuilder: (context, index) {
                                  final session = sessionProvider.sessions[index];
                                  return SessionTile(
                                    title: session.title,
                                    subtitle: '${session.messageCount} messages',
                                    onTap: () {
                                      sessionProvider.selectSession(session.id);
                                      context
                                          .read<ChatProvider>()
                                          .initializeNewSession();
                                      if (isMobile) {
                                        setState(() => _showSidebar = false);
                                      }
                                    },
                                    onDelete: () {
                                      sessionProvider.deleteSession(session.id);
                                    },
                                    isSelected:
                                        sessionProvider.currentSessionId ==
                                            session.id,
                                  );
                                },
                              ),
                      ),

                      // Footer
                      Padding(
                        padding: EdgeInsets.all(16.0),
                        child: Column(
                          children: [
                            Divider(),
                            SizedBox(height: 8.0),
                            ListTile(
                              leading: Icon(Icons.settings),
                              title: Text('Settings'),
                              onTap: () {
                                // TODO: Navigate to settings
                              },
                            ),
                            ListTile(
                              leading: Icon(Icons.help_outline),
                              title: Text('Help'),
                              onTap: () {
                                // TODO: Show help
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

          // Main Chat Area
          Expanded(
            child: ChatScreen(),
          ),
        ],
      ),
    );
  }
}

