import 'package:firebase_ai/firebase_ai.dart';
import 'package:flutter/material.dart';

class PlanMyEvening extends StatefulWidget {
  const PlanMyEvening({super.key});

  @override
  State<PlanMyEvening> createState() => _PlanMyEveningState();
}

class _PlanMyEveningState extends State<PlanMyEvening> {
  Map<String, dynamic>? _weather;
  List<Map<String, dynamic>> _restaurants = [];
  String _replay = "";
  String? _error;
  bool _loading = false;

  Map<String, dynamic> _getWeather(String location) {
    if (location.toLowerCase() == 'ahmedabad') {
      return {
        'location': 'Ahmedabad',
        'temperature': 29,
        'description': 'Sunny and dry',
      };
    }
    return {'location': location, 'temperature': 25, 'description': 'Clear'};
  }

  List<Map<String, dynamic>> _findRestaurants(String location, String cuisine) {
    if (location.toLowerCase() == 'ahmedabad' &&
        cuisine.toLowerCase() == 'gujarati') {
      return [
        {'name': 'Agashiye', 'cuisine': 'Gujarati', 'rating': 4.7},
        {'name': 'Gordhan Thal', 'cuisine': 'Gujarati', 'rating': 4.6},
      ];
    }
    return [
      {
        'name': 'City Kitchen',
        'cuisine': cuisine.isEmpty ? 'Multi-cuisine' : cuisine,
        'rating': 4.4,
      },
    ];
  }

  Future<Map<String, dynamic>> _runTool(FunctionCall call) async {
    switch (call.name) {
      case "get_weather":
        final result = _getWeather(
          call.args["location"] as String ?? "Ahmedabad",
        );

        setState(() {
          _weather = result;
        });

        return result;

      case "find_restaurants":
        final results = _findRestaurants(
          call.args['location'] as String? ?? 'Ahmedabad',
          call.args['cuisine'] as String? ?? '',
        );

        setState(() {
          _restaurants = results;
        });

        return {'restaurants': results};

      default:
        throw Exception('Unknown function call: ${call.name}');
    }
  }

  Future<void> _plan() async {
    setState(() {
      _loading = true;
      _weather = null;
      _restaurants = [];
      _replay = "";
      _error = null;
    });

    try {
      final model = FirebaseAI.googleAI().generativeModel(
        model: "gemini-3.5-flash-lite",
        tools: [
          Tool.functionDeclarations([
            FunctionDeclaration(
              'get_weather',
              'Get the current weather for a city.',
              parameters: {
                'location': Schema(
                  SchemaType.string,
                  description: 'The city name, for example Ahmedabad.',
                ),
              },
            ),
            FunctionDeclaration(
              'find_restaurants',
              'Find restaurants in a city, optionally filtered by cuisine.',
              parameters: {
                'location': Schema(
                  SchemaType.string,
                  description: 'The city name, for example Ahmedabad.',
                ),
                'cuisine': Schema(
                  SchemaType.string,
                  description: 'Cuisine type, for example Gujarati.',
                ),
              },
            ),
          ]),
        ],
      );

      final chat = model.startChat();
      var message =
        Content.text(
          'Find good Gujarati restaurants in Ahmedabad, '
              'and tell me the weather there too.',
        );

      var guard = 0;
      while (guard < 5){
        guard++;
        var turnText = "";
        var calls = <FunctionCall>[];

        await for (final chunk in chat.sendMessageStream(message)){
          turnText += chunk.text ?? "";
            setState(() {
              _replay = turnText;
            });

            if (chunk.functionCalls.isNotEmpty){
               calls = chunk.functionCalls.toList();
            }
        }

        if (calls.isEmpty){
          break;
        }

        final functionResponse = <FunctionResponse>[];
        for (final call in calls){
          functionResponse.add(FunctionResponse(call.name, await _runTool(call)));
        }

        setState(() {
          _replay = "";
        });
        message = Content.functionResponses(functionResponse);
      }

      setState(() {
        _loading = false;
      });

      //   final functionResponses = <FunctionResponse>[];
      //   for (final call in response.functionCalls ){
      //     functionResponses.add(
      //         FunctionResponse(call.name, await _runTool(call))
      //     );
      //   }
      //   response = await chat.sendMessage(
      //     Content.functionResponses(functionResponses),
      //   );
      // }
      //
      // setState(() {
      //   _replay = response.text ?? '';
      //   _loading = false;
      // });

    } catch (e) {
      setState(() {
        _error = 'Error: $e';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Plan my evening')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ElevatedButton(
              onPressed: _loading ? null : _plan,
              child: const Text('Plan my evening'),
            ),
            const SizedBox(height: 12),
            if (_loading) const Text('Planning…'),
            if (_error != null) Text(_error!),
            if (_weather != null)
              Card(
                child: ListTile(
                  leading: const Icon(Icons.wb_sunny),
                  title: Text(
                    '${_weather!['location']} — ${_weather!['temperature']}°C',
                  ),
                  subtitle: Text('${_weather!['description']}'),
                ),
              ),
            for (final restaurant in _restaurants)
              Card(
                child: ListTile(
                  leading: const Icon(Icons.restaurant),
                  title: Text('${restaurant['name']}'),
                  subtitle: Text('${restaurant['cuisine']}'),
                  trailing: Text('★ ${restaurant['rating']}'),
                ),
              ),
            const SizedBox(height: 12),
            Expanded(
              child: SingleChildScrollView(child: Text(_replay)),
            ),
          ],
        ),
      ),
    );
  }
}