import 'package:flutter_test/flutter_test.dart';
import 'package:english_music_academy/main.dart';

void main() {
  testWidgets('A aplicação apresenta o título principal', (tester) async {
    await tester.pumpWidget(const EnglishMusicAcademyApp());
    expect(find.text('ENGLISH MUSIC ACADEMY'), findsOneWidget);
  });
}
