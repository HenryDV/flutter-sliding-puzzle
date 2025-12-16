import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  ThemeMode _themeMode = ThemeMode.dark; // empezamos en oscuro

  void _toggleTheme() {
    setState(() {
      _themeMode =
          _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Contador de personas',
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode, // usa el modo actual
      theme: ThemeData(
        brightness: Brightness.light,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: MyHomePage(
        title: 'Contador de personas',
        onToggleTheme: _toggleTheme,
        isDarkMode: _themeMode == ThemeMode.dark,
      ),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({
    super.key,
    required this.title,
    required this.onToggleTheme,
    required this.isDarkMode,
  });

  final String title;
  final VoidCallback onToggleTheme;
  final bool isDarkMode;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  int _peopleCount = 0;
  int? _maxCapacity; // aquí guardaremos el límite elegido por el usuario

  final TextEditingController _maxController = TextEditingController();

  void _addPerson() {
    if (_maxCapacity != null && _peopleCount >= _maxCapacity!) {
      _showMaxAlert(); // mostramos alerta y no sumamos
      return;
    }

    setState(() {
      _peopleCount++;
    });
  }

  void _removePerson() {
    setState(() {
      if (_peopleCount > 0) {
        _peopleCount--;
      }
    });
  }

  void _resetPerson() {
    setState(() {
      _peopleCount = 0;
    });
  }

  void _showMaxAlert() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Capacidad máxima'),
          content: Text(
            _maxCapacity != null
                ? 'Has alcanzado la capacidad máxima de $_maxCapacity personas.'
                : 'Has alcanzado la capacidad máxima.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue,
        centerTitle: true,
        title: Text(widget.title),
        actions: [
          IconButton(
            icon: Icon(
              widget.isDarkMode ? Icons.dark_mode : Icons.light_mode,
            ),
            onPressed: widget.onToggleTheme,
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32.0),
              child: TextField(
                controller: _maxController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Capacidad máxima',
                  hintText: 'Ej: 20',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: () {
                final text = _maxController.text;
                final value = int.tryParse(text);

                if (value != null && value > 0) {
                  setState(() {
                    _maxCapacity = value;
                  });

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Límite guardado: $value personas')),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Ingresa un número válido')),
                  );
                }
              },
              child: const Text('Guardar límite'),
            ),
            const SizedBox(height: 24),
            const Text(
              'Personas dentro del local:',
            ),
            Text(
              '$_peopleCount',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: _addPerson,
                  child: const Text('+1'),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  onPressed: _removePerson,
                  child: const Text('-1'),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  onPressed: _resetPerson,
                  child: const Text('Reset'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _maxController.dispose();
    super.dispose();
  }
}
