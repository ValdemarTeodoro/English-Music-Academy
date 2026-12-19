import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const EnglishMusicAcademyApp());
}

const Color ink = Color(0xFF111326);
const Color panel = Color(0xFF20233D);
const Color violet = Color(0xFF8D82FF);
const Color mint = Color(0xFF83D9B2);
const Color warning = Color(0xFFFFC857);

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
    this.expected = '',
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

class GuidedPrompt {
  final String topic;
  final String english;
  final String portuguese;
  final String expected;
  final String response;

  const GuidedPrompt({
    required this.topic,
    required this.english,
    required this.portuguese,
    required this.expected,
    required this.response,
  });
}

const List<GuidedPrompt> easyGuidedPrompts = [
  GuidedPrompt(topic: 'Rotina', english: 'What do you do every morning?', portuguese: 'O que fazes todas as manhãs?', expected: 'I have breakfast', response: 'I see. What do you usually have for breakfast?'),
  GuidedPrompt(topic: 'Comida', english: 'What is your favourite food?', portuguese: 'Qual é a tua comida preferida?', expected: 'I like pizza', response: 'That sounds nice. Do you like cooking?'),
  GuidedPrompt(topic: 'Tempo livre', english: 'What do you do in your free time?', portuguese: 'O que fazes nos teus tempos livres?', expected: 'I listen to music', response: 'Music is a good way to relax. What kind of music do you like?'),
  GuidedPrompt(topic: 'Família', english: 'Do you have any brothers or sisters?', portuguese: 'Tens irmãos?', expected: 'I have one brother', response: 'Tell me a little about your family.'),
  GuidedPrompt(topic: 'Compras', english: 'Do you like shopping?', portuguese: 'Gostas de fazer compras?', expected: 'Yes I do', response: 'What do you usually buy?'),
];

const List<GuidedPrompt> mediumGuidedPrompts = [
  GuidedPrompt(topic: 'Viagens', english: 'Where would you like to travel?', portuguese: 'Para onde gostarias de viajar?', expected: 'I would like to visit London', response: 'What would you like to see there?'),
  GuidedPrompt(topic: 'Restaurante', english: 'What would you like to order at a restaurant?', portuguese: 'O que gostarias de pedir num restaurante?', expected: 'I would like a coffee please', response: 'Would you like anything to eat with that?'),
  GuidedPrompt(topic: 'Trabalho', english: 'What do you do for a living?', portuguese: 'Qual é a tua profissão?', expected: 'I work in an office', response: 'What do you like most about your work?'),
  GuidedPrompt(topic: 'Aprendizagem', english: 'Why are you learning English?', portuguese: 'Porque estás a aprender inglês?', expected: 'I want to speak with more people', response: 'Where would you most like to use English?'),
];

const List<GuidedPrompt> advancedGuidedPrompts = [
  GuidedPrompt(topic: 'Experiências', english: 'Tell me about a memorable trip you have taken.', portuguese: 'Fala-me de uma viagem de que te recordes especialmente.', expected: 'I visited a beautiful city with my family', response: 'What made that experience so memorable?'),
  GuidedPrompt(topic: 'Opiniões', english: 'What do you think makes a good friend?', portuguese: 'O que consideras importante num bom amigo?', expected: 'I think a good friend is honest and kind', response: 'Can you give me an example of that?'),
  GuidedPrompt(topic: 'Planos', english: 'What are you hoping to achieve this year?', portuguese: 'O que esperas alcançar este ano?', expected: 'I am hoping to improve my English', response: 'What steps could help you reach that goal?'),
  GuidedPrompt(topic: 'Tecnologia', english: 'How has technology changed your daily life?', portuguese: 'De que forma a tecnologia mudou o teu dia a dia?', expected: 'Technology makes communication easier', response: 'Do you think these changes are mostly positive?'),
];

class TeacherProfile {
  final String id;
  final String name;
  final String role;
  final String emoji;
  final String description;
  final String personality;
  final bool female;
  final double pitch;

  const TeacherProfile({
    required this.id,
    required this.name,
    required this.role,
    required this.emoji,
    required this.description,
    required this.personality,
    required this.female,
    required this.pitch,
  });
}

const List<TeacherProfile> teacherProfiles = [
  TeacherProfile(
    id: 'emma',
    name: 'Emma',
    role: 'Professora paciente',
    emoji: '👩‍🏫',
    description: 'Ideal para começar do zero. Explica com calma e ajuda a ganhar confiança.',
    personality: 'És a Emma, uma professora paciente, calorosa e muito encorajadora. Usa frases curtas, vocabulário simples e dá tempo ao aluno para pensar. Nunca o envergonhes por errar.',
    female: true,
    pitch: 1.12,
  ),
  TeacherProfile(
    id: 'james',
    name: 'James',
    role: 'Professor motivador',
    emoji: '👨‍🏫',
    description: 'Dinâmico e energético. Incentiva a falar e celebra cada progresso.',
    personality: 'És o James, um professor dinâmico, bem-disposto e motivador. Mantém a conversa animada, propõe pequenos desafios e celebra o esforço do aluno sem exagerar.',
    female: false,
    pitch: 0.96,
  ),
  TeacherProfile(
    id: 'sophie',
    name: 'Sophie',
    role: 'Professora exigente',
    emoji: '👩‍🏫',
    description: 'Dá atenção à gramática, à construção das frases e à pronúncia.',
    personality: 'És a Sophie, uma professora rigorosa mas justa. Corrige cuidadosamente a gramática, a escolha de palavras e a construção das frases. Explica sempre como melhorar, mantendo um tom respeitoso e positivo.',
    female: true,
    pitch: 1.08,
  ),
  TeacherProfile(
    id: 'william',
    name: 'William',
    role: 'Professor conversador',
    emoji: '👨‍🏫',
    description: 'Especialista em diálogos do quotidiano, viagens e situações de trabalho.',
    personality: 'És o William, um professor experiente e descontraído, especializado em conversação prática. Simula situações reais do quotidiano, viagens e trabalho. Faz perguntas naturais e ajuda o aluno a responder com espontaneidade.',
    female: false,
    pitch: 0.92,
  ),
];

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
  int guidedAnswerCount = 0;
  int guidedCorrectCount = 0;
  int guidedPromptIndex = 0;
  bool processingFinal = false;
  bool manualHoldActive = false;
  bool manualHoldIsTraining = false;
  bool manualHoldIsGuidedDialogue = false;
  bool hasEvaluation = false;
  Map<String, dynamic>? lastGuidedAiResult;
  String currentGuidedQuestion = 'Hello! What is your name?';
  String lastGuidedAnswer = '';

  final Map<String, int> exerciseAttemptCounts = {};

  String manualHoldTarget = '';
  String recognizedText = '';
  String speechMessage = 'Prepara-te para falar em inglês!';

  String lastTarget = '';
  List<bool> lastWordMatches = [];

  final Map<String, int> wordErrorCounts = {};
  final Map<String, int> wordCorrectCounts = {};
  final Set<String> masteredWords = {};
  bool progressLoaded = false;

  int totalXp = 0;
  // AVALIAÇÃO INICIAL CEFR
  bool hasCompletedPlacement = false;
  String cefrLevelCode = '';
  String cefrLevelName = '';
  double cefrConfidence = 0.0;
  List<String> cefrStrengths = [];
  List<String> cefrNeedsWork = [];
  String cefrRecommendation = '';
  String cefrNextFocus = '';
  bool placementInProgress = false;
  bool placementSubmitting = false;
  List<Map<String, String>> placementAnswers = [];
  int placementQuestionIndex = 0;
  String placementRecognizedText = '';
  bool placementListening = false;
  bool placementMicSessionActive = false;
  String placementSpeechMessage = '';
  final Set<String> rewardedExercises = {};
  final Set<String> rewardedMasteryBonuses = {};
  final List<String> recentAchievements = [];

  // Vozes disponíveis no dispositivo.
  final List<Map<String, String>> availableVoices = [];

  String selectedTeacher = 'james';

  static const String _teacherStorageKey =
      'english_music_academy_teacher_v1';

  static const String _progressStorageKey =
      'english_music_academy_progress_v1';

  @override
  void initState() {
    super.initState();
    loadProgress();
    initializeTts();
    initializeSpeech();
  }

  // MEMÓRIA DE APRENDIZAGEM

  Future<void> loadProgress() async {
    try {
      final preferences = await SharedPreferences.getInstance();

      selectedTeacher =
          preferences.getString(_teacherStorageKey) ?? 'james';

      if (selectedTeacher == 'Professor') {
        selectedTeacher = 'james';
      }

      if (selectedTeacher == 'Professora') {
        selectedTeacher = 'emma';
      }

      if (!teacherProfiles.any(
        (teacher) => teacher.id == selectedTeacher,
      )) {
        selectedTeacher = 'james';
      }

      final saved = preferences.getString(_progressStorageKey);

      if (saved != null && saved.isNotEmpty) {
        final decoded = jsonDecode(saved);

        if (decoded is Map<String, dynamic>) {
          attempts = (decoded['attempts'] as num?)?.toInt() ?? 0;
          correctAnswers =
              (decoded['correctAnswers'] as num?)?.toInt() ?? 0;
          approximateAnswers =
              (decoded['approximateAnswers'] as num?)?.toInt() ?? 0;
          guidedAnswerCount =
              (decoded['guidedAnswerCount'] as num?)?.toInt() ?? 0;
          guidedCorrectCount =
              (decoded['guidedCorrectCount'] as num?)?.toInt() ?? 0;

          final savedExerciseAttempts =
              decoded['exerciseAttemptCounts'];

          if (savedExerciseAttempts is Map) {
            exerciseAttemptCounts
              ..clear()
              ..addAll(savedExerciseAttempts.map(
                (key, value) => MapEntry(
                  key.toString(),
                  (value as num).toInt(),
                ),
              ));
          }

          final savedErrors = decoded['wordErrorCounts'];

          if (savedErrors is Map) {
            wordErrorCounts
              ..clear()
              ..addAll(savedErrors.map(
                (key, value) => MapEntry(
                  key.toString(),
                  (value as num).toInt(),
                ),
              ));
          }

          final savedCorrect = decoded['wordCorrectCounts'];

          if (savedCorrect is Map) {
            wordCorrectCounts
              ..clear()
              ..addAll(savedCorrect.map(
                (key, value) => MapEntry(
                  key.toString(),
                  (value as num).toInt(),
                ),
              ));
          }

          final savedMastered = decoded['masteredWords'];

          if (savedMastered is List) {
            masteredWords
              ..clear()
              ..addAll(savedMastered.map((word) => word.toString()));
          }

          totalXp = (decoded['totalXp'] as num?)?.toInt() ?? 0;

          // RECUPERAR AVALIAÇÃO CEFR
          hasCompletedPlacement =
              decoded['hasCompletedPlacement'] == true;
          cefrLevelCode = (decoded['cefrLevelCode'] ?? '').toString();
          cefrLevelName = (decoded['cefrLevelName'] ?? '').toString();
          cefrConfidence =
              (decoded['cefrConfidence'] as num?)?.toDouble() ?? 0.0;

          final savedStrengths = decoded['cefrStrengths'];
          if (savedStrengths is List) {
            cefrStrengths =
                savedStrengths.map((item) => item.toString()).toList();
          }

          final savedNeedsWork = decoded['cefrNeedsWork'];
          if (savedNeedsWork is List) {
            cefrNeedsWork =
                savedNeedsWork.map((item) => item.toString()).toList();
          }

          cefrRecommendation =
              (decoded['cefrRecommendation'] ?? '').toString();
          cefrNextFocus = (decoded['cefrNextFocus'] ?? '').toString();
          final savedRewarded = decoded['rewardedExercises'];

          if (savedRewarded is List) {
            rewardedExercises
              ..clear()
              ..addAll(savedRewarded.map((item) => item.toString()));
          }

          final savedBonuses = decoded['rewardedMasteryBonuses'];

          if (savedBonuses is List) {
            rewardedMasteryBonuses
              ..clear()
              ..addAll(savedBonuses.map((item) => item.toString()));
          }

          final savedAchievements = decoded['recentAchievements'];

          if (savedAchievements is List) {
            recentAchievements
              ..clear()
              ..addAll(
                savedAchievements.map((item) => item.toString()).take(10),
              );
          }
        }
      }
    } catch (e) {
      debugPrint('Não foi possível carregar o progresso guardado: $e');
    } finally {
      progressLoaded = true;
      if (mounted) setState(() {});
    }
  }
  Future<void> saveProgress() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final data = <String, dynamic>{
        'attempts': attempts,
        'correctAnswers': correctAnswers,
        'approximateAnswers': approximateAnswers,
        'guidedAnswerCount': guidedAnswerCount,
        'guidedCorrectCount': guidedCorrectCount,
        'exerciseAttemptCounts': exerciseAttemptCounts,
        'wordErrorCounts': wordErrorCounts,
        'wordCorrectCounts': wordCorrectCounts,
        'masteredWords': masteredWords.toList(),
        'totalXp': totalXp,
        // GUARDAR AVALIAÇÃO CEFR
        'hasCompletedPlacement': hasCompletedPlacement,
        'cefrLevelCode': cefrLevelCode,
        'cefrLevelName': cefrLevelName,
        'cefrConfidence': cefrConfidence,
        'cefrStrengths': cefrStrengths,
        'cefrNeedsWork': cefrNeedsWork,
        'cefrRecommendation': cefrRecommendation,
        'cefrNextFocus': cefrNextFocus,
          'rewardedExercises': rewardedExercises.toList(),
        'rewardedMasteryBonuses': rewardedMasteryBonuses.toList(),
        'recentAchievements': recentAchievements,
      };
      await preferences.setString(_progressStorageKey, jsonEncode(data));
    } catch (e) {
      debugPrint('Não foi possível guardar o progresso: $e');
    }
  }

  static const List<String> _levelNames = [
    'Iniciante',
    'Elementar',
    'Intermédio',
    'Avançado',
    'Especialista',
  ];

  int get currentLevel => (totalXp ~/ 100) + 1;

  String get currentLevelName =>
      _levelNames[(currentLevel - 1).clamp(0, _levelNames.length - 1)];

  int get xpIntoCurrentLevel => totalXp % 100;

  int get xpToNextLevel => 100 - xpIntoCurrentLevel;

  int get completedRewardedExercises => rewardedExercises.length;

  int awardExerciseXp(String target, int points, String reason) {
    final key = normalize(target);
    if (key.isEmpty || rewardedExercises.contains(key)) return 0;

    rewardedExercises.add(key);
    totalXp += points;
    _addAchievement('+$points XP · $reason');
    return points;
  }

  int awardMasteryBonus(String word) {
    final key = normalize(word);
    if (key.isEmpty || rewardedMasteryBonuses.contains(key)) return 0;
    rewardedMasteryBonuses.add(key);
    totalXp += 10;
    _addAchievement('+10 XP · Dominaste "$word"');
    return 10;
  }

  void _addAchievement(String message) {
    final timestamp = DateTime.now();
    final time = '${timestamp.day.toString().padLeft(2, '0')}/'
        '${timestamp.month.toString().padLeft(2, '0')}/'
        '${timestamp.year}';
    recentAchievements.insert(0, '$message · $time');
    if (recentAchievements.length > 10) {
      recentAchievements.removeRange(10, recentAchievements.length);
    }
  }

  // LIGAÇÃO SEGURA À IA ATRAVÉS DO GOOGLE APPS SCRIPT.
  // A chave Gemini fica guardada nas Script Properties, nunca na aplicação.
  static const String _guidedAiUrl =
      'https://script.google.com/macros/s/AKfycbw6LhFqv60738rn6S8C6w-wkJtBCbPPn4Xt5f2UOZpxIRvEKGDS9JKsEW0JMJLB4ec/exec';

  String? lastGuidedAiError;

  Future<Map<String, dynamic>?> requestGuidedAi({
    required String question,
    required String answer,
    required String expected,
  }) async {
    HttpClient? client;
    try {
      client = HttpClient()..connectionTimeout = const Duration(seconds: 30);
      final request = await client.postUrl(Uri.parse(_guidedAiUrl));
      // O Google Apps Script devolve normalmente um redirecionamento 302
      // para script.googleusercontent.com. O HttpClient do Dart não segue
      // automaticamente redirecionamentos POST; tratamo-lo explicitamente.
      request.followRedirects = false;
      request.headers.contentType = ContentType.json;
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');
      request.write(jsonEncode({
        'question': question,
        'answer': answer,
        'expected': expected,
        'teacher': activeTeacher.name,
        'personality': activeTeacher.personality,
        'level': guidedAnswerCount < 4
            ? 'iniciante'
            : (guidedAnswerCount < 8 ? 'intermédio' : 'avançado'),
        'history': lastGuidedAnswer,
      }));

      var response = await request.close();
      final isRedirect = response.statusCode == HttpStatus.movedPermanently ||
          response.statusCode == HttpStatus.found ||
          response.statusCode == HttpStatus.seeOther ||
          response.statusCode == HttpStatus.temporaryRedirect ||
          response.statusCode == HttpStatus.permanentRedirect;

      if (isRedirect) {
        final location = response.headers.value(HttpHeaders.locationHeader);
        await response.drain<void>();
        if (location == null || location.isEmpty) {
          throw HttpException('O Google Apps Script redirecionou sem indicar o destino.');
        }
        final redirectedRequest = await client.getUrl(Uri.parse(_guidedAiUrl).resolve(location));
        redirectedRequest.headers.set(HttpHeaders.acceptHeader, 'application/json');
        response = await redirectedRequest.close();
      }

      final body = await response.transform(utf8.decoder).join();
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw HttpException('HTTP ${response.statusCode}: ${body.isEmpty ? 'sem resposta do servidor' : body}');
      }

      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic> && decoded['status'] != 'error') {
        lastGuidedAiError = null;
        return decoded;
      }
      final message = decoded is Map ? decoded['message']?.toString() : null;
      throw HttpException(message?.isNotEmpty == true ? message! : 'O servidor devolveu uma resposta inválida.');
    } catch (e) {
      lastGuidedAiError = e.toString();
      debugPrint('Não foi possível contactar a IA: $e');
    } finally {
      client?.close(force: true);
    }
    return null;
  }

  String? lastPlacementAiError;

  Future<Map<String, dynamic>?> requestPlacementAi({
    required List<Map<String, String>> answers,
  }) async {
    HttpClient? client;

    try {
      client = HttpClient()
        ..connectionTimeout = const Duration(seconds: 30);

      final request = await client.postUrl(Uri.parse(_guidedAiUrl));
      request.followRedirects = false;
      request.headers.contentType = ContentType.json;
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');

      request.write(jsonEncode({
        'action': 'placement',
        'answers': answers,
      }));

      var response = await request.close();

      final isRedirect =
          response.statusCode == HttpStatus.movedPermanently ||
          response.statusCode == HttpStatus.found ||
          response.statusCode == HttpStatus.seeOther ||
          response.statusCode == HttpStatus.temporaryRedirect ||
          response.statusCode == HttpStatus.permanentRedirect;

      if (isRedirect) {
        final location =
            response.headers.value(HttpHeaders.locationHeader);

        await response.drain<void>();

        if (location == null || location.isEmpty) {
          throw HttpException(
            'O Google Apps Script redirecionou sem indicar o destino.',
          );
        }

        final redirectedRequest = await client.getUrl(
          Uri.parse(_guidedAiUrl).resolve(location),
        );

        redirectedRequest.headers.set(
          HttpHeaders.acceptHeader,
          'application/json',
        );

        response = await redirectedRequest.close();
      }

      final body = await response.transform(utf8.decoder).join();

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw HttpException(
          'HTTP ${response.statusCode}: '
          '${body.isEmpty ? 'sem resposta do servidor' : body}',
        );
      }

      final decoded = jsonDecode(body);

      if (decoded is Map<String, dynamic> &&
          decoded['status'] != 'error') {
        lastPlacementAiError = null;
        return decoded;
      }

      final message =
          decoded is Map ? decoded['message']?.toString() : null;

      throw HttpException(
        message?.isNotEmpty == true
            ? message!
            : 'A avaliação devolveu uma resposta inválida.',
      );
    } catch (e) {
      lastPlacementAiError = e.toString();
      debugPrint('Erro na avaliação CEFR: $e');
    } finally {
      client?.close(force: true);
    }

    return null;
  }

  // VALIDA E GUARDA O RESULTADO DA AVALIACAO CEFR
  Future<bool> applyPlacementResult(Map<String, dynamic> result) async {
    const validLevels = {
      'PRE_A1', 'A1', 'A2', 'B1', 'B2', 'C1', 'C2',
    };

    final levelCode = (result['levelCode'] ?? '').toString().trim();
    final levelName = (result['levelName'] ?? '').toString().trim();
    final recommendation =
        (result['recommendation'] ?? '').toString().trim();
    final nextFocus = (result['nextFocus'] ?? '').toString().trim();
    final confidenceValue = result['confidence'];

    if (result['status'] != 'ok' ||
        !validLevels.contains(levelCode) ||
        levelName.isEmpty ||
        recommendation.isEmpty ||
        nextFocus.isEmpty ||
        confidenceValue is! num ||
        !confidenceValue.isFinite ||
        confidenceValue < 0 ||
        confidenceValue > 1) {
      lastPlacementAiError = 'A Gemini devolveu uma avaliação incompleta ou inválida.';
      return false;
    }

    List<String> readList(dynamic value) {
      if (value is! List) return [];
      return value
          .map((item) => item.toString().trim())
          .where((item) => item.isNotEmpty)
          .toList();
    }

    final strengths = readList(result['strengths']);
    final needsWork = readList(result['needsWork']);

    if (strengths.isEmpty || needsWork.isEmpty) {
      lastPlacementAiError = 'A avaliação não incluiu pontos fortes e áreas a melhorar.';
      return false;
    }

    if (!mounted) return false;

    setState(() {
      cefrLevelCode = levelCode;
      cefrLevelName = levelName;
      cefrConfidence = confidenceValue.toDouble();
      cefrStrengths = strengths;
      cefrNeedsWork = needsWork;
      cefrRecommendation = recommendation;
      cefrNextFocus = nextFocus;
      hasCompletedPlacement = true;
      placementInProgress = false;
      placementSubmitting = false;
    });

    await saveProgress();
    return true;
  }

  void updateDialogue({
    String? english,
    String? portuguese,
    String? expected,
    String? recognized,
    String? message,
    bool? listening,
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

  // VOZES DO PROFESSOR

  TeacherProfile get activeTeacher => teacherProfiles.firstWhere(
        (teacher) => teacher.id == selectedTeacher,
        orElse: () => teacherProfiles[1],
      );

  Future<void> initializeTts() async {
    try {
      await tts.awaitSpeakCompletion(true);

      availableVoices.clear();

      final dynamic voices = await tts.getVoices;

      if (voices is List) {
        for (final item in voices) {
          if (item is! Map) continue;

          final name = (item['name'] ?? '').toString();
          final locale = (item['locale'] ?? '').toString();

          if (name.isEmpty || locale.isEmpty) continue;

          availableVoices.add({
            'name': name,
            'locale': locale,
            if (item['gender'] != null)
              'gender': item['gender'].toString(),
            if (item['quality'] != null)
              'quality': item['quality'].toString(),
            if (item['latency'] != null)
              'latency': item['latency'].toString(),
            if (item['networkConnectionRequired'] != null)
              'networkConnectionRequired':
                  item['networkConnectionRequired'].toString(),
          });
        }
      }

      await tts.setLanguage('en-US');

      final voice = _voiceFor('en-US');

      if (voice != null) {
        await tts.setVoice(voice);
      }

      await tts.setSpeechRate(0.43);
      await tts.setPitch(activeTeacher.pitch);

      if (mounted) {
        setState(() => ttsReady = true);
      }

      debugPrint('Vozes TTS disponíveis: ${availableVoices.length}');

      for (final voice in availableVoices) {
        debugPrint(
          'Voz encontrada: ${voice['name']} | '
          '${voice['locale']} | ${voice['gender'] ?? 'género não indicado'}',
        );
      }
    } catch (e) {
      debugPrint('Erro TTS: $e');
    }
  }

  // Identifica o género através dos metadados ou do nome da voz.
  // Não escolhe arbitrariamente uma voz de género desconhecido.

  Map<String, String>? _voiceFor(String requestedLocale) {
    final wanted = requestedLocale.toLowerCase().replaceAll('_', '-');

    final matching = availableVoices.where((voice) {
      final locale =
          (voice['locale'] ?? '').toLowerCase().replaceAll('_', '-');

      return locale == wanted || locale.startsWith('$wanted-');
    }).toList();

    if (matching.isEmpty) {
      debugPrint('Não existem vozes instaladas para $requestedLocale.');
      return null;
    }

    bool isFemale(Map<String, String> voice) {
      final gender = (voice['gender'] ?? '').toLowerCase().trim();
      final name = (voice['name'] ?? '').toLowerCase();

      if (gender == 'female' || gender == 'f') return true;
      if (gender == 'male' || gender == 'm') return false;

      if (RegExp(r'(^|[^a-z])male([^a-z]|$)').hasMatch(name)) {
        return false;
      }

      if (name.contains('female') ||
          name.contains('_female') ||
          name.contains('-female') ||
          name.contains('#female') ||
          name.contains('woman') ||
          name.contains('samantha') ||
          name.contains('zira') ||
          name.contains('jenny') ||
          name.contains('aria') ||
          name.contains('ava')) {
        return true;
      }

      return false;
    }

    bool isMale(Map<String, String> voice) {
      final gender = (voice['gender'] ?? '').toLowerCase().trim();
      final name = (voice['name'] ?? '').toLowerCase();

      if (gender == 'male' || gender == 'm') return true;
      if (gender == 'female' || gender == 'f') return false;

      if (name.contains('female') ||
          name.contains('_female') ||
          name.contains('-female') ||
          name.contains('#female') ||
          name.contains('woman')) {
        return false;
      }

      return RegExp(r'(^|[^a-z])male([^a-z]|$)').hasMatch(name) ||
          name.contains('_male') ||
          name.contains('-male') ||
          name.contains('#male') ||
          name.contains('david') ||
          name.contains('daniel') ||
          name.contains('ryan') ||
          name.contains('guy') ||
          name.contains('mark');
    }

    final candidates = matching.where((voice) {
      return activeTeacher.female ? isFemale(voice) : isMale(voice);
    }).toList();

    if (candidates.isNotEmpty) {
      final selected = candidates.first;

      debugPrint(
        'Voz selecionada para ${activeTeacher.name}: '
        '${selected['name']} (${selected['locale']})',
      );

      return selected;
    }

    debugPrint(
      'AVISO: Não foi encontrada uma voz '
      '${activeTeacher.female ? 'feminina' : 'masculina'} '
      'identificada para ${activeTeacher.name} em $requestedLocale.',
    );

    return null;
  }

  // A voz portuguesa é escolhida pela qualidade e pelo idioma, não pelo
  // género do professor. Assim, todos os professores usam a melhor voz
  // pt-PT instalada, sem cair acidentalmente numa voz de outro português.
  Map<String, String>? _portugueseVoice() {
    final candidates = availableVoices.where((voice) {
      final locale = (voice['locale'] ?? '')
          .toLowerCase()
          .replaceAll('_', '-');
      return locale == 'pt-pt' || locale.startsWith('pt-pt-');
    }).toList();

    if (candidates.isEmpty) {
      debugPrint('Não foi encontrada uma voz portuguesa pt-PT instalada.');
      return null;
    }

    int numberOf(Map<String, String> voice, String key, int fallback) =>
        int.tryParse(voice[key] ?? '') ?? fallback;

    // O Android usa normalmente quality=400 para vozes de alta qualidade.
    // Primeiro privilegiamos qualidade, depois menor latência e idioma exato.
    candidates.sort((a, b) {
      final quality = numberOf(b, 'quality', 0)
          .compareTo(numberOf(a, 'quality', 0));
      if (quality != 0) return quality;

      final exactA = (a['locale'] ?? '')
              .toLowerCase()
              .replaceAll('_', '-') ==
          'pt-pt';
      final exactB = (b['locale'] ?? '')
              .toLowerCase()
              .replaceAll('_', '-') ==
          'pt-pt';
      if (exactA != exactB) return exactA ? -1 : 1;

      return numberOf(a, 'latency', 999)
          .compareTo(numberOf(b, 'latency', 999));
    });

    final selected = candidates.first;
    debugPrint(
      'Voz portuguesa selecionada: ${selected['name']} '
      '(${selected['locale']}), qualidade ${selected['quality'] ?? 'n/d'}',
    );
    return selected;
  }

  Future<void> _speakWithTeacher(
    String text,
    String locale, {
    double rate = 0.43,
    double? pitch,
  }) async {
    final isPortuguese = locale.toLowerCase().startsWith('pt-');
    await tts.setLanguage(locale);

    final voice = isPortuguese ? _portugueseVoice() : _voiceFor(locale);

    if (voice != null) {
      await tts.setVoice(voice);
    }

    // Em português mantemos uma entoação neutra: alterar demasiado o pitch
    // faz a voz soar artificial. A velocidade também fica mais próxima
    // de uma conversa normal, em vez de uma leitura lenta.
    await tts.setSpeechRate(isPortuguese ? 0.49 : rate);
    await tts.setPitch(isPortuguese ? 1.0 : (pitch ?? activeTeacher.pitch));
    await tts.speak(text);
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

      await _speakWithTeacher(
        text,
        'en-US',
        rate: 0.46,
      );

      await tts.setSpeechRate(0.43);
    } catch (e) {
      debugPrint('Erro ao reproduzir voz: $e');
    }
  }

  // Português: apenas instruções físicas de articulação.
  // Inglês: demonstração na voz americana.

  Future<void> speakGuidedCorrection(
    String correctionPt,
    String articulationPt,
    String correctedEnglish,
  ) async {
    if (!ttsReady) return;
    try {
      await speech.stop();
      await tts.stop();

      if (correctionPt.trim().isNotEmpty) {
        await _speakWithTeacher(
          correctionPt.trim(),
          'pt-PT',
          rate: 0.46,
          pitch: activeTeacher.female ? 1.14 : 1.02,
        );
      }

      if (articulationPt.trim().isNotEmpty) {
        await _speakWithTeacher(
          articulationPt.trim(),
          'pt-PT',
          rate: 0.46,
          pitch: activeTeacher.female ? 1.14 : 1.02,
        );
      }

      if (correctedEnglish.trim().isNotEmpty) {
        await _speakWithTeacher(
          correctedEnglish.trim(),
          'en-US',
          rate: 0.36,
          pitch: activeTeacher.pitch,
        );
      }

      await tts.setSpeechRate(0.43);
    } catch (e) {
      debugPrint('Erro na correção da conversa guiada: $e');
    }
  }

  Future<void> speakCorrection(String target, String answer) async {
    if (!ttsReady) return;

    try {
      await speech.stop();
      await tts.stop();

      await _speakWithTeacher(
        'Mantém a língua relaxada, ajusta a posição dos lábios e controla o fluxo de ar. Ouve a demonstração e tenta novamente.',
        'pt-PT',
        rate: 0.46,
        pitch: activeTeacher.female ? 1.14 : 1.02,
      );

      await _speakWithTeacher(
        target,
        'en-US',
        rate: 0.36,
        pitch: activeTeacher.pitch,
      );

      await tts.setSpeechRate(0.43);
    } catch (e) {
      debugPrint('Erro no professor de pronúncia: $e');
    }
  }

  Future<void> speakFirstTryCongratulations() async {
    if (!ttsReady) return;

    try {
      await speech.stop();
      await tts.stop();

      await _speakWithTeacher(
        'Fantástico! Muito bem! Acertaste à primeira! Parabéns!',
        'pt-PT',
        rate: 0.46,
        pitch: activeTeacher.female ? 1.18 : 1.04,
      );

      await tts.setSpeechRate(0.43);
    } catch (e) {
      debugPrint('Erro ao felicitar o primeiro acerto: $e');
    }
  }

  Future<void> speakSuccessfulAfterPractice() async {
    if (!ttsReady) return;

    try {
      await speech.stop();
      await tts.stop();

      await _speakWithTeacher(
        'Muito bem! Conseguiste! Excelente trabalho!',
        'pt-PT',
        rate: 0.46,
        pitch: activeTeacher.female ? 1.18 : 1.04,
      );

      await tts.setSpeechRate(0.43);
    } catch (e) {
      debugPrint('Erro ao felicitar o aluno: $e');
    }
  }

  // Nas repetições intermédias, a fala é exactamente «Muito bem!».

  Future<void> speakTrainingVeryWell() async {
    if (!ttsReady) return;

    try {
      await speech.stop();
      await tts.stop();

      await _speakWithTeacher(
        'Muito bem!',
        'pt-PT',
        rate: 0.47,
        pitch: activeTeacher.female ? 1.20 : 1.06,
      );

      await tts.setSpeechRate(0.43);
    } catch (e) {
      debugPrint('Erro na felicitação do treino: $e');
    }
  }

  Future<void> speakTrainingMastered() async {
    if (!ttsReady) return;

    try {
      await speech.stop();
      await tts.stop();

      await _speakWithTeacher(
        'Fantástico! Excelente! Conseguiste cinco acertos! Dominaste esta palavra!',
        'pt-PT',
        rate: 0.46,
        pitch: activeTeacher.female ? 1.20 : 1.06,
      );

      await tts.setSpeechRate(0.43);
    } catch (e) {
      debugPrint('Erro na felicitação final do treino: $e');
    }
  }

  // RECONHECIMENTO DE VOZ

  Future<void> initializeSpeech() async {
    try {
      final available = await speech.initialize(
        onStatus: (status) {
          if (!mounted) return;


          if (placementMicSessionActive) {
            setState(() {
              placementListening = status == 'listening';
            });
            return;
          }

setState(() {
            listening = status == 'listening';
          });

          updateDialogue();
        },
        onError: (error) {
          debugPrint('Erro de reconhecimento: ${error.errorMsg}');

          if (!mounted) return;


          if (placementMicSessionActive) {
            setState(() {
              placementListening = false;
              placementSpeechMessage =
                  'Não foi possível reconhecer a resposta. Tenta novamente.';
            });
            return;
          }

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

  


  // MICROFONE EXCLUSIVO DA AVALIACAO INICIAL CEFR
  Future<void> startPlacementHold() async {
    if (placementMicSessionActive || manualHoldActive || listening) return;

    if (!speechReady) {
      await initializeSpeech();
    }

    if (!speechReady || !mounted) {
      if (mounted) {
        setState(() {
          placementSpeechMessage =
              'Permite o acesso ao microfone nas definições do Android.';
        });
      }
      return;
    }

    await speech.stop();

    if (!mounted) return;

    setState(() {
      placementMicSessionActive = true;
      placementListening = true;
      placementRecognizedText = '';
      placementSpeechMessage = 'A ouvir... Continua a falar!';
    });

    try {
      await speech.listen(
        localeId: 'en_US',
        listenFor: const Duration(minutes: 1),
        pauseFor: const Duration(seconds: 5),
        partialResults: true,
        cancelOnError: true,
        listenMode: stt.ListenMode.dictation,
        onResult: (result) {
          if (!mounted || !placementMicSessionActive) return;

          setState(() {
            placementRecognizedText = result.recognizedWords;
            placementSpeechMessage = placementRecognizedText.isEmpty
                ? 'A ouvir... Continua a falar!'
                : 'Resposta captada. Podes continuar ou terminar.';
          });
        },
      );
    } catch (e) {
      debugPrint('Erro no microfone da avaliação CEFR: $e');

      if (mounted) {
        setState(() {
          placementMicSessionActive = false;
          placementListening = false;
          placementSpeechMessage = 'Erro ao iniciar o microfone. Tenta novamente.';
        });
      }
    }
  }

  Future<String> endPlacementHold() async {
    if (!placementMicSessionActive) return placementRecognizedText.trim();

    await speech.stop();
    await Future.delayed(const Duration(milliseconds: 400));

    final answer = placementRecognizedText.trim();

    if (mounted) {
      setState(() {
        placementMicSessionActive = false;
        placementListening = false;
        placementSpeechMessage = answer.isEmpty
            ? 'Não foi captada nenhuma resposta. Tenta novamente.'
            : 'Resposta registada.';
      });
    } else {
      placementMicSessionActive = false;
      placementListening = false;
    }

    return answer;
  }

  String normalize(String value) {
    var normalized = value.toLowerCase().trim();

    const contractions = <String, String>{
      "i'm": "i am",
      "you're": "you are",
      "we're": "we are",
      "they're": "they are",
      "he's": "he is",
      "she's": "she is",
      "it's": "it is",
      "that's": "that is",
      "what's": "what is",
      "who's": "who is",
      "i've": "i have",
      "you've": "you have",
      "we've": "we have",
      "they've": "they have",
      "i'll": "i will",
      "you'll": "you will",
      "we'll": "we will",
      "they'll": "they will",
      "i'd": "i would",
      "you'd": "you would",
      "don't": "do not",
      "doesn't": "does not",
      "didn't": "did not",
      "can't": "cannot",
      "couldn't": "could not",
      "wouldn't": "would not",
      "shouldn't": "should not",
      "isn't": "is not",
      "aren't": "are not",
      "wasn't": "was not",
      "weren't": "were not",
      "won't": "will not",
    };

    contractions.forEach((contraction, expansion) {
      normalized = normalized.replaceAll(
        RegExp(r'\b' + RegExp.escape(contraction) + r'\b'),
        expansion,
      );
    });

    return normalized
        .replaceAll(RegExp(r"[^a-z0-9\s]"), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }


  // CALCULA A SEMELHANÇA ENTRE A RESPOSTA E A FRASE ESPERADA
  double calculateSimilarity(String answer, String target) {
    final a = normalize(answer);
    final b = normalize(target);

    if (a.isEmpty && b.isEmpty) return 1.0;
    if (a.isEmpty || b.isEmpty) return 0.0;

    final rows = a.length;
    final columns = b.length;
    final matrix = List.generate(
      rows + 1,
      (_) => List<int>.filled(columns + 1, 0),
    );

    for (var i = 0; i <= rows; i++) {
      matrix[i][0] = i;
    }
    for (var j = 0; j <= columns; j++) {
      matrix[0][j] = j;
    }

    for (var i = 1; i <= rows; i++) {
      for (var j = 1; j <= columns; j++) {
        final cost = a[i - 1] == b[j - 1] ? 0 : 1;
        final substitution = matrix[i - 1][j - 1] + cost;
        final deletion = matrix[i - 1][j] + 1;
        final insertion = matrix[i][j - 1] + 1;
        matrix[i][j] = [substitution, deletion, insertion]
            .reduce((x, y) => x < y ? x : y);
      }
    }

    final distance = matrix[rows][columns];
    final longest = rows > columns ? rows : columns;
    return 1.0 - (distance / longest);
  }

  List<bool> compareWords(String answer, String target) {
    final expected = normalize(target)
        .split(' ')
        .where((word) => word.isNotEmpty)
        .toList();

    final spoken = normalize(answer)
        .split(' ')
        .where((word) => word.isNotEmpty)
        .toList();

    final rows = expected.length;
    final columns = spoken.length;

    final matrix = List.generate(
      rows + 1,
      (_) => List<int>.filled(columns + 1, 0),
    );

    for (int i = 0; i <= rows; i++) {
      matrix[i][0] = i;
    }

    for (int j = 0; j <= columns; j++) {
      matrix[0][j] = j;
    }

    for (int i = 1; i <= rows; i++) {
      for (int j = 1; j <= columns; j++) {
        final cost = expected[i - 1] == spoken[j - 1] ? 0 : 1;

        final substitution = matrix[i - 1][j - 1] + cost;
        final deletion = matrix[i - 1][j] + 1;
        final insertion = matrix[i][j - 1] + 1;

        matrix[i][j] = [
          substitution,
          deletion,
          insertion,
        ].reduce((a, b) => a < b ? a : b);
      }
    }

    final matches = List<bool>.filled(rows, false);

    int i = rows;
    int j = columns;

    while (i > 0 || j > 0) {
      if (i > 0 &&
          j > 0 &&
          expected[i - 1] == spoken[j - 1] &&
          matrix[i][j] == matrix[i - 1][j - 1]) {
        matches[i - 1] = true;
        i--;
        j--;
      } else if (i > 0 &&
          j > 0 &&
          matrix[i][j] == matrix[i - 1][j - 1] + 1) {
        i--;
        j--;
      } else if (i > 0 &&
          matrix[i][j] == matrix[i - 1][j] + 1) {
        i--;
      } else if (j > 0) {
        j--;
      } else {
        break;
      }
    }

    return matches;
  }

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

  // REGISTA AS PALAVRAS QUE PRECISAM DE TREINO

  void updateWordErrors(String target, List<bool> matches) {
    final words = normalize(target)
        .split(' ')
        .where((word) => word.isNotEmpty)
        .toList();

    for (int i = 0; i < words.length; i++) {
      final word = words[i];

      if (masteredWords.contains(word)) continue;

      if (i < matches.length && !matches[i]) {
        wordErrorCounts[word] = (wordErrorCounts[word] ?? 0) + 1;
      }
    }
  }

  // CINCO ACERTOS PARA DOMINAR UMA PALAVRA

  bool updateTrainingProgress(
    String target,
    List<bool> matches,
    bool correct,
  ) {
    final words = normalize(target)
        .split(' ')
        .where((word) => word.isNotEmpty)
        .toList();

    if (words.length != 1) return false;

    final word = words.first;

    if (masteredWords.contains(word)) return false;

    if (correct && matches.isNotEmpty && matches.first) {
      final newCount = (wordCorrectCounts[word] ?? 0) + 1;

      if (newCount >= 5) {
        masteredWords.add(word);
        wordCorrectCounts.remove(word);
        wordErrorCounts.remove(word);
        return true;
      }

      wordCorrectCounts[word] = newCount;
    }

    return false;
  }

  List<MapEntry<String, int>> getDifficultWords() {
    final result = wordErrorCounts.entries
        .where(
          (entry) =>
              entry.value > 0 &&
              !masteredWords.contains(entry.key),
        )
        .toList();

    result.sort((a, b) => b.value.compareTo(a.value));

    return result.take(5).toList();
  }

  // ORDENA OS EXERCÍCIOS DE FORMA ADAPTATIVA

  int phraseDifficultyScore(LessonPhrase phrase) {
    final words = normalize(phrase.english)
        .split(' ')
        .where((word) => word.isNotEmpty && !masteredWords.contains(word));

    return words.fold<int>(
      0,
      (total, word) => total + ((wordErrorCounts[word] ?? 0) * 2),
    );
  }

  List<LessonPhrase> getAdaptivePhrases() {
    final ordered = phrases.asMap().entries.toList();

    ordered.sort((a, b) {
      final scoreA = phraseDifficultyScore(a.value);
      final scoreB = phraseDifficultyScore(b.value);
      final byDifficulty = scoreB.compareTo(scoreA);

      return byDifficulty != 0
          ? byDifficulty
          : a.key.compareTo(b.key);
    });

    return ordered.map((entry) => entry.value).toList();
  }

  int phraseMasteryPercent(LessonPhrase phrase) {
    final words = normalize(phrase.english)
        .split(' ')
        .where((word) => word.isNotEmpty)
        .toSet();

    if (words.isEmpty) return 0;

    final mastered = words.where(masteredWords.contains).length;

    return ((mastered / words.length) * 100).round();
  }

  Map<String, int> getPhraseMasteryPercentages() => {
        for (final phrase in phrases)
          phrase.english: phraseMasteryPercent(phrase),
      };

  Map<String, int> getPhraseDifficultyScores() => {
        for (final phrase in phrases)
          phrase.english: phraseDifficultyScore(phrase),
      };

  // IDENTIFICA AS PALAVRAS DIFÍCEIS DE CADA EXERCÍCIO

  List<MapEntry<String, int>> difficultWordsForPhrase(
    LessonPhrase phrase,
  ) {
    final phraseWords = normalize(phrase.english)
        .split(' ')
        .where((word) => word.isNotEmpty)
        .toSet();

    return getDifficultWords()
        .where((entry) => phraseWords.contains(entry.key))
        .toList();
  }

  // MANTER PRESSIONADO PARA FALAR

  Future<void> startManualHold(
    String target, {
    bool isTraining = false,
    bool isGuidedDialogue = false,
  }) async {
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
    manualHoldTarget = target;
    manualHoldIsTraining = isTraining;
    manualHoldIsGuidedDialogue = isGuidedDialogue;
    processingFinal = false;

    if (mounted) {
      setState(() {
        manualHoldActive = true;
        recognizedText = '';
        listening = true;
        hasEvaluation = false;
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

          updateDialogue(recognized: recognizedText);
        },
      );
    } catch (e) {
      debugPrint('Erro no microfone: $e');

      if (mounted) {
        setState(() {
          manualHoldActive = false;
          listening = false;
          speechMessage = 'Erro ao iniciar o microfone.';
        });

        updateDialogue(message: speechMessage);
      }
    }
  }

  Future<void> startTrainingHold(String target) async {
    await startManualHold(target, isTraining: true);
  }

  // SOLTAR O BOTÃO E AVALIAR

  Future<void> endManualHold() async {
    if (!manualHoldActive) return;

    final target = manualHoldTarget;
    final isTraining = manualHoldIsTraining;
    manualHoldIsTraining = false;

    if (mounted) {
      setState(() {
        manualHoldActive = false;
      });
    } else {
      manualHoldActive = false;
    }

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
      isTraining: isTraining,
      isGuidedDialogue: manualHoldIsGuidedDialogue,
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
        hasEvaluation = false;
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

          updateDialogue(recognized: recognizedText);

          if (result.finalResult && !processingFinal) {
            processingFinal = true;

            await processFinalAnswer(
              result.recognizedWords,
              target,
              autoContinue,
              isGuidedDialogue: true,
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
    bool autoContinue, {
    bool isTraining = false,
    bool isGuidedDialogue = false,
  }) async {
    if (!progressLoaded) await loadProgress();

    final similarity = calculateSimilarity(answer, target);
    final matches = compareWords(answer, target);
    Map<String, dynamic>? aiResult;
    if (isGuidedDialogue) {
      aiResult = await requestGuidedAi(
        question: currentGuidedQuestion,
        answer: answer,
        expected: '', // A conversa livre não tem resposta pré-definida.
      );
      lastGuidedAiResult = aiResult;
      if (aiResult == null) {
        final failureMessage =
            'Não foi possível obter resposta da IA: ${lastGuidedAiError ?? 'erro desconhecido'}. A pergunta mantém-se. Tenta novamente.';
        if (mounted) {
          setState(() {
            listening = false;
            hasEvaluation = false;
            recognizedText = answer;
            speechMessage = failureMessage;
          });
        }
        updateDialogue(
          recognized: answer,
          message: failureMessage,
          listening: false,
        );
        await speakGuidedCorrection(
          'Não consegui contactar o professor de inteligência artificial. A pergunta mantém-se. Tenta novamente.',
          '',
          'Please try again.',
        );
        processingFinal = false;
        return;
      }
      lastGuidedAnswer = answer;
    }
    final bool correct = aiResult?['correct'] is bool
        ? aiResult!['correct'] as bool
        : normalize(answer) == normalize(target);
    final approximate = !isGuidedDialogue && !correct && similarity >= 0.45;

    if (isGuidedDialogue) {
      guidedAnswerCount++;
      if (correct) guidedCorrectCount++;
    }

    final previousExerciseAttempts =
        exerciseAttemptCounts[target] ?? 0;

    final firstTryCorrect =
        !isTraining && !isGuidedDialogue && correct && previousExerciseAttempts == 0;

    if (!isTraining && !isGuidedDialogue && !correct) {
      exerciseAttemptCounts[target] = previousExerciseAttempts + 1;
      updateWordErrors(target, matches);
    }

    final normalizedTargetForReward = normalize(target);

    final wasDifficultBeforeMastery =
        (wordErrorCounts[normalizedTargetForReward] ?? 0) > 0;

    final masteredNow = isTraining
        ? updateTrainingProgress(target, matches, correct)
        : false;

    int earnedXp = 0;

    if (!isTraining && !isGuidedDialogue && correct) {
      earnedXp += awardExerciseXp(
        target,
        firstTryCorrect ? 20 : 10,
        firstTryCorrect
            ? 'Acerto à primeira'
            : 'Acerto após prática',
      );
    }

    if (isTraining && masteredNow) {
      earnedXp += awardExerciseXp(
        target,
        10,
        'Exercício dominado no treino',
      );

      if (wasDifficultBeforeMastery) {
        earnedXp += awardMasteryBonus(normalizedTargetForReward);
      }
    }

    String resultMessage;

    if (isTraining) {
      if (masteredNow) {
        resultMessage =
            'FANTÁSTICO! 5/5 ACERTOS! Dominaste esta palavra. Foi retirada do treino!';
      } else if (correct) {
        final count =
            (wordCorrectCounts[target] ?? 0).clamp(0, 5);

        resultMessage =
            'MUITO BEM! $count/5 acertos. Continua assim!';
      } else if (approximate) {
        resultMessage =
            'QUASE! ${missingWords(answer, target)} Tenta novamente.';
      } else {
        resultMessage =
            'Vamos tentar outra vez! Ouve com atenção e repete a palavra.';
      }
    } else if (isGuidedDialogue) {
      if (aiResult != null) {
        resultMessage = correct
            ? 'IA Gemini ativa: resposta compreendida. A conversa vai continuar.'
            : 'IA Gemini ativa: o professor vai explicar a correção.';

        if (!correct) {
          final correctionPt =
              (aiResult['correctionPt'] ?? '').toString().trim();
          final articulationPt =
              (aiResult['articulationPt'] ?? '').toString().trim();
          final correctedEnglish =
              (aiResult['correctedEnglish'] ?? '').toString().trim();

          if (correctionPt.isNotEmpty) {
            resultMessage += '\n\nExplicação linguística: $correctionPt';
          }
          if (articulationPt.isNotEmpty) {
            resultMessage += '\n\nDica de articulação: $articulationPt';
          }
          if (correctedEnglish.isNotEmpty) {
            resultMessage += '\n\nFrase correcta: $correctedEnglish';
          }
        }
      } else {
        resultMessage = 'IA indisponível: ${lastGuidedAiError ?? 'não foi possível obter resposta'}. A conversa automática não recebeu avaliação da IA.';
      }
    } else if (correct && firstTryCorrect) {
      resultMessage =
          'FANTÁSTICO! Acertaste à primeira! Exercício concluído!';

      exerciseAttemptCounts.remove(target);
    } else if (correct) {
      resultMessage =
          'MUITO BEM! Conseguistes corrigir a resposta. Exercício concluído!';

      exerciseAttemptCounts.remove(target);
    } else if (approximate) {
      resultMessage =
          'QUASE! ${missingWords(answer, target)} Tenta novamente.';
    } else {
      resultMessage =
          'VAMOS REPETIR! Ouve a palavra ou frase e tenta novamente.';
    }

    if (earnedXp > 0) {
      resultMessage = '$resultMessage (+$earnedXp XP)';
    }

    if (mounted) {
      setState(() {
        attempts++;

        if (correct) {
          correctAnswers++;
        } else if (approximate) {
          approximateAnswers++;
        }

        lastTarget = target;
        lastWordMatches = matches;
        hasEvaluation = true;
        recognizedText = answer;
        speechMessage = resultMessage;
        listening = false;
      });

      await saveProgress();
    }

    updateDialogue(
      recognized: answer,
      message: speechMessage,
    );

    if (isTraining) {
      if (correct) {
        if (masteredNow) {
          await speakTrainingMastered();
        } else {
          await speakTrainingVeryWell();
        }
      } else if (mounted) {
        await speakCorrection(target, answer);
      }
    } else if (!correct && mounted) {
      if (isGuidedDialogue) {
        if (aiResult != null) {
          final correctionPt =
              (aiResult['correctionPt'] ?? '').toString().trim();
          final articulation =
              (aiResult['articulationPt'] ?? '').toString().trim();
          final corrected =
              (aiResult['correctedEnglish'] ?? '').toString().trim();

          if (correctionPt.isNotEmpty ||
              articulation.isNotEmpty ||
              corrected.isNotEmpty) {
            await speakGuidedCorrection(
              correctionPt,
              articulation,
              corrected,
            );
          }
        } else {
          await speakGuidedCorrection(
            'Não consegui contactar o professor de inteligência artificial. Verifica a ligação e tenta novamente.',
            '',
            'Please try again.',
          );
        }
      } else {
        await speakCorrection(target, answer);
      }
    } else if (correct && mounted && !isGuidedDialogue) {
      if (firstTryCorrect) {
        await speakFirstTryCongratulations();
      } else {
        await speakSuccessfulAfterPractice();
      }
    }

    if (isGuidedDialogue && mounted) {
      await continueDialogue(currentGuidedQuestion, correct);
    } else if (autoContinue && dialogueAuto && mounted) {
      await continueDialogue(target, correct);
    }

    processingFinal = false;
  }

  // O professor adapta o tema e a dificuldade ao desempenho nesta conversa.

  Future<void> continueDialogue(
    String previousTarget,
    bool correct,
  ) async {
    if (!correct) {
      // Se houver erro, mantém a pergunta e dá nova oportunidade ao aluno.
      updateDialogue(
        english: currentGuidedQuestion,
        message: 'Tenta novamente. O professor vai ajudar-te a corrigir.',
        automatic: dialogueAuto,
      );
      if (dialogueAuto && mounted) {
        await Future.delayed(const Duration(milliseconds: 350));
        if (dialogueAuto && mounted) {
          await listenAndEvaluate(previousTarget, autoContinue: true);
        }
      }
      return;
    }

    final ai = lastGuidedAiResult;
    if (ai == null || (ai['nextEnglish'] ?? '').toString().trim().isEmpty) {
      updateDialogue(
        english: currentGuidedQuestion,
        message: 'Não foi possível obter a próxima pergunta da IA. Tenta novamente.',
        automatic: false,
      );
      return;
    }

    final nextEnglish = ai['nextEnglish'].toString();
    final nextPortuguese = (ai['nextPortuguese'] ?? '').toString();
    final nextExpected = (ai['nextExpected'] ?? '').toString();
    final teacherResponse = (ai['teacherResponse'] ?? nextEnglish).toString();
    final topic = (ai['topic'] ?? 'Conversa').toString();

    currentGuidedQuestion = nextEnglish;
    updateDialogue(
      english: nextEnglish,
      portuguese: nextPortuguese,
      expected: nextExpected,
      message: 'Tema: $topic. Continua a conversa!',
      automatic: dialogueAuto,
    );

    await speak(teacherResponse);

    if (!dialogueAuto || !mounted) return;
    await Future.delayed(const Duration(milliseconds: 350));
    if (!dialogueAuto || !mounted) return;

    await listenAndEvaluate(nextExpected, autoContinue: true);
  }

  // INICIAR CONVERSAÇÃO AUTOMÁTICA

  Future<void> startAutomaticDialogue() async {
    dialogueAuto = true;
    guidedPromptIndex = 0;
    lastGuidedAiResult = null;
    lastGuidedAnswer = '';
    currentGuidedQuestion = 'Hello! What is your name?';

    updateDialogue(
      english: 'Hello! What is your name?',
      portuguese: 'Olá! Como te chamas?',
      expected: '',
      recognized: '',
      message: 'Ouve a pergunta do professor e responde livremente em inglês.',
      automatic: true,
    );

    // A captação passa a ser iniciada pelo botão de microfone junto à conversa.

  }

  // PARAR CONVERSAÇÃO

  Future<void> stopDialogue() async {
    dialogueAuto = false;
    processingFinal = false;

    if (mounted) {
      setState(() {
        manualHoldActive = false;
        listening = false;
        speechMessage = 'Conversação interrompida.';
      });
    } else {
      manualHoldActive = false;
    }

    await speech.stop();
    await tts.stop();

    updateDialogue(
      message: 'Conversação interrompida.',
      automatic: false,
    );
  }

  Future<void> changeTeacher(String teacher) async {
    if (!teacherProfiles.any((profile) => profile.id == teacher)) {
      return;
    }

    if (!mounted) return;

    setState(() => selectedTeacher = teacher);

    try {
      final preferences =
          await SharedPreferences.getInstance();

      await preferences.setString(
        _teacherStorageKey,
        teacher,
      );
    } catch (e) {
      debugPrint(
        'Não foi possível guardar o professor escolhido: $e',
      );
    }

    if (ttsReady) {
      try {
        await tts.stop();

        await _speakWithTeacher(
          'Hello! I am ${activeTeacher.name}, your English teacher. Let us learn together!',
          'en-US',
          rate: 0.46,
        );

        await tts.setSpeechRate(0.43);
      } catch (e) {
        debugPrint(
          'Não foi possível reproduzir a voz escolhida: $e',
        );
      }
    }
  }

  void openDialogue() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DialogueScreen(
          onSpeak: speak,
          onListen: listenAndEvaluate,
          onHoldStart: (target) => startManualHold(
            target,
            isGuidedDialogue: true,
          ),
          onHoldEnd: endManualHold,
          onStartAutomatic: startAutomaticDialogue,
          onStop: stopDialogue,
          data: dialogueData,
          selectedTeacher: selectedTeacher,
          onTeacherChanged: changeTeacher,
        ),
      ),
    );
  }


  void openPlacement() {
    if (placementInProgress ||
        placementMicSessionActive ||
        manualHoldActive ||
        listening) {
      return;
    }

    setState(() {
      placementInProgress = true;
      placementSubmitting = false;
      placementAnswers = [];
      placementQuestionIndex = 0;
      placementRecognizedText = '';
      placementListening = false;
      placementSpeechMessage = '';
    });

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PlacementScreen(
          onSpeak: speak,
          onStartHold: startPlacementHold,
          onEndHold: endPlacementHold,
          onEvaluate: evaluatePlacementAnswers,
          onCancel: cancelPlacement,
        ),
      ),
    );
  }

  Future<Map<String, dynamic>?> evaluatePlacementAnswers(
    List<Map<String, String>> answers,
  ) async {
    if (answers.length < 5) {
      lastPlacementAiError =
          'A avaliação necessita de pelo menos cinco respostas.';
      return null;
    }

    if (mounted) {
      setState(() {
        placementSubmitting = true;
        placementAnswers = List<Map<String, String>>.from(answers);
      });
    }

    final result = await requestPlacementAi(answers: answers);

    if (result == null) {
      if (mounted) {
        setState(() => placementSubmitting = false);
      }
      return null;
    }

    final saved = await applyPlacementResult(result);

    if (!saved) {
      if (mounted) {
        setState(() => placementSubmitting = false);
      }
      return null;
    }

    return result;
  }

  Future<void> cancelPlacement() async {
    if (placementMicSessionActive) {
      await endPlacementHold();
    }

    if (!mounted) return;

    setState(() {
      placementInProgress = false;
      placementSubmitting = false;
      placementListening = false;
      placementMicSessionActive = false;
    });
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
        onPlacement: openPlacement,
      ),
      PracticeScreen(
        onSpeak: speak,
        onHoldStart: startManualHold,
        onTrainingHoldStart: startTrainingHold,
        onHoldEnd: endManualHold,
        recognizedText: recognizedText,
        message: speechMessage,
        listening: listening,
        activeHoldTarget:
            manualHoldActive ? manualHoldTarget : '',
        expectedPhrase: lastTarget,
        wordMatches: lastWordMatches,
        hasEvaluation: hasEvaluation,
        difficultWords: getDifficultWords(),
        wordCorrectCounts: wordCorrectCounts,
        masteredWordsCount: masteredWords.length,
        adaptivePhrases: getAdaptivePhrases(),
        phraseMasteryPercent: getPhraseMasteryPercentages(),
        phraseDifficultyScores: getPhraseDifficultyScores(),
      ),
      ProgressScreen(
        attempts: attempts,
        correctAnswers: correctAnswers,
        approximateAnswers: approximateAnswers,
        totalXp: totalXp,
        currentLevel: currentLevel,
        currentLevelName: currentLevelName,
        xpIntoCurrentLevel: xpIntoCurrentLevel,
        xpToNextLevel: xpToNextLevel,
        completedExercises: completedRewardedExercises,
        recentAchievements: recentAchievements,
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
  final VoidCallback onPlacement;

  const HomeScreen({
    super.key,
    required this.onSpeak,
    required this.onPractice,
    required this.onDialogue,
    required this.onPlacement,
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
                const Icon(Icons.assessment, color: violet, size: 32),
                const SizedBox(height: 10),
                const Text(
                  'AVALIAÇÃO INICIAL CEFR',
                  style: TextStyle(
                    color: violet,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Descobre o teu nível de inglês através de uma conversa com a professora IA.',
                  style: TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 15),
                ElevatedButton.icon(
                  onPressed: onPlacement,
                  icon: const Icon(Icons.mic),
                  label: const Text('INICIAR AVALIAÇÃO'),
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


class PlacementScreen extends StatefulWidget {
  final Future<void> Function(String) onSpeak;
  final Future<void> Function() onStartHold;
  final Future<String> Function() onEndHold;
  final Future<Map<String, dynamic>?> Function(
    List<Map<String, String>>,
  ) onEvaluate;
  final Future<void> Function() onCancel;

  const PlacementScreen({
    super.key,
    required this.onSpeak,
    required this.onStartHold,
    required this.onEndHold,
    required this.onEvaluate,
    required this.onCancel,
  });

  @override
  State<PlacementScreen> createState() => _PlacementScreenState();
}

class _PlacementScreenState extends State<PlacementScreen> {
  static const List<String> questions = [
    'What is your name, and where are you from?',
    'What do you do every day?',
    'What did you do last weekend?',
    'What would you like to do in the future?',
    'Why are you learning English?',
  ];

  int questionIndex = 0;
  final List<Map<String, String>> answers = [];
  String recognizedText = '';
  String message = 'Ouve a pergunta e mantém o botão premido para responder.';
  bool isListening = false;
  bool isBusy = false;
  Map<String, dynamic>? result;
  Future<void>? startOperation;

  Future<void> beginHold() async {
    if (isBusy || isListening || result != null) return;

    setState(() {
      isListening = true;
      recognizedText = '';
      message = 'A preparar o microfone...';
    });

    startOperation = startListening();
    await startOperation;
  }

  Future<void> startListening() async {
    try {
      await widget.onStartHold();
      if (mounted && isListening) {
        setState(() {
          message = 'A ouvir... Continua a falar!';
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          isListening = false;
          message = 'Não foi possível iniciar a gravação. Tenta novamente.';
        });
      }
    }
  }

  Future<void> finishHold() async {
    if (!isListening) return;

    try {
      await startOperation;
      final answer = await widget.onEndHold();

      if (!mounted) return;

      setState(() {
        isListening = false;
        recognizedText = answer.trim();
        message = recognizedText.isEmpty
            ? 'Não foi captada nenhuma resposta. Tenta novamente.'
            : 'Resposta captada. Podes guardá-la.';
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          isListening = false;
          message = 'Ocorreu um erro na gravação. Tenta novamente.';
        });
      }
    }
  }

  Future<void> saveAnswer() async {
    if (isBusy || recognizedText.trim().isEmpty) {
      setState(() {
        message = 'Grava uma resposta antes de continuar.';
      });
      return;
    }

    answers.add({
      'question': questions[questionIndex],
      'answer': recognizedText.trim(),
    });

    if (questionIndex < questions.length - 1) {
      setState(() {
        questionIndex++;
        recognizedText = '';
        message = 'Ouve a próxima pergunta e responde.';
      });
      return;
    }

    await submitAnswers();
  }

  Future<void> submitAnswers() async {
    setState(() {
      isBusy = true;
      message = 'A professora IA está a avaliar as tuas respostas...';
    });

    final evaluated = await widget.onEvaluate(
      List<Map<String, String>>.from(answers),
    );

    if (!mounted) return;

    setState(() {
      isBusy = false;
      if (evaluated != null) {
        result = evaluated;
        message = 'Avaliação concluída.';
      } else {
        message = 'Não foi possível concluir a avaliação. Podes tentar novamente.';
      }
    });
  }

  Future<void> closeScreen() async {
    await widget.onCancel();
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  List<String> resultItems(dynamic value) {
    if (value is! List) return [];
    return value.map((item) => item.toString()).toList();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        await widget.onCancel();
        return true;
      },
      child: Scaffold(
        backgroundColor: ink,
        appBar: AppBar(
          backgroundColor: panel,
          foregroundColor: Colors.white,
          title: const Text('AVALIAÇÃO INICIAL CEFR'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: closeScreen,
          ),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (result == null) ...[
                  Text(
                    'PERGUNTA ${questionIndex + 1} DE ${questions.length}',
                    style: const TextStyle(
                      color: mint,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  LinearProgressIndicator(
                    value: (questionIndex + 1) / questions.length,
                    backgroundColor: panel,
                    color: mint,
                  ),
                  const SizedBox(height: 24),
                  Text(
                    questions[questionIndex],
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: isBusy
                        ? null
                        : () => widget.onSpeak(questions[questionIndex]),
                    icon: const Icon(Icons.volume_up),
                    label: const Text('OUVIR PERGUNTA'),
                  ),
                  const SizedBox(height: 18),
                  GestureDetector(
                    onTapDown: (_) => beginHold(),
                    onTapUp: (_) => finishHold(),
                    onTapCancel: finishHold,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 24,
                        horizontal: 16,
                      ),
                      decoration: BoxDecoration(
                        color: isListening ? violet : panel,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: violet),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            isListening ? Icons.mic : Icons.mic_none,
                            color: Colors.white,
                            size: 38,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            isListening
                                ? 'A GRAVAR — MANTÉM PREMIDO'
                                : 'MANTER PREMIDO PARA FALAR',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    message,
                    style: const TextStyle(color: Colors.white70),
                  ),
                  if (recognizedText.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(
                      recognizedText,
                      style: const TextStyle(color: mint, fontSize: 16),
                    ),
                  ],
                  const SizedBox(height: 18),
                  ElevatedButton(
                    onPressed: isBusy || isListening ? null : saveAnswer,
                    child: Text(
                      questionIndex == questions.length - 1
                          ? 'ENVIAR RESPOSTAS À PROFESSORA IA'
                          : 'GUARDAR RESPOSTA E CONTINUAR',
                    ),
                  ),
                ] else ...[
                  const Text(
                    'AVALIAÇÃO CONCLUÍDA',
                    style: TextStyle(
                      color: mint,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '${result!['levelName'] ?? ''} (${result!['levelCode'] ?? ''})',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 27,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Confiança: ${((result!['confidence'] as num?)?.toDouble() ?? 0) * 100}%',
                    style: const TextStyle(color: mint),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'PONTOS FORTES',
                    style: TextStyle(color: mint, fontWeight: FontWeight.bold),
                  ),
                  for (final item in resultItems(result!['strengths']))
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text('• $item', style: const TextStyle(color: Colors.white)),
                    ),
                  const SizedBox(height: 16),
                  const Text(
                    'A MELHORAR',
                    style: TextStyle(color: warning, fontWeight: FontWeight.bold),
                  ),
                  for (final item in resultItems(result!['needsWork']))
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text('• $item', style: const TextStyle(color: Colors.white)),
                    ),
                  const SizedBox(height: 16),
                  Text(
                    'Recomendação: ${result!['recommendation'] ?? ''}',
                    style: const TextStyle(color: Colors.white),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Próximo foco: ${result!['nextFocus'] ?? ''}',
                    style: const TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: closeScreen,
                    child: const Text('CONCLUIR'),
                  ),
                ],
                if (isBusy) ...[
                  const SizedBox(height: 16),
                  const Center(child: CircularProgressIndicator()),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ECRÃ PRINCIPAL DOS EXERCÍCIOS

class PracticeScreen extends StatelessWidget {
  final Future<void> Function(String) onSpeak;
  final Future<void> Function(String) onHoldStart;
  final Future<void> Function(String) onTrainingHoldStart;
  final Future<void> Function() onHoldEnd;

  final String recognizedText;
  final String message;
  final bool listening;
  final String activeHoldTarget;
  final String expectedPhrase;
  final List<bool> wordMatches;
  final bool hasEvaluation;
  final List<MapEntry<String, int>> difficultWords;
  final Map<String, int> wordCorrectCounts;
  final int masteredWordsCount;
  final List<LessonPhrase> adaptivePhrases;
  final Map<String, int> phraseMasteryPercent;
  final Map<String, int> phraseDifficultyScores;

  const PracticeScreen({
    super.key,
    required this.onSpeak,
    required this.onHoldStart,
    required this.onTrainingHoldStart,
    required this.onHoldEnd,
    required this.recognizedText,
    required this.message,
    required this.listening,
    required this.activeHoldTarget,
    required this.expectedPhrase,
    required this.wordMatches,
    required this.hasEvaluation,
    required this.difficultWords,
    required this.wordCorrectCounts,
    required this.masteredWordsCount,
    required this.adaptivePhrases,
    required this.phraseMasteryPercent,
    required this.phraseDifficultyScores,
  });

  Widget wordAnalysis() {
    final words = expectedPhrase
        .replaceAll(RegExp(r"[^\w\s']"), '')
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .toList();

    if (words.isEmpty) return const SizedBox.shrink();

    return Wrap(
      spacing: 7,
      runSpacing: 9,
      children: List.generate(words.length, (index) {
        final matched =
            index < wordMatches.length && wordMatches[index];

        final color = matched ? mint : warning;

        return Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 9,
            vertical: 6,
          ),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.13),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: color.withValues(alpha: 0.65),
            ),
          ),
          child: Text(
            words[index],
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 17,
            ),
          ),
        );
      }),
    );
  }

  // TREINO INTELIGENTE COM CONTADOR DE 5 ACERTOS

  Widget intelligentTraining(LessonPhrase phrase) {
    final phraseWords = phrase.english
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9\s]'), '')
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .toSet();

    final phraseDifficultWords = difficultWords
        .where((entry) => phraseWords.contains(entry.key))
        .toList();

    return Container(
      margin: const EdgeInsets.only(top: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: panel.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.08),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.psychology, color: violet, size: 22),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'TREINO INTELIGENTE',
                  style: TextStyle(
                    color: violet,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    letterSpacing: 0.4,
                  ),
                ),
              ),
              Icon(
                Icons.auto_awesome,
                color: mint.withValues(alpha: 0.8),
                size: 17,
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'Pratica aqui as palavras que precisam de mais atenção.',
            style: TextStyle(
              color: Colors.white60,
              fontSize: 12,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(
                Icons.emoji_events_outlined,
                color: mint,
                size: 18,
              ),
              const SizedBox(width: 7),
              Text(
                '$masteredWordsCount palavras dominadas',
                style: const TextStyle(
                  color: mint,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (phraseDifficultWords.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                vertical: 13,
                horizontal: 10,
              ),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.035),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.check_circle_outline,
                    color: mint,
                    size: 20,
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      masteredWordsCount > 0
                          ? 'Muito bem! Não há palavras difíceis neste exercício.'
                          : 'As palavras que precisares de praticar vão aparecer aqui.',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else
            ...phraseDifficultWords.map((entry) {
              final progress =
                  (wordCorrectCounts[entry.key] ?? 0).clamp(0, 5);

              return Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            entry.key,
                            style: const TextStyle(
                              color: warning,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Text(
                          '$progress/5 acertos',
                          style: const TextStyle(
                            color: mint,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    LinearProgressIndicator(
                      value: progress / 5,
                      minHeight: 5,
                      borderRadius: BorderRadius.circular(8),
                      backgroundColor: Colors.white12,
                      color: mint,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Text(
                          '${entry.value} ${entry.value == 1 ? 'falha' : 'falhas'}',
                          style: const TextStyle(
                            color: Colors.white38,
                            fontSize: 10,
                          ),
                        ),
                        const Spacer(),
                        OutlinedButton.icon(
                          onPressed: () => onSpeak(entry.key),
                          icon: const Icon(
                            Icons.volume_up,
                            size: 16,
                          ),
                          label: const Text('OUVIR'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: BorderSide(
                              color: violet.withValues(alpha: 0.55),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 7,
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                            textStyle: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 7),
                        GestureDetector(
                          onTapDown: (_) =>
                              onTrainingHoldStart(entry.key),
                          onTapUp: (_) => onHoldEnd(),
                          onTapCancel: onHoldEnd,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 11,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: activeHoldTarget == entry.key
                                  ? Colors.redAccent
                                  : violet,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.mic,
                                  color: Colors.white,
                                  size: 15,
                                ),
                                SizedBox(width: 5),
                                Text(
                                  'REPETIR',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (entry != phraseDifficultWords.last)
                      const Padding(
                        padding: EdgeInsets.only(top: 10),
                        child: Divider(
                          color: Colors.white12,
                          height: 1,
                        ),
                      ),
                  ],
                ),
              );
            }),
          const SizedBox(height: 9),
          const Text(
            'Cada palavra sai do treino depois de 5 respostas reconhecidas como correctas.',
            style: TextStyle(
              color: Colors.white38,
              fontSize: 10,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'A avaliação compara o texto reconhecido pelo telemóvel; não mede directamente o sotaque ou cada som da voz.',
            style: TextStyle(
              color: Colors.white38,
              fontSize: 10,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }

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
        const SizedBox(height: 6),
        const Text(
          'A ordem adapta-se às tuas dificuldades: os exercícios com mais erros aparecem primeiro.',
          style: TextStyle(
            color: Colors.white54,
            fontSize: 12,
            height: 1.35,
          ),
        ),
        const SizedBox(height: 20),
        ...adaptivePhrases.map(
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
                  const SizedBox(height: 10),
                  Builder(
                    builder: (context) {
                      final mastery =
                          phraseMasteryPercent[phrase.english] ?? 0;

                      final difficulty =
                          phraseDifficultyScores[phrase.english] ?? 0;

                      final difficultyLabel = difficulty >= 4
                          ? 'Prioridade alta'
                          : difficulty >= 2
                              ? 'A reforçar'
                              : 'Ritmo normal';

                      final difficultyColor = difficulty >= 4
                          ? warning
                          : difficulty >= 2
                              ? violet
                              : mint;

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Domínio das palavras: $mastery%',
                                  style: const TextStyle(
                                    color: Colors.white60,
                                    fontSize: 11,
                                  ),
                                ),
                              ),
                              Text(
                                difficultyLabel,
                                style: TextStyle(
                                  color: difficultyColor,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 5),
                          LinearProgressIndicator(
                            value: mastery / 100,
                            minHeight: 4,
                            borderRadius: BorderRadius.circular(8),
                            backgroundColor: Colors.white12,
                            color: mint,
                          ),
                        ],
                      );
                    },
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
                            color: activeHoldTarget == phrase.english
                                ? Colors.redAccent
                                : mint,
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
                  const SizedBox(height: 16),
                  intelligentTraining(phrase),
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
                const SizedBox(height: 12),
                const Text(
                  'O QUE O MICROFONE RECONHECEU',
                  style: TextStyle(
                    color: Colors.white54,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  recognizedText.isEmpty
                      ? 'O que disseres aparecerá aqui.'
                      : recognizedText,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                  ),
                ),
                if (hasEvaluation) ...[
                  const SizedBox(height: 20),
                  const Divider(color: Colors.white24),
                  const SizedBox(height: 10),
                  const Text(
                    'ANÁLISE PALAVRA A PALAVRA',
                    style: TextStyle(
                      color: mint,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  wordAnalysis(),
                  const SizedBox(height: 15),
                  const Row(
                    children: [
                      Icon(Icons.circle, color: mint, size: 12),
                      SizedBox(width: 6),
                      Text(
                        'Palavra reconhecida',
                        style: TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                  const SizedBox(height: 7),
                  const Row(
                    children: [
                      Icon(Icons.circle, color: warning, size: 12),
                      SizedBox(width: 6),
                      Text(
                        'Palavra diferente ou em falta',
                        style: TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'As cores comparam as palavras reconhecidas com a frase esperada. Não medem diretamente a pronúncia dos sons.',
                    style: TextStyle(
                      color: Colors.white54,
                      fontSize: 12,
                      height: 1.4,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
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
  final String selectedTeacher;
  final ValueChanged<String> onTeacherChanged;

  const DialogueScreen({
    super.key,
    required this.onSpeak,
    required this.onListen,
    required this.onHoldStart,
    required this.onHoldEnd,
    required this.onStartAutomatic,
    required this.onStop,
    required this.data,
    required this.selectedTeacher,
    required this.onTeacherChanged,
  });

  @override
  Widget build(BuildContext context) {
    // Estado local: a rota aberta por Navigator.push não é reconstruída
    // quando o ecrã anterior altera o professor.
    String currentSelectedTeacher = selectedTeacher;
    return StatefulBuilder(
      builder: (context, setLocalState) => Scaffold(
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
              Card(
                color: panel,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      const Text(
                        'ESCOLHE O TEU PROFESSOR',
                        style: TextStyle(
                          color: mint,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 14),
                      TweenAnimationBuilder<double>(
                        key: ValueKey(currentSelectedTeacher),
                        tween: Tween(begin: 0.75, end: 1.0),
                        duration: const Duration(milliseconds: 550),
                        curve: Curves.elasticOut,
                        builder: (context, scale, child) =>
                            Transform.scale(
                          scale: scale,
                          child: child,
                        ),
                        child: CircleAvatar(
                          radius: 39,
                          backgroundColor: violet.withOpacity(0.20),
                          child: Text(
                            teacherProfiles
                                .firstWhere(
                                  (t) => t.id == currentSelectedTeacher,
                                  orElse: () => teacherProfiles[1],
                                )
                                .emoji,
                            style: const TextStyle(fontSize: 39),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        teacherProfiles
                            .firstWhere(
                              (t) => t.id == currentSelectedTeacher,
                              orElse: () => teacherProfiles[1],
                            )
                            .name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        teacherProfiles
                            .firstWhere(
                              (t) => t.id == currentSelectedTeacher,
                              orElse: () => teacherProfiles[1],
                            )
                            .role,
                        style: const TextStyle(
                          color: mint,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        teacherProfiles
                            .firstWhere(
                              (t) => t.id == currentSelectedTeacher,
                              orElse: () => teacherProfiles[1],
                            )
                            .description,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 14),
                      GridView.builder(
                        shrinkWrap: true,
                        physics:
                            const NeverScrollableScrollPhysics(),
                        itemCount: teacherProfiles.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 2.5,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                        ),
                        itemBuilder: (context, index) {
                          final teacher = teacherProfiles[index];
                          final selected =
                              currentSelectedTeacher == teacher.id;

                          return InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () {
                              setLocalState(() => currentSelectedTeacher = teacher.id);
                              onTeacherChanged(teacher.id);
                            },
                            child: Container(
                              decoration: BoxDecoration(
                                color: selected
                                    ? violet.withOpacity(0.24)
                                    : Colors.white.withOpacity(0.04),
                                borderRadius:
                                    BorderRadius.circular(12),
                                border: Border.all(
                                  color: selected
                                      ? violet
                                      : Colors.white24,
                                  width: selected ? 2 : 1,
                                ),
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 6,
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.center,
                                children: [
                                  Text(
                                    teacher.emoji,
                                    style: const TextStyle(
                                      fontSize: 20,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      teacher.name,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: selected
                                            ? FontWeight.bold
                                            : FontWeight.normal,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'A tua escolha fica guardada para as próximas sessões.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white60,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              const Icon(
                Icons.record_voice_over,
                color: violet,
                size: 42,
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
                      Text(
                        teacherProfiles
                            .firstWhere(
                              (t) => t.id == currentSelectedTeacher,
                              orElse: () => teacherProfiles[1],
                            )
                            .name
                            .toUpperCase(),
                        style: const TextStyle(color: violet),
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
                        onPressed: () =>
                            onSpeak(dialogue.english),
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
                      const Text(
                        'FALA COM O PROFESSOR',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 15),
                      if (dialogue.listening)
                        const LinearProgressIndicator(color: mint),
                      const SizedBox(height: 12),
                      Text(
                        dialogue.recognized.isEmpty
                            ? 'A tua resposta falada será reconhecida aqui.'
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
                      GestureDetector(
                        onTapDown: (_) {
                          onHoldStart('');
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
                            borderRadius:
                                BorderRadius.circular(14),
                          ),
                          child: Row(
                            mainAxisAlignment:
                                MainAxisAlignment.center,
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
                        'resposta. A resposta é enviada ao Gemini, que '
                        'compreende o que disseste e continua a conversa '
                        'com uma nova pergunta, sem opções nem frases '
                        'pré-definidas.',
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
      ),
    );
  }
}

// PROGRESSO E SISTEMA DE XP

class ProgressScreen extends StatelessWidget {
  final int attempts;
  final int correctAnswers;
  final int approximateAnswers;
  final int totalXp;
  final int currentLevel;
  final String currentLevelName;
  final int xpIntoCurrentLevel;
  final int xpToNextLevel;
  final int completedExercises;
  final List<String> recentAchievements;

  const ProgressScreen({
    super.key,
    required this.attempts,
    required this.correctAnswers,
    required this.approximateAnswers,
    required this.totalXp,
    required this.currentLevel,
    required this.currentLevelName,
    required this.xpIntoCurrentLevel,
    required this.xpToNextLevel,
    required this.completedExercises,
    required this.recentAchievements,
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
        const SizedBox(height: 20),
        Card(
          color: panel,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.stars,
                      color: warning,
                      size: 34,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Text(
                            'NÍVEL $currentLevel · $currentLevelName',
                            style: const TextStyle(
                              color: mint,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '$totalXp XP acumulados',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 25,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: LinearProgressIndicator(
                    value: xpIntoCurrentLevel / 100,
                    minHeight: 12,
                    backgroundColor: ink,
                    valueColor:
                        const AlwaysStoppedAnimation<Color>(mint),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '$xpIntoCurrentLevel/100 XP neste nível · Faltam $xpToNextLevel XP para o próximo nível',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        progressCard(
          'Exercícios recompensados',
          completedExercises.toString(),
          Icons.task_alt,
        ),
        progressCard(
          'Tentativas de pronúncia',
          attempts.toString(),
          Icons.mic,
        ),
        progressCard(
          'Respostas corretas',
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
        const SizedBox(height: 14),
        const Text(
          'CONQUISTAS RECENTES',
          style: TextStyle(
            color: mint,
            fontSize: 13,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 8),
        if (recentAchievements.isEmpty)
          const Card(
            color: panel,
            child: ListTile(
              leading: Icon(
                Icons.emoji_events_outlined,
                color: warning,
              ),
              title: Text(
                'Ainda não há conquistas.',
                style: TextStyle(color: Colors.white),
              ),
              subtitle: Text(
                'Acerta nos exercícios para começares a ganhar XP.',
                style: TextStyle(color: Colors.white70),
              ),
            ),
          )
        else
          ...recentAchievements.map(
            (achievement) => Card(
              color: panel,
              margin: const EdgeInsets.only(bottom: 7),
              child: ListTile(
                dense: true,
                leading: const Icon(
                  Icons.emoji_events,
                  color: warning,
                ),
                title: Text(
                  achievement,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
          ),
        const SizedBox(height: 12),
        const Text(
          'Só ganhas XP por respostas exatas e conquistas reais. Respostas aproximadas, erros e repetições de exercícios já recompensados não dão pontos.',
          style: TextStyle(
            color: Colors.white70,
            fontSize: 13,
            height: 1.4,
          ),
        ),
      ],
    );
  }

  Widget progressCard(
    String title,
    String value,
    IconData icon,
  ) {
    return Card(
      color: panel,
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Icon(icon, color: mint, size: 28),
        title: Text(
          title,
          style: const TextStyle(color: Colors.white70),
        ),
        trailing: Text(
          value,
          style: const TextStyle(
            color: mint,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

