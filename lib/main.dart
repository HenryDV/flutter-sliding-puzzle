import 'dart:math';
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sliding Puzzle',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.blue,
      ),
      home: const MainMenuPage(),
    );
  }
}

// ================== MENÚ PRINCIPAL ==================

class MainMenuPage extends StatefulWidget {
  const MainMenuPage({super.key});

  @override
  State<MainMenuPage> createState() => _MainMenuPageState();
}

class _MainMenuPageState extends State<MainMenuPage> {
  // 3x3 = fácil, 4x4 = normal, 5x5 = difícil
  int _selectedSize = 4;

  String _difficultyLabel(int size) {
    switch (size) {
      case 3:
        return 'Fácil (3x3)';
      case 4:
        return 'Normal (4x4)';
      case 5:
        return 'Difícil (5x5)';
      default:
        return '$size x $size';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sliding Puzzle'),
        centerTitle: true,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Dificultad',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[700],
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: DropdownButtonHideUnderline(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.blue.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(
                        color: Colors.blue.withOpacity(0.5),
                      ),
                    ),
                    child: DropdownButton<int>(
                      value: _selectedSize,
                      isExpanded: true,
                      alignment: Alignment.center,
                      icon: const Icon(Icons.arrow_drop_down),
                      items: [3, 4, 5].map((size) {
                        return DropdownMenuItem(
                          value: size,
                          child: Center(
                            child: Text(
                              _difficultyLabel(size),
                              style: const TextStyle(fontSize: 16),
                            ),
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value == null) return;
                        setState(() {
                          _selectedSize = value;
                        });
                      },
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                  ),
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            SlidingPuzzlePage(boardSize: _selectedSize),
                      ),
                    );
                  },
                  child: const Text(
                    'Empezar juego',
                    style: TextStyle(fontSize: 18),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ================== PÁGINA DEL PUZZLE ==================

class SlidingPuzzlePage extends StatefulWidget {
  final int boardSize;

  const SlidingPuzzlePage({super.key, required this.boardSize});

  @override
  State<SlidingPuzzlePage> createState() => _SlidingPuzzlePageState();
}

class _SlidingPuzzlePageState extends State<SlidingPuzzlePage>
    with SingleTickerProviderStateMixin {
  // 0 será el espacio vacío
  late List<int> _tiles;

  // Última ficha que se movió
  int? _lastMovedTile;

  // Controlador de animación para el "encoger y crecer"
  late AnimationController _scaleController;
  late Animation<double> _scaleBase;

  int get boardSize => widget.boardSize;

  @override
  void initState() {
    super.initState();

    _scaleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    _scaleBase = CurvedAnimation(
      parent: _scaleController,
      curve: Curves.easeInOutBack,
    );

    _resetBoard();
  }

  @override
  void dispose() {
    _scaleController.dispose();
    super.dispose();
  }

  void _resetBoard() {
    _tiles = List.generate(
      boardSize * boardSize,
      (i) => i == boardSize * boardSize - 1 ? 0 : i + 1,
    );
    _lastMovedTile = null;
    _shuffleInPlace();
    setState(() {});
  }

  void _shuffleInPlace() {
    final rand = Random();
    int emptyIndex = _tiles.indexOf(0);

    for (int i = 0; i < 1000; i++) {
      final neighbors = _getAdjacentIndices(emptyIndex);
      final swapWith = neighbors[rand.nextInt(neighbors.length)];
      _swap(emptyIndex, swapWith);
      emptyIndex = swapWith;
    }
  }

  List<int> _getAdjacentIndices(int index) {
    final row = index ~/ boardSize;
    final col = index % boardSize;
    final List<int> result = [];

    if (row > 0) result.add((row - 1) * boardSize + col);
    if (row < boardSize - 1) result.add((row + 1) * boardSize + col);
    if (col > 0) result.add(row * boardSize + (col - 1));
    if (col < boardSize - 1) result.add(row * boardSize + (col + 1));

    return result;
  }

  void _swap(int i, int j) {
    final temp = _tiles[i];
    _tiles[i] = _tiles[j];
    _tiles[j] = temp;
  }

  void _onTileTap(int tileValue) {
    if (tileValue == 0) return;

    final index = _tiles.indexOf(tileValue);
    final emptyIndex = _tiles.indexOf(0);
    final neighbors = _getAdjacentIndices(emptyIndex);

    if (!neighbors.contains(index)) return;

    setState(() {
      _lastMovedTile = tileValue;
      _swap(index, emptyIndex);
    });

    // Reinicia SIEMPRE la animación de escala para esa ficha
    _scaleController.forward(from: 0.0);

    if (_isSolved()) {
      _showWinDialog();
    }
  }

  bool _isSolved() {
    for (int i = 0; i < _tiles.length - 1; i++) {
      if (_tiles[i] != i + 1) return false;
    }
    return _tiles.last == 0;
  }

  void _goToMainMenu() {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  void _showWinDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('¡Felicidades!'),
        content: const Text('Has resuelto el rompecabezas 🎉'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _resetBoard();
            },
            child: const Text('Jugar de nuevo'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _goToMainMenu();
            },
            child: const Text('Volver al menú principal'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final boardSizePx =
        size.width < size.height ? size.width * 0.9 : size.height * 0.7;
    final tileSize = boardSizePx / boardSize;

    return Scaffold(
      appBar: AppBar(
        title: Text('Puzzle ${boardSize}x$boardSize'),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Menú principal',
            icon: const Icon(Icons.home),
            onPressed: _goToMainMenu,
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: boardSizePx,
              height: boardSizePx,
              child: Stack(
                children: [
                  // 👇 ahora iteramos por VALOR, no por índice
                  for (final value in _tiles)
                    _buildAnimatedTile(value, tileSize),
                ],
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _resetBoard,
              child: const Text('Reiniciar'),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: _goToMainMenu,
              child: const Text('Volver al menú principal'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnimatedTile(int value, double tileSize) {
    final isEmpty = value == 0;

    // Posición actual de ESTA ficha (por su valor)
    final index = _tiles.indexOf(value);
    final row = index ~/ boardSize;
    final col = index % boardSize;

    final tileWidget = Padding(
      padding: const EdgeInsets.all(4.0),
      child: GestureDetector(
        onTap: () => _onTileTap(value),
        child: Container(
          decoration: BoxDecoration(
            color: isEmpty ? Colors.grey[300] : Colors.blue[400],
            borderRadius: BorderRadius.circular(8),
            boxShadow: isEmpty
                ? null
                : [
                    BoxShadow(
                      blurRadius: 6,
                      offset: const Offset(2, 3),
                      color: Colors.black.withOpacity(0.25),
                    ),
                  ],
          ),
          child: Center(
            child: isEmpty
                ? const SizedBox.shrink()
                : Text(
                    '$value',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
          ),
        ),
      ),
    );

    // Animación de escala solo para la última ficha movida
    Widget child = tileWidget;
    if (!isEmpty && value == _lastMovedTile) {
      final scaleAnim = Tween<double>(begin: 0.7, end: 1.0).animate(_scaleBase);
      child = ScaleTransition(
        scale: scaleAnim,
        child: tileWidget,
      );
    }

    return AnimatedPositioned(
      key: ValueKey(value),
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOutExpo,
      left: col * tileSize,
      top: row * tileSize,
      width: tileSize,
      height: tileSize,
      child: child,
    );
  }
}
