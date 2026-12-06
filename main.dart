



import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

void main() {
  runApp(const EnglishMusicAcademyApp());
}

const Color ink = Color(0xFF111326);
const Color panel = Color(0xFF20233D);
const Color violet = Color(0xFF8D82FF);
const Color mint = Color(0xFF83D9B2);

// FRASES DA LIÇÃO

class LessonPhrase {
  final String english;
  final String portuguese;

  const LessonPhrase(this.english, this.portuguese);
}

const List<LessonPhrase> phrases = [
  LessonPhrase('Hello!', 'Olá!'),
  LessonPhrase('How are you?', 'Como estás?'),
  LessonPhrase('My name is John.', 'O meu nome é John.'),
  LessonPhrase('I am learning English.', 'Estou a aprender inglês.'),
  LessonPhrase('Thank you very much.', 'Muito obrigado.'),
];

// ESTADO DA CONVERSAÇÃO

class DialogueData {
  final String english;
  final String portuguese;
  final String expected;
  final String recognized;
  final String message;
  final bool listening;
  final bool automatic;

  const DialogueData({
    this.english = 'Hello! What is your name?',
    this.portuguese = 'Olá! Como te chamas?',
    this.expected = 'My name is John',
    this.recognized = '',
    this.message = 'Prepara-te para conversar!',
    this.listening = false,
    this.automatic = false,
  });

  DialogueData copyWith({
    String? english,
    String? portuguese,
    String? expected,
    String? recognized,
    String? message,
    bool? listening,
    bool? automatic,
  }) {
    return DialogueData(
      english: english ?? this.english,
      portuguese: portuguese ?? this.portuguese,
      expected: expected ?? this.expected,
      recognized: recognized ?? this.recognized,
      message: message ?? this.message,
      listening: listening ?? this.listening,
      automatic: automatic ?? this.automatic,
    );
  }
}

// APLICAÇÃO

class EnglishMusicAcademyApp extends StatelessWidget {
  const EnglishMusicAcademyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'English Music Academy',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: ink,
        colorScheme: ColorScheme.fromSeed(
          seedColor: violet,
          brightness: Brightness.dark,
        ),
        fontFamily: 'Roboto',
      ),
      home: const AcademyScreen(),
    );
  }
}

class AcademyScreen extends StatefulWidget {
  const AcademyScreen({super.key});

  @override
  State<AcademyScreen> createState() => _AcademyScreenState();
}

class _AcademyScreenState extends State<AcademyScreen> {
  final FlutterTts tts = FlutterTts();
  final stt.SpeechToText speech = stt.SpeechToText();

  final ValueNotifier<DialogueData> dialogueData =
      ValueNotifier(const DialogueData());

  int selectedTab = 0;
  int attempts = 0;
  int correctAnswers = 0;
  int approximateAnswers = 0;

  bool ttsReady = false;
  bool speechReady = false;
  bool listening = false;
  bool dialogueAuto = false;
  bool processingFinal = false;

  bool manualHoldActive = false;
  String manualHoldTarget = '';

  String recognizedText = '';
  String speechMessage = 'Prepara-te para falar em inglês!';

  @override
  void initState() {
    super.initState();
    initializeTts();
    initializeSpeech();
  }

  // ATUALIZA A PÁGINA DE CONVERSAÇÃO

  void updateDialogue({
    String? english,
    String? portuguese,
    String? expected,
    String? recognized,
    String? message,
    bool? automatic,
  }) {
    dialogueData.value = dialogueData.value.copyWith(
      english: english,
      portuguese: portuguese,
      expected: expected,
      recognized: recognized,
      message: message,
      listening: listening,
      automatic: automatic,
    );
  }

  // VOZ AMERICANA

  Future<void> initializeTts() async {
    try {
      await tts.setLanguage('en-US');
      await tts.setSpeechRate(0.43);
      await tts.setPitch(1.0);
      await tts.awaitSpeakCompletion(true);

      final dynamic availableVoices = await tts.getVoices;

      bool americanVoiceSelected = false;

      if (availableVoices is List) {
        for (final voice in availableVoices) {
          if (voice is! Map) continue;

          final locale = (voice['locale'] ?? '')
              .toString()
              .replaceAll('_', '-')
              .toLowerCase();

          if (locale == 'en-us' || locale.startsWith('en-us-')) {
            final name = (voice['name'] ?? '').toString();

            if (name.isNotEmpty) {
              await tts.setVoice({
                'name': name,
                'locale': voice['locale'].toString(),
              });

              americanVoiceSelected = true;
              debugPrint('Voz americana selecionada: $name');
              break;
            }
          }
        }
      }

      debugPrint(
        americanVoiceSelected
            ? 'Voz americana preparada.'
            : 'Voz en-US configurada como alternativa.',
      );

      if (mounted) {
        setState(() {
          ttsReady = true;
        });
      }
    } catch (e) {
      debugPrint('Erro TTS: $e');
    }
  }

  Future<void> speak(String text) async {
    if (!ttsReady) {
      if (mounted) {
        setState(() {
          speechMessage = 'A voz ainda está a preparar-se.';
        });
      }
      return;
    }

    try {
      await speech.stop();
      await tts.stop();
      await tts.setLanguage('en-US');
      await tts.speak(text);
    } catch (e) {
      debugPrint('Erro ao reproduzir voz: $e');
    }
  }

  // RECONHECIMENTO DE VOZ

  Future<void> initializeSpeech() async {
    try {
      final available = await speech.initialize(
        onStatus: (status) {
          if (!mounted) return;

          setState(() {
            listening = status == 'listening';
          });

          updateDialogue();
        },
        onError: (error) {
          debugPrint('Erro de reconhecimento: ${error.errorMsg}');

          if (!mounted) return;

          setState(() {
            listening = false;
            processingFinal = false;
            speechMessage =
                'Não foi possível reconhecer a voz. Tenta novamente.';
          });

          updateDialogue(message: speechMessage);
        },
      );

      if (!mounted) return;

      setState(() {
        speechReady = available;

        if (!available) {
          speechMessage =
              'Reconhecimento de voz indisponível neste dispositivo.';
        }
      });
    } catch (e) {
      debugPrint('Erro ao iniciar microfone: $e');
    }
  }

  String normalize(String value) {
    return value
        .toLowerCase()
        .replaceAll(RegExp(r'[^\w\s]'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  // DISTÂNCIA ENTRE DUAS SEQUÊNCIAS DE PALAVRAS

  int wordDistance(List<String> first, List<String> second) {
    final matrix = List.generate(
      first.length + 1,
      (_) => List<int>.filled(second.length + 1, 0),
    );

    for (int i = 0; i <= first.length; i++) {
      matrix[i][0] = i;
    }

    for (int j = 0; j <= second.length; j++) {
      matrix[0][j] = j;
    }

    for (int i = 1; i <= first.length; i++) {
      for (int j = 1; j <= second.length; j++) {
        final cost = first[i - 1] == second[j - 1] ? 0 : 1;

        final deletion = matrix[i - 1][j] + 1;
        final insertion = matrix[i][j - 1] + 1;
        final substitution = matrix[i - 1][j - 1] + cost;

        matrix[i][j] = [
          deletion,
          insertion,
          substitution,
        ].reduce((a, b) => a < b ? a : b);
      }
    }

    return matrix[first.length][second.length];
  }

  // CALCULA A SEMELHANÇA ENTRE A RESPOSTA E A FRASE ESPERADA

  double calculateSimilarity(String answer, String target) {
    final spoken = normalize(answer).split(' ');
    final expected = normalize(target).split(' ');

    if (spoken.isEmpty || spoken.first.isEmpty) return 0;

    final distance = wordDistance(spoken, expected);

    final longest = spoken.length > expected.length
        ? spoken.length
        : expected.length;

    if (longest == 0) return 0;

    return 1 - (distance / longest);
  }

  // IDENTIFICA AS PALAVRAS QUE FALTAM

  String missingWords(String answer, String target) {
    final spokenWords = normalize(answer).split(' ');
    final expectedWords = normalize(target).split(' ');

    final missing = expectedWords
        .where((word) => !spokenWords.contains(word))
        .toSet()
        .toList();

    if (missing.isEmpty) {
      return 'A resposta está muito próxima da frase esperada.';
    }

    return 'Palavras a praticar: ${missing.join(', ')}.';
  }

  // CARREGAR PARA FALAR

  Future<void> startManualHold(String target) async {
    if (manualHoldActive || listening) return;

    if (!speechReady) {
      await initializeSpeech();
    }

    if (!speechReady || !mounted) {
      if (mounted) {
        setState(() {
          speechMessage =
              'Permite o acesso ao microfone nas definições do Android.';
        });
      }
      return;
    }

    await speech.stop();

    dialogueAuto = false;
    manualHoldActive = true;
    manualHoldTarget = target;
    processingFinal = false;

    if (mounted) {
      setState(() {
        recognizedText = '';
        listening = true;
        speechMessage = 'A ouvir... Continua a falar!';
      });
    }

    updateDialogue(
      recognized: '',
      message: speechMessage,
      automatic: false,
    );

    try {
      await speech.listen(
        localeId: 'en_US',
        listenFor: const Duration(minutes: 1),
        pauseFor: const Duration(seconds: 5),
        partialResults: true,
        cancelOnError: true,
        listenMode: stt.ListenMode.dictation,
        onResult: (result) {
          if (!mounted) return;

          setState(() {
            recognizedText = result.recognizedWords;
          });

          updateDialogue(
            recognized: recognizedText,
          );
        },
      );
    } catch (e) {
      debugPrint('Erro no microfone: $e');

      manualHoldActive = false;

      if (mounted) {
        setState(() {
          listening = false;
          speechMessage = 'Erro ao iniciar o microfone.';
        });

        updateDialogue(message: speechMessage);
      }
    }
  }

  // SOLTAR O BOTÃO E AVALIAR

  Future<void> endManualHold() async {
    if (!manualHoldActive) return;

    manualHoldActive = false;

    final target = manualHoldTarget;

    await speech.stop();

    await Future.delayed(
      const Duration(milliseconds: 700),
    );

    if (!mounted) return;

    final answer = recognizedText;

    setState(() {
      listening = false;
    });

    if (answer.trim().isEmpty) {
      setState(() {
        speechMessage =
            'Não foi detetada nenhuma resposta. Tenta novamente!';
      });

      updateDialogue(message: speechMessage);
      return;
    }

    await processFinalAnswer(
      answer,
      target,
      false,
    );
  }

  // ESCUTA AUTOMÁTICA

  Future<void> listenAndEvaluate(
    String target, {
    bool autoContinue = false,
  }) async {
    if (manualHoldActive) return;

    if (!speechReady) {
      await initializeSpeech();
    }

    if (!speechReady) {
      if (mounted) {
        setState(() {
          speechMessage =
              'Permite o acesso ao microfone nas definições do Android.';
        });
      }

      updateDialogue(message: speechMessage);
      return;
    }

    if (listening) {
      await speech.stop();

      if (mounted) {
        setState(() {
          listening = false;
        });
      }

      updateDialogue();
      return;
    }

    if (!autoContinue) {
      dialogueAuto = false;
      updateDialogue(automatic: false);
    }

    processingFinal = false;

    if (mounted) {
      setState(() {
        recognizedText = '';
        speechMessage = 'Estou a ouvir... Fala agora!';
        listening = true;
      });
    }

    updateDialogue(
      recognized: '',
      message: speechMessage,
      automatic: dialogueAuto,
    );

    try {
      await speech.listen(
        localeId: 'en_US',
        listenFor: const Duration(seconds: 30),
        pauseFor: const Duration(seconds: 3),
        partialResults: true,
        cancelOnError: true,
        listenMode: stt.ListenMode.dictation,
        onResult: (result) async {
          if (!mounted) return;

          setState(() {
            recognizedText = result.recognizedWords;
          });

          updateDialogue(
            recognized: recognizedText,
          );

          if (result.finalResult && !processingFinal) {
            processingFinal = true;

            await processFinalAnswer(
              result.recognizedWords,
              target,
              autoContinue,
            );
          }
        },
      );
    } catch (e) {
      debugPrint('Erro ao iniciar escuta: $e');

      if (mounted) {
        setState(() {
          listening = false;
          speechMessage = 'Erro ao iniciar o microfone.';
        });
      }

      updateDialogue(message: speechMessage);
    }
  }

  // AVALIAÇÃO DA RESPOSTA

  Future<void> processFinalAnswer(
    String answer,
    String target,
    bool autoContinue,
  ) async {
    final similarity = calculateSimilarity(answer, target);

    // 85% OU MAIS: MUITO BEM
    final correct = similarity >= 0.85;

    // ENTRE 45% E 84%: QUASE
    final approximate = similarity >= 0.45 && similarity < 0.85;

    String resultMessage;

    if (correct) {
      resultMessage = 'MUITO BEM! Resposta reconhecida.';
    } else if (approximate) {
      resultMessage =
          'QUASE! ${missingWords(answer, target)} Tenta novamente.';
    } else {
      resultMessage =
          'VAMOS REPETIR! Ouve a frase e tenta dizê-la novamente.';
    }

    if (mounted) {
      setState(() {
        attempts++;

        if (correct) {
          correctAnswers++;
          speechMessage = resultMessage;
        } else if (approximate) {
          approximateAnswers++;
          speechMessage = resultMessage;
        } else {
          speechMessage = resultMessage;
        }

        listening = false;
      });
    }

    updateDialogue(
      recognized: answer,
      message: speechMessage,
    );

    if (autoContinue && dialogueAuto && mounted) {
      await continueDialogue(target, correct);
    }

    processingFinal = false;
  }

  // PROFESSOR RESPONDE E FAZ A PRÓXIMA PERGUNTA

  Future<void> continueDialogue(
    String previousTarget,
    bool correct,
  ) async {
    String nextEnglish;
    String nextPortuguese;
    String nextExpected;
    String teacherResponse;

    if (!correct) {
      teacherResponse = 'That is okay. Let us try again.';
      nextEnglish = dialogueData.value.english;
      nextPortuguese = dialogueData.value.portuguese;
      nextExpected = previousTarget;
    } else if (previousTarget == 'My name is John') {
      teacherResponse = 'Nice to meet you! How are you today?';

      nextEnglish = 'How are you today?';
      nextPortuguese = 'Como estás hoje?';
      nextExpected = 'I am fine';
    } else if (previousTarget == 'I am fine') {
      teacherResponse = 'Great! What do you like to do?';

      nextEnglish = 'What do you like to do?';
      nextPortuguese = 'O que gostas de fazer?';
      nextExpected = 'I like music';
    } else if (previousTarget == 'I like music') {
      teacherResponse = 'Wonderful! Do you enjoy learning English?';

      nextEnglish = 'Do you enjoy learning English?';
      nextPortuguese = 'Gostas de aprender inglês?';
      nextExpected = 'Yes I do';
    } else {
      teacherResponse = 'Excellent! You are doing very well.';

      nextEnglish = 'Can you say thank you?';
      nextPortuguese = 'Consegues dizer obrigado?';
      nextExpected = 'Thank you';
    }

    updateDialogue(
      english: nextEnglish,
      portuguese: nextPortuguese,
      expected: nextExpected,
      message: 'O professor está a responder...',
      automatic: true,
    );

    await speak(teacherResponse);

    if (!dialogueAuto || !mounted) return;

    await Future.delayed(
      const Duration(milliseconds: 350),
    );

    if (!dialogueAuto || !mounted) return;

    await listenAndEvaluate(
      nextExpected,
      autoContinue: true,
    );
  }

  // INICIAR CONVERSAÇÃO AUTOMÁTICA

  Future<void> startAutomaticDialogue() async {
    dialogueAuto = true;

    updateDialogue(
      english: 'Hello! What is your name?',
      portuguese: 'Olá! Como te chamas?',
      expected: 'My name is John',
      recognized: '',
      message: 'Vamos conversar! Responde em inglês.',
      automatic: true,
    );

    await listenAndEvaluate(
      'My name is John',
      autoContinue: true,
    );
  }

  // PARAR CONVERSAÇÃO

  Future<void> stopDialogue() async {
    dialogueAuto = false;
    manualHoldActive = false;
    processingFinal = false;

    await speech.stop();
    await tts.stop();

    if (mounted) {
      setState(() {
        listening = false;
        speechMessage = 'Conversação interrompida.';
      });
    }

    updateDialogue(
      message: 'Conversação interrompida.',
      automatic: false,
    );
  }

  void openDialogue() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DialogueScreen(
          onSpeak: speak,
          onListen: listenAndEvaluate,
          onHoldStart: startManualHold,
          onHoldEnd: endManualHold,
          onStartAutomatic: startAutomaticDialogue,
          onStop: stopDialogue,
          data: dialogueData,
        ),
      ),
    );
  }

  @override
  void dispose() {
    dialogueAuto = false;
    manualHoldActive = false;
    tts.stop();
    speech.stop();
    dialogueData.dispose();
    super.dispose();
  }

  // NAVEGAÇÃO PRINCIPAL

  @override
  Widget build(BuildContext context) {
    final screens = [
      HomeScreen(
        onSpeak: speak,
        onPractice: () => setState(() => selectedTab = 1),
        onDialogue: openDialogue,
      ),
      PracticeScreen(
        onSpeak: speak,
        onHoldStart: startManualHold,
        onHoldEnd: endManualHold,
        recognizedText: recognizedText,
        message: speechMessage,
        listening: listening,
      ),
      ProgressScreen(
        attempts: attempts,
        correctAnswers: correctAnswers,
        approximateAnswers: approximateAnswers,
      ),
    ];

    return Scaffold(
      body: SafeArea(
        child: screens[selectedTab],
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: panel,
        indicatorColor: violet.withValues(alpha: 0.25),
        selectedIndex: selectedTab,
        onDestinationSelected: (index) {
          setState(() => selectedTab = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Início',
          ),
          NavigationDestination(
            icon: Icon(Icons.record_voice_over_outlined),
            selectedIcon: Icon(Icons.record_voice_over),
            label: 'Praticar',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart),
            label: 'Progresso',
          ),
        ],
      ),
    );
  }
}

// PÁGINA INICIAL

class HomeScreen extends StatelessWidget {
  final Future<void> Function(String) onSpeak;
  final VoidCallback onPractice;
  final VoidCallback onDialogue;

  const HomeScreen({
    super.key,
    required this.onSpeak,
    required this.onPractice,
    required this.onDialogue,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'ENGLISH MUSIC ACADEMY',
          style: TextStyle(
            color: mint,
            fontSize: 13,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Aprende inglês\nde forma natural!',
          style: TextStyle(
            color: Colors.white,
            fontSize: 30,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Ouve, repete e melhora a tua pronúncia.',
          style: TextStyle(color: Colors.white70),
        ),
        const SizedBox(height: 25),

        Card(
          color: panel,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.music_note, color: mint, size: 32),
                const SizedBox(height: 10),
                const Text(
                  'MOMENTO MUSICAL',
                  style: TextStyle(
                    color: mint,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Hello, hello, how are you?\nI am happy to see you!',
                  style: TextStyle(
                    fontSize: 20,
                    color: Colors.white,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Olá, olá, como estás? Estou feliz por te ver!',
                  style: TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 15),
                OutlinedButton.icon(
                  onPressed: () => onSpeak(
                    'Hello, hello, how are you? I am happy to see you!',
                  ),
                  icon: const Icon(Icons.volume_up),
                  label: const Text('OUVIR A LETRA'),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 14),

        Card(
          color: panel,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.forum, color: violet, size: 32),
                const SizedBox(height: 10),
                const Text(
                  'CONVERSAÇÃO GUIADA',
                  style: TextStyle(
                    color: violet,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Pratica uma conversa em inglês americano, com ajuda e tradução em português.',
                  style: TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 15),
                ElevatedButton.icon(
                  onPressed: onDialogue,
                  icon: const Icon(Icons.chat),
                  label: const Text('ABRIR DIÁLOGO'),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 14),

        Card(
          color: panel,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.school, color: mint, size: 32),
                const SizedBox(height: 10),
                const Text(
                  'LIÇÃO 01',
                  style: TextStyle(
                    color: mint,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'As primeiras expressões em inglês.',
                  style: TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 15),
                ElevatedButton.icon(
                  onPressed: onPractice,
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('COMEÇAR A APRENDER'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// PÁGINA DE PRÁTICA

class PracticeScreen extends StatelessWidget {
  final Future<void> Function(String) onSpeak;
  final Future<void> Function(String) onHoldStart;
  final Future<void> Function() onHoldEnd;

  final String recognizedText;
  final String message;
  final bool listening;

  const PracticeScreen({
    super.key,
    required this.onSpeak,
    required this.onHoldStart,
    required this.onHoldEnd,
    required this.recognizedText,
    required this.message,
    required this.listening,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'LIÇÃO 01',
          style: TextStyle(
            color: mint,
            fontSize: 13,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          'Aprende e pratica',
          style: TextStyle(
            color: Colors.white,
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Ouve cada expressão e depois tenta dizê-la.',
          style: TextStyle(color: Colors.white70),
        ),
        const SizedBox(height: 20),

        ...phrases.map(
          (phrase) => Card(
            color: panel,
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    phrase.english,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    phrase.portuguese,
                    style: const TextStyle(color: mint),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () => onSpeak(phrase.english),
                        icon: const Icon(Icons.volume_up),
                        label: const Text('OUVIR'),
                      ),
                      GestureDetector(
                        onTapDown: (_) {
                          onHoldStart(phrase.english);
                        },
                        onTapUp: (_) {
                          onHoldEnd();
                        },
                        onTapCancel: () {
                          onHoldEnd();
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 13,
                          ),
                          decoration: BoxDecoration(
                            color: listening ? Colors.redAccent : mint,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.mic, color: ink),
                              SizedBox(width: 8),
                              Text(
                                'MANTER PARA FALAR',
                                style: TextStyle(
                                  color: ink,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),

        const SizedBox(height: 10),

        Card(
          color: panel,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'AVALIAÇÃO DA RESPOSTA',
                  style: TextStyle(
                    color: mint,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  message,
                  style: const TextStyle(color: Colors.white70),
                ),
                if (listening)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: LinearProgressIndicator(color: mint),
                  ),
                const SizedBox(height: 8),
                Text(
                  recognizedText.isEmpty
                      ? 'O que disseres aparecerá aqui.'
                      : recognizedText,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// CONVERSAÇÃO GUIADA

class DialogueScreen extends StatelessWidget {
  final Future<void> Function(String) onSpeak;

  final Future<void> Function(
    String, {
    bool autoContinue,
  }) onListen;

  final Future<void> Function(String) onHoldStart;
  final Future<void> Function() onHoldEnd;

  final Future<void> Function() onStartAutomatic;
  final Future<void> Function() onStop;

  final ValueListenable<DialogueData> data;

  const DialogueScreen({
    super.key,
    required this.onSpeak,
    required this.onListen,
    required this.onHoldStart,
    required this.onHoldEnd,
    required this.onStartAutomatic,
    required this.onStop,
    required this.data,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ink,
      appBar: AppBar(
        backgroundColor: ink,
        foregroundColor: Colors.white,
        title: const Text('Conversação guiada'),
      ),
      body: ValueListenableBuilder<DialogueData>(
        valueListenable: data,
        builder: (context, dialogue, child) {
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Icon(
                Icons.record_voice_over,
                color: violet,
                size: 55,
              ),
              const SizedBox(height: 18),

              const Text(
                'VAMOS CONVERSAR!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: mint,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),

              const SizedBox(height: 25),

              Card(
                color: panel,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'PROFESSOR',
                        style: TextStyle(color: violet),
                      ),
                      const SizedBox(height: 12),

                      Text(
                        dialogue.english,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 10),

                      Text(
                        dialogue.portuguese,
                        style: const TextStyle(
                          color: mint,
                          fontSize: 17,
                        ),
                      ),

                      const SizedBox(height: 18),

                      ElevatedButton.icon(
                        onPressed: () => onSpeak(dialogue.english),
                        icon: const Icon(Icons.volume_up),
                        label: const Text('OUVIR PRONÚNCIA'),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 18),

              Card(
                color: panel,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'A TUA RESPOSTA',
                        style: TextStyle(color: mint),
                      ),

                      const SizedBox(height: 10),

                      Text(
                        'Responde em inglês: ${dialogue.expected}.',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                        ),
                      ),

                      const SizedBox(height: 15),

                      if (dialogue.listening)
                        const LinearProgressIndicator(
                          color: mint,
                        ),

                      const SizedBox(height: 12),

                      Text(
                        dialogue.recognized.isEmpty
                            ? 'A tua resposta aparecerá aqui.'
                            : dialogue.recognized,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                        ),
                      ),

                      const SizedBox(height: 12),

                      Text(
                        dialogue.message,
                        style: const TextStyle(color: mint),
                      ),

                      const SizedBox(height: 20),

                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: dialogue.automatic
                              ? onStop
                              : onStartAutomatic,
                          icon: Icon(
                            dialogue.automatic
                                ? Icons.stop_circle
                                : Icons.autorenew,
                          ),
                          label: Text(
                            dialogue.automatic
                                ? 'PARAR CONVERSAÇÃO'
                                : 'INICIAR CONVERSAÇÃO AUTOMÁTICA',
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: dialogue.automatic
                                ? Colors.redAccent
                                : violet,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              vertical: 15,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      GestureDetector(
                        onTapDown: dialogue.automatic
                            ? null
                            : (_) {
                                onHoldStart(dialogue.expected);
                              },
                        onTapUp: (_) {
                          onHoldEnd();
                        },
                        onTapCancel: () {
                          onHoldEnd();
                        },
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            vertical: 17,
                          ),
                          decoration: BoxDecoration(
                            color: dialogue.listening
                                ? Colors.redAccent
                                : violet,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.mic,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 10),
                              Flexible(
                                child: Text(
                                  dialogue.listening
                                      ? 'A OUVIR... SOLTA PARA TERMINAR'
                                      : 'MANTER PRESSIONADO PARA FALAR',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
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

              const SizedBox(height: 15),

              const Card(
                color: panel,
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'COMO FUNCIONA?',
                        style: TextStyle(
                          color: mint,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Mantém o botão pressionado enquanto falas. '
                        'Podes fazer pequenas pausas sem terminar '
                        'a resposta. Quando soltares o botão, o '
                        'microfone para e o professor avalia a tua '
                        'resposta. Na conversação automática, '
                        'o professor continua a fazer perguntas.',
                        style: TextStyle(
                          color: Colors.white70,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

// PROGRESSO

class ProgressScreen extends StatelessWidget {
  final int attempts;
  final int correctAnswers;
  final int approximateAnswers;

  const ProgressScreen({
    super.key,
    required this.attempts,
    required this.correctAnswers,
    required this.approximateAnswers,
  });

  @override
  Widget build(BuildContext context) {
    final percentage = attempts == 0
        ? 0
        : (correctAnswers / attempts * 100).round();

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'O TEU PROGRESSO',
          style: TextStyle(
            color: mint,
            fontSize: 13,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Continua a aprender!',
          style: TextStyle(
            color: Colors.white,
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 25),

        progressCard(
          'Tentativas de pronúncia',
          attempts.toString(),
          Icons.mic,
        ),

        progressCard(
          'Respostas muito bem',
          correctAnswers.toString(),
          Icons.check_circle_outline,
        ),

        progressCard(
          'Respostas aproximadas',
          approximateAnswers.toString(),
          Icons.trending_up,
        ),

        progressCard(
          'Percentagem de acerto',
          '$percentage%',
          Icons.bar_chart,
        ),

        const SizedBox(height: 20),

        const Text(
          'Cada tentativa é um passo para falares inglês com confiança.',
          style: TextStyle(
            color: Colors.white70,
            fontSize: 16,
          ),
        ),
      ],
    );
  }

  Widget progressCard(String title, String value, IconData icon) {
    return Card(
      color: panel,
      margin: const EdgeInsets.only(bottom: 14),
      child: ListTile(
        leading: Icon(icon, color: mint, size: 30),
        title: Text(
          title,
          style: const TextStyle(color: Colors.white70),
        ),
        trailing: Text(
          value,
          style: const TextStyle(
            color: mint,
            fontSize: 23,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

