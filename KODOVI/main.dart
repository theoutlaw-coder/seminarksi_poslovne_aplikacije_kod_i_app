
import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:seminarski_aplikacija/format_datetime.dart';
import 'package:seminarski_aplikacija/todo.dart';
import 'package:seminarski_aplikacija/login.dart';

void main(List<String> args) {
  runApp(const Pozdrav());
}

class Pozdrav extends StatelessWidget {
  const Pozdrav({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Aplikacija seminarski',
      home: Builder(
        builder: (context) => Login(
          onLoginSuccess: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => const PozdravStranica(),
              ),
            );
          },
        ),
      ),
    );
  }
}

class PozdravStranica extends StatefulWidget {
  const PozdravStranica({super.key});

  @override
  State<PozdravStranica> createState() => _PozdravStranicaState();
}

class _PozdravStranicaState extends State<PozdravStranica> {
  late Database _baza;
  List<Todo> _todoLista = [];

  final TextEditingController _naslovController =
      TextEditingController();
  final TextEditingController _opisController =
      TextEditingController();

  bool _uIzmjeni = false;
  Todo? _trenutniTodo;

  int _selectedIndex = 0;
  bool _velikaSlova = false;

  @override
  void initState() {
    super.initState();
    _inicijalizirajBazu();
  }

  Future<void> _inicijalizirajBazu() async {
    _baza = await openDatabase(
      join(await getDatabasesPath(), 'todos_sqlite.db'),
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE todos (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            naslov TEXT,
            opis TEXT,
            vrijemeUnosa TEXT,
            vrijemeZadnjeIzmjene TEXT,
            isDone INTEGER
          )
        ''');
      },
    );

    await _dohvatiTodoListu();
  }

  Future<void> _dohvatiTodoListu() async {
    final List<Map<String, dynamic>> maps =
        await _baza.query('todos');

    setState(() {
      _todoLista = maps.map((map) {
        return Todo(
          id: map['id'],
          naslov: map['naslov'],
          opis: map['opis'],
          vrijemeUnosa: DateTime.parse(map['vrijemeUnosa']),
          vrijemeZadnjeIzmjene:
              DateTime.parse(map['vrijemeZadnjeIzmjene']),
          isDone: map['isDone'] == 1,
        );
      }).toList();
    });
  }

  Future<void> _insertTodo() async {
    String naslov = _naslovController.text.trim();
    String opis = _opisController.text.trim();

    if (_uIzmjeni && _trenutniTodo != null) {
      _trenutniTodo!.naslov = naslov;
      _trenutniTodo!.opis = opis;
      _trenutniTodo!.vrijemeZadnjeIzmjene = DateTime.now();

      await _baza.update(
        'todos',
        _trenutniTodo!.toMap(),
        where: 'id = ?',
        whereArgs: [_trenutniTodo!.id],
      );

      _uIzmjeni = false;
      _trenutniTodo = null;
    } else {
      final todo = Todo(
        id: null,
        naslov: naslov,
        opis: opis,
        vrijemeUnosa: DateTime.now(),
        vrijemeZadnjeIzmjene: DateTime.now(),
        isDone: false,
      );

      await _baza.insert('todos', todo.toMap());
    }

    _naslovController.clear();
    _opisController.clear();
    await _dohvatiTodoListu();
  }

  Future<void> _obrisiTodoPoId(int id) async {
    await _baza.delete(
      'todos',
      where: 'id = ?',
      whereArgs: [id],
    );

    await _dohvatiTodoListu();
  }

  Future<void> _toggleTodoDone(Todo todo) async {
    todo.isDone = !todo.isDone;
    todo.vrijemeZadnjeIzmjene = DateTime.now();

    await _baza.update(
      'todos',
      todo.toMap(),
      where: 'id = ?',
      whereArgs: [todo.id],
    );

    await _dohvatiTodoListu();
  }

  void _urediTodoPoId(Todo todo, BuildContext dialogContext) {
    setState(() {
      _uIzmjeni = true;
      _trenutniTodo = todo;
      _naslovController.text = todo.naslov;
      _opisController.text = todo.opis;
    });

    _otvoriTodoDialog(dialogContext);
  }

  void _otkaziUredjivanje() {
    setState(() {
      _uIzmjeni = false;
      _trenutniTodo = null;
    });

    _naslovController.clear();
    _opisController.clear();
  }

  void _otvoriTodoDialog(BuildContext dialogContext) {
    showDialog(
      context: dialogContext,
      builder: (context) {
        return AlertDialog(
          title: Text(
            _uIzmjeni ? 'Uredi ToDo' : 'Dodaj novi ToDo',
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _naslovController,
                decoration: const InputDecoration(
                  labelText: 'Naslov',
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _opisController,
                decoration: const InputDecoration(
                  labelText: 'Opis',
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  _insertTodo();
                },
                child: const Text('Unesi'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  _otkaziUredjivanje();
                },
                child: const Text('Otkaži'),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _baza.close();
    _naslovController.dispose();
    _opisController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Builder(
      builder: (scaffoldContext) {
        return Scaffold(
          appBar: AppBar(
            title: Text(
              _selectedIndex == 0
                  ? 'Aplikacija za Seminarski'
                  : 'Postavke',
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            backgroundColor: Colors.blue[600],
            centerTitle: true,
          ),
          backgroundColor: Colors.blue[200],
          body: _selectedIndex == 0
              ? Column(
                  children: [
                    Expanded(
                      child: ListView.builder(
                        itemCount: _todoLista.length,
                        itemBuilder: (context, index) {
                          final todo = _todoLista[index];

                          final String naslovPrikaz = _velikaSlova
                              ? todo.naslov.toUpperCase()
                              : todo.naslov;

                          final String opisPrikaz = _velikaSlova
                              ? todo.opis.toUpperCase()
                              : todo.opis;

                          return Slidable(
                            key: ValueKey(todo.id),
                            startActionPane: ActionPane(
                              motion: const ScrollMotion(),
                              children: [
                                SlidableAction(
                                  onPressed: (_) =>
                                      _urediTodoPoId(
                                    todo,
                                    scaffoldContext,
                                  ),
                                  backgroundColor: Colors.blue,
                                  icon: Icons.edit,
                                  label: 'Uredi',
                                ),
                              ],
                            ),
                            endActionPane: ActionPane(
                              motion: const ScrollMotion(),
                              children: [
                                SlidableAction(
                                  onPressed: (_) async {
                                    final oznacenZaBrisanje =
                                        await showDialog<bool>(
                                      context: scaffoldContext,
                                      builder: (context) {
                                        return AlertDialog(
                                          title: const Text('Obriši'),
                                          content: const Text(
                                            'Jeste li sigurni da želite obrisati??',
                                          ),
                                          actions: [
                                            TextButton(
                                              onPressed: () {
                                                Navigator.pop(
                                                  context,
                                                  false,
                                                );
                                              },
                                              child: const Text('Otkaži'),
                                            ),
                                            TextButton(
                                              onPressed: () {
                                                Navigator.pop(
                                                  context,
                                                  true,
                                                );
                                              },
                                              child: const Text('Obriši'),
                                            ),
                                          ],
                                        );
                                      },
                                    );

                                    if (oznacenZaBrisanje == true) {
                                      await _obrisiTodoPoId(todo.id!);
                                    }
                                  },
                                  backgroundColor: Colors.red,
                                  icon: Icons.delete,
                                  label: 'Obriši',
                                ),
                              ],
                            ),
                            child: Card(
                              child: ListTile(
                                title: Text(
                                  naslovPrikaz,
                                  style: TextStyle(
                                    decoration: todo.isDone
                                        ? TextDecoration.lineThrough
                                        : TextDecoration.none,
                                  ),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      opisPrikaz,
                                      style: TextStyle(
                                        color: todo.isDone
                                            ? Colors.grey
                                            : Colors.black,
                                      ),
                                    ),
                                    Text(
                                      'Upisano: ${formatDateTime(todo.vrijemeUnosa)}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                      ),
                                    ),
                                    Text(
                                      'Zadnja izmjena: ${formatDateTime(todo.vrijemeZadnjeIzmjene)}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                                trailing: Checkbox(
                                  value: todo.isDone,
                                  onChanged: (newValue) {
                                    _toggleTodoDone(todo);
                                  },
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                )
              : Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      const Text(
                        'Settings',
                        style: TextStyle(
                          fontSize: 25,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 15),
                      Card(
                        child: SwitchListTile(
                          title: const Text(
                            'Ispisi u velikim slovima',
                          ),
                          value: _velikaSlova,
                          onChanged: (value) {
                            setState(() {
                              _velikaSlova = value;
                            });
                          },
                        ),
                      ),
                      const SizedBox(height: 15),
                    ],
                  ),
                ),
          floatingActionButton: _selectedIndex == 0
              ? FloatingActionButton(
                  onPressed: () =>
                      _otvoriTodoDialog(scaffoldContext),
                  child: _uIzmjeni
                      ? const Icon(Icons.edit)
                      : const Icon(Icons.add),
                )
              : null,
          drawer: Drawer(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Izbornik',
                    style: TextStyle(fontSize: 20),
                  ),
                  ListTile(
                    leading: const Icon(Icons.home),
                    title: const Text('Home'),
                    onTap: () {
                      setState(() {
                        _selectedIndex = 0;
                      });
                      Navigator.pop(scaffoldContext);
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.settings),
                    title: const Text('Postavke'),
                    onTap: () {
                      setState(() {
                        _selectedIndex = 1;
                      });
                      Navigator.pop(scaffoldContext);
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.info),
                    title: const Text('O aplikaciji'),
                    onTap: () {
                      Navigator.pop(scaffoldContext);
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.logout),
                    title: const Text('Odjava'),
                    onTap: () {
                      final navigator = Navigator.of(scaffoldContext);

                      navigator.pushAndRemoveUntil(
                        MaterialPageRoute(
                          builder: (context) => Login(
                            onLoginSuccess: () {
                              navigator.pushReplacement(
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const PozdravStranica(),
                                ),
                              );
                            },
                          ),
                        ),
                        (route) => false,
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: _selectedIndex,
            onTap: (index) {
              setState(() {
                _selectedIndex = index;
              });
            },
            items: const [
              BottomNavigationBarItem(
                label: 'Home',
                icon: Icon(Icons.home),
              ),
              BottomNavigationBarItem(
                label: 'Postavke',
                icon: Icon(Icons.settings),
              ),
            ],
          ),
        );
      },
    );
  }
}
