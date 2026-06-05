import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:spend_wise/screens/expense_screen.dart';
import 'package:spend_wise/screens/todo_screen.dart';
import 'package:spend_wise/screens/dashboard_screen.dart';
import 'package:spend_wise/models/expense.dart';
import 'package:spend_wise/models/todo.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const SpendWiseApp());
}

class SpendWiseApp extends StatefulWidget {
  const SpendWiseApp({super.key});

  @override
  State<SpendWiseApp> createState() => _SpendWiseAppState();
}

class _SpendWiseAppState extends State<SpendWiseApp> {
  ThemeMode _themeMode = ThemeMode.light;

  void _toggleTheme() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    const greenSeed = Color(0xFF2E7D32);
    const darkGreenBg = Color(0xFF0D2310); // Very dark green, not black

    return MaterialApp(
      title: 'SpendWise',
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode,

      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        fontFamily: GoogleFonts.quicksand().fontFamily,
        colorSchemeSeed: greenSeed,
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: const AppBarTheme(
          centerTitle: false,
          backgroundColor: greenSeed,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: Colors.white,
          selectedItemColor: greenSeed,
          unselectedItemColor: Colors.grey,
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: greenSeed,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
          ),
        ),
      ),

      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        fontFamily: GoogleFonts.quicksand().fontFamily,
        colorSchemeSeed: greenSeed,
        scaffoldBackgroundColor: darkGreenBg,
        colorScheme: ColorScheme.fromSeed(
          seedColor: greenSeed,
          brightness: Brightness.dark,
          surface: const Color(0xFF153118),
        ),
        appBarTheme: const AppBarTheme(
          centerTitle: false,
          backgroundColor: Color(0xFF153118),
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: Color(0xFF153118),
          selectedItemColor: Colors.greenAccent,
          unselectedItemColor: Colors.grey,
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: greenSeed,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
          ),
        ),
      ),

      home: SpendWiseHome(
        onThemeToggle: _toggleTheme,
        isDarkMode: _themeMode == ThemeMode.dark,
      ),
    );
  }
}

class SpendWiseHome extends StatefulWidget {
  final VoidCallback onThemeToggle;
  final bool isDarkMode;

  const SpendWiseHome({
    super.key,
    required this.onThemeToggle,
    required this.isDarkMode,
  });

  @override
  State<SpendWiseHome> createState() => _SpendWiseHomeState();
}

class _SpendWiseHomeState extends State<SpendWiseHome> {
  static const String _expensesKey = 'spendwise_expenses';
  static const String _todosKey = 'spendwise_todos';
  int _selectedTab = 0;

  final List<Expense> _expenses = <Expense>[];
  final List<Todo> _todos = <Todo>[];

  @override
  void initState() {
    super.initState();
    _loadSavedData();
  }

  Future<void> _loadSavedData() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    final List<String> savedExpenses = prefs.getStringList(_expensesKey) ?? <String>[];
    final List<String> savedTodos = prefs.getStringList(_todosKey) ?? <String>[];

    final List<Expense> parsedExpenses = savedExpenses.map((String item) {
      final dynamic decoded = jsonDecode(item);
      return Expense.fromJson(decoded is Map<String, dynamic> ? decoded : <String, dynamic>{});
    }).toList();

    final List<Todo> parsedTodos = savedTodos.map((String item) {
      final dynamic decoded = jsonDecode(item);
      return Todo.fromJson(decoded is Map<String, dynamic> ? decoded : <String, dynamic>{});
    }).toList();

    if (!mounted) return;

    setState(() {
      _expenses
        ..clear()
        ..addAll(parsedExpenses)
        ..sort((Expense a, Expense b) => b.date.compareTo(a.date));

      _todos
        ..clear()
        ..addAll(parsedTodos)
        ..sort((Todo a, Todo b) {
          if (a.isDone != b.isDone) {
            return a.isDone ? 1 : -1;
          }
          return b.createdAt.compareTo(a.createdAt);
        });
    });
  }

  Future<void> _saveData() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final List<String> expenseJson = _expenses.map((Expense item) => jsonEncode(item.toJson())).toList();
    final List<String> todoJson = _todos.map((Todo item) => jsonEncode(item.toJson())).toList();
    await prefs.setStringList(_expensesKey, expenseJson);
    await prefs.setStringList(_todosKey, todoJson);
  }

  void _openDashboard() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DashboardScreen(
          expenses: _expenses,
          todos: _todos,
        ),
      ),
    );
  }

  void _addExpense(Expense expense) {
    setState(() {
      _expenses.add(expense);
      _expenses.sort((Expense a, Expense b) => b.date.compareTo(a.date));
    });
    _saveData();
  }

  void _deleteExpense(int index) {
    setState(() {
      _expenses.removeAt(index);
    });
    _saveData();
  }

  void _addTodo(String title) {
    setState(() {
      _todos.add(Todo(title: title, createdAt: DateTime.now()));
    });
    _saveData();
  }

  void _deleteTodo(int index) {
    setState(() {
      _todos.removeAt(index);
    });
    _saveData();
  }

  void _toggleTodo(int index) {
    final bool isNowDone = !_todos[index].isDone;
    setState(() {
      _todos[index].isDone = isNowDone;
    });
    _saveData();

    if (isNowDone) {
      _showCongratulationDialog();
    }
  }

  void _showCongratulationDialog() {
    showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Great Job!',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2E7D32),
                  ),
                ),
                const SizedBox(height: 16),
                ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: Image.network(
                    'https://media.giphy.com/media/v1.Y2lkPTc5MGI3NjExNHJndXhscHJ3Znd6amx6eXo1eXp6eXo1eXp6eXo1eXp6eXo1ZSZlcD12MV9pbnRlcm5hbF9naWZfYnlfaWQmY3Q9Zw/3o7abKhOpuMcmLjdcI/giphy.gif',
                    height: 150,
                    width: 150,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => const Icon(
                      Icons.stars,
                      size: 100,
                      color: Colors.amber,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Task Completed Successfully!',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 18),
                ),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Awesome!'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<String> titles = <String>['Expenses', 'Todo List'];

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            titles[_selectedTab],
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          actions: [
            IconButton(
              onPressed: widget.onThemeToggle,
              icon: Icon(
                widget.isDarkMode ? Icons.nightlight_round : Icons.wb_sunny_outlined,
              ),
              tooltip: 'Toggle Theme',
            ),
            IconButton(
              onPressed: _openDashboard,
              icon: const Icon(Icons.dashboard_outlined),
              tooltip: 'Open dashboard',
            ),
          ],
        ),
        body: _selectedTab == 0
            ? ExpenseScreen(
                expenses: _expenses,
                onAddExpense: _addExpense,
                onDeleteExpense: _deleteExpense,
              )
            : TodoScreen(
                todos: _todos,
                onAddTodo: _addTodo,
                onToggleTodo: _toggleTodo,
                onDeleteTodo: _deleteTodo,
              ),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _selectedTab,
          onTap: (int index) {
            setState(() {
              _selectedTab = index;
            });
          },
          items: const <BottomNavigationBarItem>[
            BottomNavigationBarItem(
              icon: Icon(Icons.account_balance_wallet_outlined),
              label: 'Expenses',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.checklist_outlined),
              label: 'Todo',
            ),
          ],
        ),
      ),
    );
  }
}
