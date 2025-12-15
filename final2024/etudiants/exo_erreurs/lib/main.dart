import 'package:dio/dio.dart';
import 'package:exo_erreurs/transfer.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const MyHomePage(title: 'Division'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final TextEditingController dividendeController = TextEditingController();
  final TextEditingController diviseurController = TextEditingController();
  Result result = Result(resultat: 0);

  Future<void> effectuerDivision() async {
    final dividende = dividendeController.text.trim();
    final diviseur = diviseurController.text.trim();

    if (dividende.isEmpty || diviseur.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Veuillez entrer deux nombres.")),
      );
      return;
    }

    try {
      final response = await Dio().get(
        'https://examen-final-a24.azurewebsites.net/Exam2024/Division/$dividende/$diviseur',
        options: Options(
          validateStatus: (_) => true,
        ),
      );

      if (response.statusCode == 200) {
        result = Result.fromJson(response.data);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Résultat : ${result.resultat}')),
        );
      } else if (response.data != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur du serveur : ${response.data}'),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Impossible de communiquer avec le serveur. Vérifiez votre connexion.",
          ),
        ),
      );
    }
  }

    @override
    Widget build(BuildContext context) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.title)),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                TextField(
                  controller: dividendeController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: "Dividende",
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: diviseurController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: "Diviseur",
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: effectuerDivision,
                  child: const Text("Diviser"),
                ),
              ],
            ),
          ),
        ),
      );
    }
  }