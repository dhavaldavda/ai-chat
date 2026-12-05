import 'package:firebase_ai/firebase_ai.dart';
import 'package:flutter/material.dart';

class DirectGeminiTest extends StatefulWidget {
  const DirectGeminiTest({super.key});

  @override
  State<DirectGeminiTest> createState() =>  _DirectGeminiTestState();

}

class _DirectGeminiTestState extends State<DirectGeminiTest>{

  String _reply = 'Press the button for one direct call.';
  bool _waiting = false;

  Future<void> _ask() async {
    if (_waiting) return;

    setState(() {
      _waiting = true;
      _reply = "Thinking…";
    });

    try {

      final model = FirebaseAI.googleAI().generativeModel(model: 'gemini-3.5-flash-lite');

      final response = await model.generateContent([
        Content.text("Explain Flutter in one sentence.")
      ]);

      setState(() {
        _reply = response.text ?? "No text in response.";
      });
    } catch (e){
        setState(() {
          _reply = "Error: $e";
        });
    } finally {
        setState(() {
          _waiting = false;
        });
    }
  }

  @override
  Widget build(BuildContext context){
    return Scaffold(
      appBar: AppBar(title: const Text('Direct Gemini test'),),
      body: Padding(padding: EdgeInsets.all(16), child: Column(
        children: [
          Expanded(child: SingleChildScrollView(
            child: Text(_reply),
          ),),
          ElevatedButton(onPressed: _waiting ? null : _ask , child: const Text('Ask Gemini directly'))
        ],
      ),),
    );
  }


}