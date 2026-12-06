import 'package:firebase_ai/firebase_ai.dart';
import 'package:flutter/material.dart';

class DirectGeminiTest extends StatefulWidget {
  const DirectGeminiTest({super.key});

  @override
  State<DirectGeminiTest> createState() => _DirectGeminiTestState();
}

class _DirectGeminiTestState extends State<DirectGeminiTest> {
  final ScrollController _scrollController = ScrollController();
  Stream<String>? _stream;

  String _reply = 'Press the button for one direct call.';
  bool _waiting = false;

  Future<void> _ask() async {
    if (_waiting) return;

    setState(() {
      _waiting = true;
      _reply = "Thinking…";
    });

    try {
      final model = FirebaseAI.googleAI().generativeModel(
        model: 'gemini-3.5-flash-lite',
      );

      final response = await model.generateContent([
        Content.text("Explain Flutter in one sentence."),
      ]);

      setState(() {
        _reply = response.text ?? "No text in response.";
      });
    } catch (e) {
      setState(() {
        _reply = "Error: $e";
      });
    } finally {
      setState(() {
        _waiting = false;
      });
    }
  }

  void _askStream() {
    setState(() {
      _stream = _generate();
    });
  }

  void _scrollToBottom() {
    if (!_scrollController.hasClients) return;
    _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Stream<String> _generate() async* {
    var replay = "";
    try {
      final model = FirebaseAI.googleAI().generativeModel(
        model: 'gemini-3.5-flash-lite',
      );
      final stream = model.generateContentStream([
        Content.text('Explain Flutter in 5 lines'),
      ]);

      await for (final chunk in stream) {
        replay += chunk.text ?? '';
        yield replay;
      }
    } catch (e) {
      yield "Error $e";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Direct Gemini test')),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              child: StreamBuilder<String>(
                stream: _stream,
                builder: (context, snapshot) {
                  if (snapshot.hasError){
                    return Text(("Error: ${snapshot.error}"));
                  }
                  final streaming = snapshot.connectionState == ConnectionState.waiting || snapshot.connectionState == ConnectionState.active;
                  var text = snapshot.data;
                  if (text == null) {
                    text = streaming
                        ? 'Thinking…'
                        : 'Press the button for one streamed call.';
                  }
                  if (snapshot.hasData){
                    WidgetsBinding.instance.addPostFrameCallback(
                        (_) => _scrollToBottom(),
                    );
                  }

                  return SingleChildScrollView(
                    controller: _scrollController,
                    child: Text(
                      streaming && snapshot.hasData ? '$text ▍' : text,
                    ),
                  );
                },
              ),
            ),
            ElevatedButton(
              onPressed: _askStream,
              child: const Text('Ask Gemini directly'),
            ),
          ],
        ),
      ),
    );
  }
}
