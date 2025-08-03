import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:telephony/telephony.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:async';

void main() {
  runApp(const RapidResponseApp());
}

class RapidResponseApp extends StatelessWidget {
  const RapidResponseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Rapid Response App',
      theme: ThemeData(
        primaryColor: Colors.blueGrey[900],
        scaffoldBackgroundColor: Colors.blueGrey[900],
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: Colors.white, fontSize: 16),
          bodyMedium: TextStyle(color: Colors.white70, fontSize: 18),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.redAccent,
            foregroundColor: Colors.white,
            textStyle: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold),
            elevation: 8,
          ),
        ),
      ),
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  bool _isLoggedIn = false;
  String? _phoneNumber;

  // База данных зарегистрированных пользователей
  static final List<String> _registeredUsers = [];

  Future<void> _checkLoginStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final phone = prefs.getString('phone_number');
    if (phone != null) {
      setState(() {
        _isLoggedIn = true;
        _phoneNumber = phone;
      });
    }
  }

  Future<void> _login(String phone) async {
    if (_registeredUsers.contains(phone)) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('phone_number', phone);
      setState(() {
        _isLoggedIn = true;
        _phoneNumber = phone;
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Номер не зарегистрирован')),
      );
    }
  }

  Future<void> _register(String phone) async {
    if (!_registeredUsers.contains(phone)) {
      _registeredUsers.add(phone);
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('phone_number', phone);
    setState(() {
      _isLoggedIn = true;
      _phoneNumber = phone;
    });
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('phone_number');
    setState(() {
      _isLoggedIn = false;
      _phoneNumber = null;
    });
  }

  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  @override
  Widget build(BuildContext context) {
    return _isLoggedIn
        ? HomePage(phoneNumber: _phoneNumber!, onLogout: _logout)
        : LoginPage(onLogin: _login, onRegister: _register);
  }
}

class LoginPage extends StatefulWidget {
  final Function(String) onLogin;
  final Function(String) onRegister;

  const LoginPage({super.key, required this.onLogin, required this.onRegister});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _phoneController = TextEditingController();
  bool _isLoginMode = true;

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isLoginMode ? 'Вход' : 'Регистрация',
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.blueGrey[800],
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(height: MediaQuery.of(context).size.height * 0.1),
              TextField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: 'Номер телефона',
                  labelStyle: const TextStyle(color: Colors.white70),
                  enabledBorder: OutlineInputBorder(
                    borderSide: const BorderSide(color: Colors.white70),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: const BorderSide(color: Colors.redAccent),
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  final phone = _phoneController.text.trim();
                  if (phone.isNotEmpty) {
                    if (_isLoginMode) {
                      widget.onLogin(phone);
                    } else {
                      widget.onRegister(phone);
                    }
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Введите номер телефона')),
                    );
                  }
                },
                child: Text(_isLoginMode ? 'Войти' : 'Зарегистрироваться'),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () {
                  setState(() {
                    _isLoginMode = !_isLoginMode;
                  });
                },
                child: Text(
                  _isLoginMode ? 'Нет аккаунта? Зарегистрируйтесь' : 'Уже есть аккаунт? Войдите',
                  style: const TextStyle(color: Colors.white70),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class HomePage extends StatelessWidget {
  final String phoneNumber;
  final VoidCallback onLogout;

  const HomePage({super.key, required this.phoneNumber, required this.onLogout});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Тревожная кнопка',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.blueGrey[800],
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.person, color: Colors.white),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ProfilePage(
                    phoneNumber: phoneNumber,
                    onLogout: onLogout,
                  ),
                ),
              );
            },
            tooltip: 'Личный кабинет',
          ),
        ],
      ),
      body: ResponseBody(),
    );
  }
}

class ProfilePage extends StatelessWidget {
  final String phoneNumber;
  final VoidCallback onLogout;

  const ProfilePage({super.key, required this.phoneNumber, required this.onLogout});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Личный кабинет',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.blueGrey[800],
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Номер телефона: $phoneNumber',
              style: const TextStyle(color: Colors.white, fontSize: 18),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                onLogout();
                Navigator.pop(context);
              },
              child: const Text('Выйти из аккаунта'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ResponseBody extends StatefulWidget {
  const ResponseBody({super.key});

  @override
  State<ResponseBody> createState() => _ResponseBodyState();
}

class _ResponseBodyState extends State<ResponseBody> {
  final Telephony telephony = Telephony.instance;
  String responseMessage = '';
  DateTime? lastResponseTime;
  final int responseCooldown = 120; // 2 минуты в секундах
  final List<String> allowedNumbers = ['+1234567890', '+0987654321'];

  @override
  void initState() {
    super.initState();
    _requestPermissions();
    _listenForSms();
  }

  Future<void> _requestPermissions() async {
    bool? smsPermission = await telephony.requestSmsPermissions;
    bool? locationPermission = await Geolocator.requestPermission() == LocationPermission.always ||
        await Geolocator.requestPermission() == LocationPermission.whileInUse;

    if (!smsPermission! || !locationPermission) {
      setState(() {
        responseMessage = 'Ошибка: не предоставлены разрешения';
      });
    }
  }

  void _listenForSms() {
    telephony.listenIncomingSms(
      onNewMessage: (SmsMessage message) {
        if (message.body?.toUpperCase() == 'REQUEST COORDINATES' &&
            allowedNumbers.contains(message.address)) {
          _handleCoordinateRequest(message.address!);
        }
      },
      listenInBackground: true,
    );
  }

  Future<void> _handleCoordinateRequest(String sender) async {
    if (lastResponseTime != null &&
        DateTime.now().difference(lastResponseTime!).inSeconds < responseCooldown) {
      setState(() {
        responseMessage = 'Ошибка: запрос слишком частый (интервал 2 минуты)';
      });
      return;
    }

    lastResponseTime = DateTime.now();
    Position? position;
    int accuracy = 1;

    try {
      position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 30),
      ).timeout(const Duration(seconds: 30));
    } catch (e) {
      position = await Geolocator.getLastKnownPosition();
      accuracy = 0;
    }

    if (position != null) {
      String response = '''
LAT = ${position.latitude}
LON = ${position.longitude}
TIME = ${DateTime.now().millisecondsSinceEpoch}
acc = $accuracy
''';
      await telephony.sendSms(to: sender, message: response);
      setState(() {
        responseMessage = response.trim();
      });
    } else {
      setState(() {
        responseMessage = 'Ошибка: координаты недоступны';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blueGrey[800],
                borderRadius: BorderRadius.circular(12),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 8,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Text(
                responseMessage.isEmpty
                    ? 'Ожидание запроса...'
                    : responseMessage,
                style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                      fontFamily: 'monospace',
                      height: 1.5,
                    ),
                textAlign: TextAlign.center,
              ),
            ),
            SizedBox(height: screenSize.height * 0.05),
            Column(
              children: [
                ElevatedButton(
                  onPressed: () => _handleCoordinateRequest('+1234567890'),
                  style: ElevatedButton.styleFrom(
                    minimumSize: Size(screenSize.width * 0.4, screenSize.width * 0.4),
                    shape: const CircleBorder(),
                    padding: const EdgeInsets.all(20),
                  ),
                  child: const Text('!'),
                ),
                const SizedBox(height: 16),
                Text(
                  'Отправить координаты',
                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}