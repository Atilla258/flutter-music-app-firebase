import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:ui';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:musicapp/auth_screen.dart';
import 'package:musicapp/firebase_options.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_core/firebase_core.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(debugShowCheckedModeBanner: false, home: AuthScreen());
  }
}

/// --- STATE MODEL ---
class PlayerState {
  final bool isPlaying;
  final double sureKontrol;

  PlayerState({required this.isPlaying, required this.sureKontrol});

  PlayerState copyWith({bool? isPlaying, double? sureKontrol}) {
    return PlayerState(
      isPlaying: isPlaying ?? this.isPlaying,
      sureKontrol: sureKontrol ?? this.sureKontrol,
    );
  }
}

/// --- CUBIT ---
class PlayerCubit extends Cubit<PlayerState> {
  Timer? _timer;

  PlayerCubit() : super(PlayerState(isPlaying: false, sureKontrol: 0)) {
    _loadData();
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    final savedValue = prefs.getDouble('sureControl') ?? 0;
    emit(state.copyWith(sureKontrol: savedValue));
  }

  Future<void> _saveData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('sureControl', state.sureKontrol);
  }

  void togglePlay() {
    if (state.isPlaying) {
      _stopTimer();
      emit(state.copyWith(isPlaying: false));
    } else {
      _startTimer();
      emit(state.copyWith(isPlaying: true));
    }
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (state.sureKontrol < 10) {
        final newValue = state.sureKontrol + 1;
        emit(state.copyWith(sureKontrol: newValue));
        _saveData();
      } else {
        _stopTimer();
        emit(state.copyWith(isPlaying: false));
      }
    });
  }

  void _stopTimer() {
    _timer?.cancel();
  }

  void updateSure(double value) {
    emit(state.copyWith(sureKontrol: value));
    _saveData();
  }

  @override
  Future<void> close() {
    _stopTimer();
    return super.close();
  }
}

/// --- UI ---
class ModernMusic extends StatelessWidget {
  const ModernMusic({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PlayerCubit(),
      child: Scaffold(
        body: Stack(
          children: [
            Image.asset(
              'assets/cat.jpg',
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
            ),
            ClipRRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
                child: Container(color: Colors.black.withOpacity(0.3)),
              ),
            ),
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(30),

                    // child: Lottie.asset(
                    //   'assets/character.json',
                    //   width: 200,
                    //   height: 200,
                    //   fit: BoxFit.cover,
                    //   //reverse: true,
                    //   repeat: true,

                    //   animate: true,
                    // ),
                    child: SizedBox(
                      height: 200,
                      width: 250,
                      child: Image.asset('assets/cat.jpg', fit: BoxFit.cover),
                    ),
                  ),
                  const SizedBox(height: 5),
                  textTitle('StarBoy', Colors.white, 24, 1),
                  textTitle('The Weekend daft the boy', Colors.white70, 16, 2),
                  SizedBox(
                    width: 400,
                    height: 60,
                    child: BlocBuilder<PlayerCubit, PlayerState>(
                      builder: (context, state) {
                        return Stack(
                          children: [
                            SliderTheme(
                              data: SliderTheme.of(context).copyWith(
                                trackHeight: 4,
                                thumbShape: const RoundSliderThumbShape(
                                  enabledThumbRadius: 6,
                                ),
                                activeTrackColor: Colors.blueAccent.withOpacity(
                                  0.7,
                                ),
                                inactiveTrackColor: Colors.white24,
                              ),
                              child: Slider(
                                value: state.sureKontrol,
                                max: 10,
                                onChanged: (v) {
                                  context.read<PlayerCubit>().updateSure(v);
                                },
                              ),
                            ),
                            Positioned(
                              right: 10,
                              bottom: 2,
                              child: Text(
                                '${state.sureKontrol.toInt()} : 10',
                                style: const TextStyle(color: Colors.white),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      buttonMusic(
                        const Icon(Icons.skip_previous),
                        Colors.white.withOpacity(0.2),
                        () {
                          ScaffoldMessenger.of(context)
                            ..hideCurrentSnackBar()
                            ..showSnackBar(
                              const SnackBar(content: Text('əvvəlki...')),
                            );
                        },
                      ),
                      const SizedBox(width: 10),
                      BlocBuilder<PlayerCubit, PlayerState>(
                        builder: (context, state) {
                          return IconButton(
                            style: IconButton.styleFrom(
                              backgroundColor: Colors.white.withOpacity(0.2),
                              iconSize: 32.0,
                            ),
                            onPressed: () {
                              context.read<PlayerCubit>().togglePlay();
                            },
                            icon: Icon(
                              state.isPlaying ? Icons.pause : Icons.play_arrow,
                              color: Colors.white,
                            ),
                          );
                        },
                      ),
                      const SizedBox(width: 10),
                      buttonMusic(
                        const Icon(Icons.skip_next),
                        Colors.white.withOpacity(0.2),
                        () {
                          ScaffoldMessenger.of(context)
                            ..hideCurrentSnackBar()
                            ..showSnackBar(
                              const SnackBar(content: Text('Sonraki...')),
                            );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Positioned(
              top: 40, // Yukarıdan biraz boşluk
              right: 20, // Sağ köşeye yasla
              child: IconButton(
                style: IconButton.styleFrom(
                  backgroundColor: Colors.black.withOpacity(
                    0.3,
                  ), // Yarı saydam siyah arka plan
                ),
                icon: const Icon(Icons.logout, color: Colors.white, size: 28),
                onPressed: () async {
                  // 1. Firebase'den çıkış yap
                  await FirebaseAuth.instance.signOut();

                  // 2. Kullanıcıyı tekrar Giriş Ekranına (AuthScreen) gönder
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => const AuthScreen()),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconButton buttonMusic(Icon icon, Color colors, VoidCallback onPressed) {
    return IconButton(
      style: IconButton.styleFrom(backgroundColor: colors),
      onPressed: onPressed,
      icon: icon,
      color: Colors.white,
      iconSize: 32.0,
    );
  }

  Text textTitle(
    String title,
    Color color,
    double fontSize,
    double letterSpacingtitle,
  ) {
    return Text(
      title,
      style: GoogleFonts.lakkiReddy(
        fontSize: fontSize,
        color: color,
        letterSpacing: letterSpacingtitle,
        shadows: const [
          Shadow(color: Colors.blueAccent, offset: Offset(0.2, 0.2)),
        ],
      ),
    );
  }
}
