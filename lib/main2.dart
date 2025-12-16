import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math';

void main() {
  runApp(const SnakeGame());
}

class SnakeGame extends StatelessWidget {
  const SnakeGame({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Snake Game',
      theme: ThemeData(
        primarySwatch: Colors.green,
        brightness: Brightness.dark,
      ),
      home: const GameScreen(),
    );
  }
}

class GameScreen extends StatefulWidget {
  const GameScreen({Key? key}) : super(key: key);

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  static const int gridSize = 20;
  static const int initialSpeed = 300;

  List<Offset> snake = [const Offset(10, 10)];
  Offset food = const Offset(5, 5);
  Direction direction = Direction.right;
  Direction nextDirection = Direction.right;
  bool isPlaying = false;
  int score = 0;
  Timer? gameTimer;

  @override
  void initState() {
    super.initState();
    generateFood();
  }

  @override
  void dispose() {
    gameTimer?.cancel();
    super.dispose();
  }

  void startGame() {
    snake = [const Offset(10, 10)];
    direction = Direction.right;
    nextDirection = Direction.right;
    score = 0;
    isPlaying = true;
    generateFood();

    gameTimer?.cancel();
    gameTimer = Timer.periodic(Duration(milliseconds: initialSpeed), (timer) {
      setState(() {
        moveSnake();
      });
    });
  }

  void generateFood() {
    final random = Random();
    Offset newFood;

    do {
      newFood = Offset(
        random.nextInt(gridSize).toDouble(),
        random.nextInt(gridSize).toDouble(),
      );
    } while (snake.contains(newFood));

    food = newFood;
  }

  void moveSnake() {
    if (!isPlaying) return;

    direction = nextDirection;

    final head = snake.first;
    Offset newHead;

    switch (direction) {
      case Direction.up:
        newHead = Offset(head.dx, head.dy - 1);
        break;
      case Direction.down:
        newHead = Offset(head.dx, head.dy + 1);
        break;
      case Direction.left:
        newHead = Offset(head.dx - 1, head.dy);
        break;
      case Direction.right:
        newHead = Offset(head.dx + 1, head.dy);
        break;
    }

    // Verificar colisión con paredes
    if (newHead.dx < 0 ||
        newHead.dx >= gridSize ||
        newHead.dy < 0 ||
        newHead.dy >= gridSize) {
      gameOver();
      return;
    }
// Verificar colisión consigo mismo
    if (snake.contains(newHead)) {
      gameOver();
      return;
    }
    snake.insert(0, newHead);
// Verificar si comió la comida
    if (newHead == food) {
      score += 10;
      generateFood();
    } else {
      snake.removeLast();
    }
  }

  void gameOver() {
    gameTimer?.cancel();
    isPlaying = false;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('¡Game Over!'),
        content: Text('Tu puntuación: $score'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              startGame();
            },
            child: const Text('Jugar de nuevo'),
          ),
        ],
      ),
    );
  }

  void changeDirection(Direction newDirection) {
// Evitar que la serpiente se mueva en dirección opuesta
    if (direction == Direction.up && newDirection == Direction.down) return;
    if (direction == Direction.down && newDirection == Direction.up) return;
    if (direction == Direction.left && newDirection == Direction.right) return;
    if (direction == Direction.right && newDirection == Direction.left) return;
    nextDirection = newDirection;
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final cellSize = size.width / gridSize;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Snake Game'),
        centerTitle: true,
        backgroundColor: Colors.green[900],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              'Puntuación: $score',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          Expanded(
            child: Center(
              child: AspectRatio(
                aspectRatio: 1,
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.green, width: 2),
                    color: Colors.grey[900],
                  ),
                  child: GestureDetector(
                    onVerticalDragUpdate: (details) {
                      if (details.delta.dy > 0) {
                        changeDirection(Direction.down);
                      } else if (details.delta.dy < 0) {
                        changeDirection(Direction.up);
                      }
                    },
                    onHorizontalDragUpdate: (details) {
                      if (details.delta.dx > 0) {
                        changeDirection(Direction.right);
                      } else if (details.delta.dx < 0) {
                        changeDirection(Direction.left);
                      }
                    },
                    child: Stack(
                      children: [
// Dibujar la serpiente
                        ...snake.asMap().entries.map((entry) {
                          final index = entry.key;
                          final segment = entry.value;
                          return Positioned(
                            left: segment.dx * cellSize,
                            top: segment.dy * cellSize,
                            child: Container(
                              width: cellSize,
                              height: cellSize,
                              decoration: BoxDecoration(
                                color: index == 0
                                    ? Colors.green[400]
                                    : Colors.green[700],
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          );
                        }).toList(),
// Dibujar la comida
                        Positioned(
                          left: food.dx * cellSize,
                          top: food.dy * cellSize,
                          child: Container(
                            width: cellSize,
                            height: cellSize,
                            decoration: BoxDecoration(
                              color: Colors.red,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (!isPlaying)
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: ElevatedButton(
                onPressed: startGame,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 50,
                    vertical: 15,
                  ),
                ),
                child: const Text(
                  'INICIAR JUEGO',
                  style: TextStyle(fontSize: 18),
                ),
              ),
            ),
// Controles
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                IconButton(
                  onPressed: () => changeDirection(Direction.up),
                  icon: const Icon(Icons.arrow_upward, size: 40),
                  color: Colors.green,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      onPressed: () => changeDirection(Direction.left),
                      icon: const Icon(Icons.arrow_back, size: 40),
                      color: Colors.green,
                    ),
                    const SizedBox(width: 80),
                    IconButton(
                      onPressed: () => changeDirection(Direction.right),
                      icon: const Icon(Icons.arrow_forward, size: 40),
                      color: Colors.green,
                    ),
                  ],
                ),
                IconButton(
                  onPressed: () => changeDirection(Direction.down),
                  icon: const Icon(Icons.arrow_downward, size: 40),
                  color: Colors.green,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

enum Direction { up, down, left, right }
