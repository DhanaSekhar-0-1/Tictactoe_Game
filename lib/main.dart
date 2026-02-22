import 'dart:ffi' hide Size;
import 'dart:io';
import 'package:ffi/ffi.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

// 1. FFI Definitions
typedef NativeCheck = Int32 Function(Pointer<Int32> board);
typedef DartCheck = int Function(Pointer<Int32> board);

// ── Shared Color Palette ──────────────────────────────────────────────────────
class AppColors {
  static const bg1          = Color(0xFF0F0C29);
  static const bg2          = Color(0xFF302B63);
  static const bg3          = Color(0xFF24243E);

  static const xColor       = Color(0xFF00E5FF);   // cyan
  static const oColor       = Color(0xFFFF4081);   // pink
  static const xBorder      = Color(0xFF00B8D4);
  static const oBorder      = Color(0xFFF50057);

  static const accent1      = Color(0xFFFFD740);   // amber
  static const accent2      = Color(0xFF69F0AE);   // green

  static const cardIdle     = Color(0xFF1E1B4B);
  static const cardHover    = Color(0xFF312E81);

  static const textPrimary  = Colors.white;
  static const textSecondary= Color(0xFFB0BEC5);

  static const btnGrad1     = Color(0xFF7C3AED);
  static const btnGrad2     = Color(0xFFEC4899);
}

void main() => runApp(MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.deepPurple,
        fontFamily: 'Roboto',
      ),
      home: GameFlowHandler(),
    ));

// 2. Main Controller
class GameFlowHandler extends StatefulWidget {
  @override
  _GameFlowHandlerState createState() => _GameFlowHandlerState();
}

class _GameFlowHandlerState extends State<GameFlowHandler> {
  String screenState = "loading";
  String playerX = "";
  String playerO = "";

  @override
  void initState() {
    super.initState();
    _startApp();
  }

  void _startApp() async {
    await Future.delayed(Duration(seconds: 3));
    setState(() => screenState = "entry");
  }

  @override
  Widget build(BuildContext context) {
    if (screenState == "loading") return LoadingScreen();
    if (screenState == "entry") return NameEntryScreen(onStart: (x, o) {
      setState(() {
        playerX = x;
        playerO = o;
        screenState = "game";
      });
    });
    return TicTacToePage(nameX: playerX, nameO: playerO);
  }
}

// ── Gradient background helper ────────────────────────────────────────────────
Widget _gradientScaffold({required Widget child, bool safeArea = true}) {
  final body = Container(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        colors: [AppColors.bg1, AppColors.bg2, AppColors.bg3],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
    child: child,
  );
  return Scaffold(
    backgroundColor: Colors.transparent,
    body: safeArea ? SafeArea(child: body) : body,
  );
}

// 3. Loading Screen
class LoadingScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return _gradientScaffold(
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Glowing title
            ShaderMask(
              shaderCallback: (b) => LinearGradient(
                colors: [AppColors.xColor, AppColors.oColor],
              ).createShader(b),
              child: Text(
                "TIC TAC TOE",
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  letterSpacing: 4,
                ),
              ),
            ),
            SizedBox(height: 30),
            Lottie.asset('assets/loading.json', width: 220),
            SizedBox(height: 24),
            Text(
              "Initializing Native Engine...",
              style: TextStyle(
                color: AppColors.accent1,
                fontWeight: FontWeight.bold,
                fontSize: 15,
                letterSpacing: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// 4. Name Entry Screen
class NameEntryScreen extends StatelessWidget {
  final Function(String, String) onStart;
  final TextEditingController xController = TextEditingController();
  final TextEditingController oController = TextEditingController();

  NameEntryScreen({required this.onStart});

  InputDecoration _fieldDecoration(String label, Color accent) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: accent, fontWeight: FontWeight.w600),
      filled: true,
      fillColor: Colors.white.withOpacity(0.07),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: accent.withOpacity(0.6), width: 1.8),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: accent, width: 2.5),
      ),
      prefixIcon: Icon(Icons.person, color: accent),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _gradientScaffold(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Animated-looking title card
              Container(
                padding: EdgeInsets.symmetric(horizontal: 28, vertical: 18),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: LinearGradient(
                    colors: [AppColors.xColor.withOpacity(0.2), AppColors.oColor.withOpacity(0.2)],
                  ),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.2),
                    width: 1.5,
                  ),
                ),
                child: ShaderMask(
                  shaderCallback: (b) => LinearGradient(
                    colors: [AppColors.xColor, AppColors.accent1, AppColors.oColor],
                  ).createShader(b),
                  child: Text(
                    "Tic-Tac-Toe",
                    style: TextStyle(
                      fontSize: 38,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: 2,
                    ),
                  ),
                ),
              ),

              SizedBox(height: 12),
              Text(
                "Enter player names to begin",
                style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
              ),
              SizedBox(height: 40),

              // Player X field
              TextField(
                controller: xController,
                style: TextStyle(color: AppColors.xColor, fontWeight: FontWeight.bold),
                decoration: _fieldDecoration("Player X Name", AppColors.xColor),
              ),
              SizedBox(height: 18),

              // Player O field
              TextField(
                controller: oController,
                style: TextStyle(color: AppColors.oColor, fontWeight: FontWeight.bold),
                decoration: _fieldDecoration("Player O Name", AppColors.oColor),
              ),
              SizedBox(height: 36),

              // Start button
              Container(
                width: double.infinity,
                height: 56,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: LinearGradient(
                    colors: [AppColors.btnGrad1, AppColors.btnGrad2],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.btnGrad2.withOpacity(0.5),
                      blurRadius: 16,
                      offset: Offset(0, 6),
                    ),
                  ],
                ),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: () {
                    if (xController.text.isNotEmpty && oController.text.isNotEmpty) {
                      onStart(xController.text, oController.text);
                    }
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.sports_esports, color: Colors.white),
                      SizedBox(width: 10),
                      Text(
                        "START GAME",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: 2,
                        ),
                      ),
                    ],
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

// 5. The Game Board Screen
class TicTacToePage extends StatefulWidget {
  final String nameX;
  final String nameO;
  TicTacToePage({required this.nameX, required this.nameO});

  @override
  _TicTacToePageState createState() => _TicTacToePageState();
}

class _TicTacToePageState extends State<TicTacToePage> with TickerProviderStateMixin {
  List<int> board = List.filled(9, 0);
  DartCheck? _checkWinner;
  bool _isGameOver = false;
  bool _isXTurn = true;
  List<AnimationController> _cellControllers = [];

  @override
  void initState() {
    super.initState();
    _initNativeApi();
    for (int i = 0; i < 9; i++) {
      _cellControllers.add(AnimationController(
        vsync: this,
        duration: Duration(milliseconds: 300),
      ));
    }
  }

  @override
  void dispose() {
    for (var c in _cellControllers) c.dispose();
    super.dispose();
  }

  void _initNativeApi() {
    try {
      final String libName = "libtictactoe_game_library.so";
      final DynamicLibrary dl = Platform.isAndroid
          ? DynamicLibrary.open(libName)
          : DynamicLibrary.process();
      _checkWinner =
          dl.lookupFunction<NativeCheck, DartCheck>("check_winner");
    } catch (e) {
      debugPrint("FFI Error: $e");
    }
  }

  void _makeMove(int i) {
    if (board[i] != 0 || _isGameOver || _checkWinner == null) return;
    setState(() {
      board[i] = _isXTurn ? 1 : 2;
      _cellControllers[i].forward(from: 0);

      final ptr = calloc<Int32>(9);
      for (int j = 0; j < 9; j++) ptr[j] = board[j];
      int res = _checkWinner!(ptr);
      calloc.free(ptr);

      if (res != 0) {
        _isGameOver = true;
        Future.delayed(Duration(milliseconds: 400), () => _showWinnerDialog(res));
      } else {
        _isXTurn = !_isXTurn;
      }
    });
  }

  void _resetGame() {
    setState(() {
      board = List.filled(9, 0);
      _isGameOver = false;
      _isXTurn = true;
      for (var c in _cellControllers) c.reset();
    });
  }

  void _showWinnerDialog(int res) {
    String winnerName = res == 1 ? widget.nameX : widget.nameO;
    Color winnerColor = res == 1 ? AppColors.xColor : AppColors.oColor;
    String message = res == 3 ? "It's a Draw! 🤝" : "$winnerName Wins! 🎉";

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: EdgeInsets.all(28),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: LinearGradient(
              colors: [AppColors.bg2, AppColors.bg3],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            border: Border.all(color: winnerColor, width: 2),
            boxShadow: [
              BoxShadow(
                color: winnerColor.withOpacity(0.4),
                blurRadius: 20,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "GAME OVER",
                style: TextStyle(
                  color: AppColors.accent1,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 3,
                ),
              ),
              SizedBox(height: 12),
              Text(
                message,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: winnerColor,
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                ),
              ),
              SizedBox(height: 24),
              Container(
                width: double.infinity,
                height: 50,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  gradient: LinearGradient(
                    colors: [AppColors.btnGrad1, AppColors.btnGrad2],
                  ),
                ),
                child: TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                    _resetGame();
                  },
                  child: Text(
                    "PLAY AGAIN",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                      letterSpacing: 2,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlayerChip(String name, String symbol, Color color, bool isActive) {
    return AnimatedContainer(
      duration: Duration(milliseconds: 300),
      padding: EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: isActive ? color.withOpacity(0.15) : Colors.transparent,
        border: Border.all(
          color: isActive ? color : color.withOpacity(0.3),
          width: isActive ? 2 : 1,
        ),
        boxShadow: isActive
            ? [BoxShadow(color: color.withOpacity(0.35), blurRadius: 12)]
            : [],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            symbol,
            style: TextStyle(
              color: color,
              fontSize: 22,
              fontWeight: FontWeight.w900,
            ),
          ),
          SizedBox(width: 8),
          Text(
            name,
            style: TextStyle(
              color: isActive ? Colors.white : AppColors.textSecondary,
              fontSize: 15,
              fontWeight: isActive ? FontWeight.w700 : FontWeight.normal,
            ),
          ),
          if (isActive) ...[
            SizedBox(width: 6),
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color,
                boxShadow: [BoxShadow(color: color, blurRadius: 6)],
              ),
            ),
          ]
        ],
      ),
    );
  }

  Widget _buildCell(int i) {
    int val = board[i];
    Color cellColor = val == 1
        ? AppColors.xColor
        : val == 2
            ? AppColors.oColor
            : Colors.transparent;
    String label = val == 1 ? "X" : (val == 2 ? "O" : "");

    return ScaleTransition(
      scale: Tween<double>(begin: 0.5, end: 1.0).animate(
        CurvedAnimation(parent: _cellControllers[i], curve: Curves.elasticOut),
      ),
      child: GestureDetector(
        onTap: () => _makeMove(i),
        child: AnimatedContainer(
          duration: Duration(milliseconds: 200),
          decoration: BoxDecoration(
            color: val == 0
                ? AppColors.cardIdle
                : (val == 1
                    ? AppColors.xColor.withOpacity(0.1)
                    : AppColors.oColor.withOpacity(0.1)),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: val == 0
                  ? Colors.white.withOpacity(0.1)
                  : cellColor,
              width: val == 0 ? 1.5 : 2.5,
            ),
            boxShadow: val != 0
                ? [
                    BoxShadow(
                      color: cellColor.withOpacity(0.4),
                      blurRadius: 14,
                      spreadRadius: 1,
                    )
                  ]
                : [],
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 52,
                fontWeight: FontWeight.w900,
                color: cellColor,
                shadows: val != 0
                    ? [Shadow(color: cellColor, blurRadius: 12)]
                    : [],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg1,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.bg1, AppColors.bg2, AppColors.bg3],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // ── App Bar ──
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ShaderMask(
                      shaderCallback: (b) => LinearGradient(
                        colors: [AppColors.xColor, AppColors.oColor],
                      ).createShader(b),
                      child: Text(
                        "TIC  TAC  TOE",
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          letterSpacing: 4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 6),

              // ── Player chips ──
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildPlayerChip(widget.nameX, "X", AppColors.xColor, _isXTurn),
                    Text("VS",
                        style: TextStyle(
                            color: AppColors.accent1,
                            fontWeight: FontWeight.w800,
                            fontSize: 16)),
                    _buildPlayerChip(widget.nameO, "O", AppColors.oColor, !_isXTurn),
                  ],
                ),
              ),

              SizedBox(height: 10),

              // ── Turn label ──
              AnimatedContainer(
                duration: Duration(milliseconds: 300),
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                margin: EdgeInsets.symmetric(horizontal: 40),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(30),
                  color: (_isXTurn ? AppColors.xColor : AppColors.oColor)
                      .withOpacity(0.15),
                  border: Border.all(
                    color: (_isXTurn ? AppColors.xColor : AppColors.oColor)
                        .withOpacity(0.5),
                  ),
                ),
                child: Text(
                  _isXTurn
                      ? "🎯 ${widget.nameX}'s Turn"
                      : "🎯 ${widget.nameO}'s Turn",
                  style: TextStyle(
                    color: _isXTurn ? AppColors.xColor : AppColors.oColor,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),

              SizedBox(height: 16),

              // ── Board ──
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: GridView.builder(
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                    padding: EdgeInsets.all(10),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemCount: 9,
                    itemBuilder: (context, i) => _buildCell(i),
                  ),
                ),
              ),

              // ── Reset button ──
              Padding(
                padding: const EdgeInsets.only(bottom: 24, top: 8),
                child: GestureDetector(
                  onTap: _resetGame,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 36, vertical: 14),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(30),
                      gradient: LinearGradient(
                        colors: [
                          Colors.white.withOpacity(0.05),
                          Colors.white.withOpacity(0.1)
                        ],
                      ),
                      border: Border.all(
                          color: Colors.white.withOpacity(0.2), width: 1.5),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.refresh_rounded,
                            color: AppColors.accent2, size: 20),
                        SizedBox(width: 8),
                        Text(
                          "RESET GAME",
                          style: TextStyle(
                            color: AppColors.accent2,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ],
                    ),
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