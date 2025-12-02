import 'package:flutter/material.dart';
import 'package:genui/genui.dart';
import 'package:genui_firebase_ai/genui_firebase_ai.dart';
import 'package:supergen/generated_surface_list.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController controller;
  late Animation<double> animation;
  final _inputController = TextEditingController();
  final _surfaceIDs = <String>[];

  ChatMessage? _chatMessage;
  late final GenUiManager _genUiManager;
  late final GenUiConversation _genUiConversation;

  @override
  void initState() {
    super.initState();
    _genUiManager = GenUiManager(catalog: CoreCatalogItems.asCatalog());
    final contentGenerator = FirebaseAiContentGenerator(
      catalog: CoreCatalogItems.asCatalog(),
      systemInstruction: '''
        You are an expert in creating funny riddles. Every time I give you a word,
        you should generate UI that displays one new riddle related to that word.
        Each riddle should have both a question and an answer.
        ''',
    );
    _genUiConversation = GenUiConversation(
      genUiManager: _genUiManager,
      contentGenerator: contentGenerator,
      onSurfaceAdded: _onSurfaceAdded,
      onSurfaceDeleted: _onSurfaceDeleted,
    );
  }

  @override
  void dispose() {
    _inputController.dispose();
    _genUiConversation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        body: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GeneratedSurfaceList(
                  surfaceIds: _surfaceIDs,
                  genUiConversation: _genUiConversation,
                ),
                Text(
                  "What do you want to apply for?",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 44),
                ),
                SizedBox(height: 44),
                TextFormField(
                  controller: _inputController,
                  decoration: InputDecoration(
                    label: Text("Enter some text"),
                    suffixIcon: IconButton(
                      onPressed: _sendUserPrompt,
                      icon: Icon(Icons.send),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _sendUserPrompt() async {
    if (_inputController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.error_outline, color: Colors.white),
              SizedBox(width: 12),
              Text("Please enter some prompt!"),
            ],
          ),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    if (_chatMessage != null) {
      _sendMessage(_inputController.text);
    }
  }

  _sendMessage(String text) {
    if (text.trim().isEmpty) return;
    _genUiConversation.sendRequest(UserMessage.text(text));
  }

  _onSurfaceAdded(SurfaceAdded update) {
    setState(() {
      _surfaceIDs.add(update.surfaceId);
    });
  }

  _onSurfaceDeleted(SurfaceRemoved update) {
    setState(() {
      _surfaceIDs.remove(update.surfaceId);
    });
  }
}
