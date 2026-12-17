import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:seminarski_aplikacija/izvodi.dart';
import 'package:seminarski_aplikacija/pdf_izgled.dart';
import 'package:seminarski_aplikacija/register.dart';

void main() {
  runApp(const Pozdrav());
}

class Pozdrav extends StatelessWidget {
  const Pozdrav({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Financijski izvodi',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0B0B0B),
        colorScheme: ThemeData.dark().colorScheme.copyWith(
          primary: const Color(0xFF2463EB),
          secondary: const Color(0xFF2463EB),
        ),
      ),
      home: Builder(
        builder: (context) => Login(
          onLoginSuccess: (userId) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => PocetnaStranica(userId: userId),
              ),
            );
          },
        ),
      ),
    );
  }
}

class Login extends StatefulWidget {
  final void Function(int userId) onLoginSuccess;

  const Login({
    super.key,
    required this.onLoginSuccess,
  });

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  static const Color plava = Color(0xFF2463EB);
  static const Color plavaPolje = Color(0xFF60A5FA);
  static const Color pozadina = Color(0xFF0B0B0B);
  static const String _loginUrl =
      'http://10.0.2.2/seminarski_aplikacija/login.php';

  final TextEditingController _korisnikController = TextEditingController();
  final TextEditingController _lozinkaController = TextEditingController();

  bool _sakrijLozinku = true;
  bool _ucitavanje = false;

  @override
  void dispose() {
    _korisnikController.dispose();
    _lozinkaController.dispose();
    super.dispose();
  }

  void _prikaziPoruku(String poruka, {bool greska = true}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(poruka),
        backgroundColor: greska ? Colors.red.shade700 : plava,
      ),
    );
  }

  Future<void> _prijaviSe() async {
    final identifikator = _korisnikController.text.trim();
    final lozinka = _lozinkaController.text;

    if (identifikator.isEmpty || lozinka.isEmpty) {
      _prikaziPoruku('Upiši korisničko ime ili mail i lozinku.');
      return;
    }

    setState(() => _ucitavanje = true);

    try {
      final response = await http
          .post(
            Uri.parse(_loginUrl),
            headers: {
              'Content-Type': 'application/json; charset=UTF-8',
              'Accept': 'application/json',
            },
            body: jsonEncode({
              'username': identifikator,
              'email': identifikator,
              'login': identifikator,
              'password': lozinka,
            }),
          )
          .timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode != 200 || data['status'] != 'success') {
        throw Exception(
          data['message'] ?? 'Neispravno korisničko ime, mail ili lozinka.',
        );
      }

      final rawUserId = data['user_id'] ?? data['id'] ?? 1;
      final userId = rawUserId is int
          ? rawUserId
          : int.tryParse(rawUserId.toString()) ?? 1;

      if (!mounted) return;
      widget.onLoginSuccess(userId);
    } catch (e) {
      _prikaziPoruku(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) {
        setState(() => _ucitavanje = false);
      }
    }
  }

  Future<void> _otvoriRegistraciju() async {
    final rezultat = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => const RegisterScreen(),
      ),
    );

    if (rezultat == true && mounted) {
      _prikaziPoruku(
        'Registracija je uspješna. Sada se možeš prijaviti.',
        greska: false,
      );
    }
  }

  InputDecoration _plavoPoljeDekoracija({
    required String hint,
    required IconData prefixIcon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        color: Colors.black,
        fontWeight: FontWeight.w500,
      ),
      filled: true,
      fillColor: plavaPolje,
      prefixIcon: Icon(prefixIcon, color: Colors.black),
      suffixIcon: suffixIcon,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Colors.white, width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pozadina,
      appBar: AppBar(
        backgroundColor: plava,
        foregroundColor: Colors.white,
        centerTitle: true,
        title: const Text(
          'Prijava',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
              
                const SizedBox(height: 26),
                TextField(
                  controller: _korisnikController,
                  textInputAction: TextInputAction.next,
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                  cursorColor: Colors.black,
                  decoration: _plavoPoljeDekoracija(
                    hint: 'Korisničko ime ili mail',
                    prefixIcon: Icons.person_outline,
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _lozinkaController,
                  obscureText: _sakrijLozinku,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _ucitavanje ? null : _prijaviSe(),
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                  cursorColor: Colors.black,
                  decoration: _plavoPoljeDekoracija(
                    hint: 'Lozinka',
                    prefixIcon: Icons.lock_outline,
                    suffixIcon: IconButton(
                      icon: Icon(
                        _sakrijLozinku
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        color: Colors.black,
                      ),
                      onPressed: () {
                        setState(() {
                          _sakrijLozinku = !_sakrijLozinku;
                        });
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 60,
                  child: ElevatedButton(
                    onPressed: _ucitavanje ? null : _prijaviSe,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: plava,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: _ucitavanje
                        ? const SizedBox(
                            height: 24,
                            width: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.4,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'Prijavi se',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: _ucitavanje ? null : _otvoriRegistraciju,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: plava,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'Registriraj se',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class PocetnaStranica extends StatefulWidget {
  final int userId;

  const PocetnaStranica({
    super.key,
    this.userId = 1,
  });

  @override
  State<PocetnaStranica> createState() => _PocetnaStranicaState();
}

class _PocetnaStranicaState extends State<PocetnaStranica> {
  static const Color plava = Color(0xFF2463EB);
  static const Color pozadina = Color(0xFF0B0B0B);
  static const Color kartica = Color(0xFF111827);
  static const String _baseUrl = 'http://10.0.2.2/seminarski_aplikacija';

  int _selectedIndex = 0; // 0 = Početna, 1 = Postavke
  bool _velikaSlova = false;

  bool _ucitavanje = true;
  int _ukupnoIzvoda = 0;
  double _uplate = 0;
  double _isplate = 0;

  @override
  void initState() {
    super.initState();
    _dohvatiPodatkePocetne();
  }

  Future<void> _dohvatiPodatkePocetne() async {
    setState(() {
      _ucitavanje = true;
    });

    try {
      final uri = Uri.parse('$_baseUrl/pocetna.php?user_id=${widget.userId}');
      final response = await http.get(uri);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        if (data['status'] == 'success' && mounted) {
          setState(() {
            _ukupnoIzvoda = (data['ukupno_izvoda'] ?? 0) as int;
            _uplate = ((data['uplate'] ?? 0) as num).toDouble();
            _isplate = ((data['isplate'] ?? 0) as num).toDouble();
          });
        }
      }
    } catch (_) {
    } finally {
      if (mounted) {
        setState(() {
          _ucitavanje = false;
        });
      }
    }
  }

  String _fmt(String tekst) {
    return _velikaSlova ? tekst.toUpperCase() : tekst;
  }

  String _formatEur(double iznos) {
    final jeCijeli = (iznos - iznos.truncateToDouble()).abs() < 0.001;
    final tekst = jeCijeli ? iznos.round().toString() : iznos.toStringAsFixed(2);
    return '$tekst €';
  }

  Future<void> _otvoriUcitajIzvod() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const UploadScreen(),
      ),
    );

    if (mounted) {
      _dohvatiPodatkePocetne();
    }
  }

  void _otvoriMojeIzvode() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MojiIzvodiStranica(
          userId: widget.userId,
          velikaSlova: _velikaSlova,
        ),
      ),
    );
  }

  Widget _izraditiKarticu({
    required String naslov,
    required String vrijednost,
    required IconData ikona,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: kartica,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: plava.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                ikona,
                color: plava,
                size: 24,
              ),
              const SizedBox(width: 10),
              Text(
                _fmt(naslov),
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            _fmt(vrijednost),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _graditiPocetnu() {
    if (_ucitavanje) {
      return const Center(
        child: CircularProgressIndicator(color: plava),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 12),
          Text(
            _fmt('Dobro došli!'),
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 24),
          _izraditiKarticu(
            naslov: 'Ukupno izvoda',
            vrijednost: '$_ukupnoIzvoda',
            ikona: Icons.description_outlined,
          ),
          const SizedBox(height: 16),
          _izraditiKarticu(
            naslov: 'Uplate',
            vrijednost: _formatEur(_uplate),
            ikona: Icons.trending_up,
          ),
          const SizedBox(height: 16),
          _izraditiKarticu(
            naslov: 'Isplate',
            vrijednost: _formatEur(_isplate),
            ikona: Icons.trending_down,
          ),
        ],
      ),
    );
  }

  Widget _graditiPostavke() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 12),
          Text(
            _fmt('Postavke'),
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              color: kartica,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: plava.withValues(alpha: 0.35)),
            ),
            child: SwitchListTile(
              activeThumbColor: Colors.white,
              activeTrackColor: plava,
              title: Text(
                _fmt('Ispisi u velikim slovima'),
                style: const TextStyle(color: Colors.white, fontSize: 16),
              ),
              value: _velikaSlova,
              onChanged: (value) {
                setState(() {
                  _velikaSlova = value;
                });
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _izbornikGumb({
    required IconData ikona,
    required String tekst,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: SizedBox(
        width: double.infinity,
        height: 58,
        child: ElevatedButton.icon(
          onPressed: onTap,
          icon: Icon(ikona, color: Colors.white, size: 22),
          label: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              _fmt(tekst),
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: plava,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Builder(
      builder: (scaffoldContext) {
        return Scaffold(
          backgroundColor: pozadina,
          appBar: AppBar(
            backgroundColor: plava,
            foregroundColor: Colors.white,
            centerTitle: true,
            title: Text(
              _fmt(_selectedIndex == 0 ? 'Početna' : 'Postavke'),
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 21,
              ),
            ),
          ),
          drawer: Drawer(
            backgroundColor: kartica,
            child: SafeArea(
              child: Column(
                children: [
                  const SizedBox(height: 24),
                  Text(
                    _fmt('Izbornik'),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 18),
                  _izbornikGumb(
                    ikona: Icons.home,
                    tekst: 'Početna',
                    onTap: () {
                      setState(() {
                        _selectedIndex = 0;
                      });
                      Navigator.pop(scaffoldContext);
                    },
                  ),
                  _izbornikGumb(
                    ikona: Icons.upload_file,
                    tekst: 'Učitaj izvod',
                    onTap: () {
                      Navigator.pop(scaffoldContext);
                      _otvoriUcitajIzvod();
                    },
                  ),
                  _izbornikGumb(
                    ikona: Icons.history,
                    tekst: 'Moji izvodi',
                    onTap: () {
                      Navigator.pop(scaffoldContext);
                      _otvoriMojeIzvode();
                    },
                  ),
                  _izbornikGumb(
                    ikona: Icons.settings,
                    tekst: 'Postavke',
                    onTap: () {
                      setState(() {
                        _selectedIndex = 1;
                      });
                      Navigator.pop(scaffoldContext);
                    },
                  ),
                  const Spacer(),
                  const Divider(color: Colors.white24),
                  _izbornikGumb(
                    ikona: Icons.logout,
                    tekst: 'Odjava',
                    onTap: () {
                      final navigator = Navigator.of(scaffoldContext);
                      navigator.pushAndRemoveUntil(
                        MaterialPageRoute(
                          builder: (context) => Login(
                            onLoginSuccess: (userId) {
                              navigator.pushReplacement(
                                MaterialPageRoute(
                                  builder: (context) =>
                                      PocetnaStranica(userId: userId),
                                ),
                              );
                            },
                          ),
                        ),
                        (route) => false,
                      );
                    },
                  ),
                  const SizedBox(height: 14),
                ],
              ),
            ),
          ),
          body: SafeArea(
            child: _selectedIndex == 0
                ? _graditiPocetnu()
                : _graditiPostavke(),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _ukupnoIzvoda = 0;
    _uplate = 0;
    _isplate = 0;
    super.dispose();
  }
}
