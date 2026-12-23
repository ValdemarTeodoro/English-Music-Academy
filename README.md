# English Music Academy — Sophia

Aplicação Flutter para aquisição de inglês americano através de conversas naturais com Sophia. A interface e as orientações de apoio estão em português de Portugal; a conversação é feita em inglês americano e adapta-se ao nível CEFR/QECR registado.

## Experiência principal

- Sophia é a única professora virtual e acompanha o aluno em conversas abertas, adequadas a adultos.
- Reconhecimento de voz no próprio ecrã da conversa, com botão de pressão contínua.
- Voz de síntese configurada para inglês dos Estados Unidos (`en-US`).
- O aluno pode responder com as suas próprias palavras; `nextExpected` é apenas uma referência e não uma resposta obrigatória.
- Quando a intenção é compreendida, a conversa pode avançar mesmo que exista uma melhoria gramatical a sugerir. Se a intenção não for compreendida, Sophia pode pedir esclarecimento.
- A avaliação inicial CEFR/QECR (PRE-A1 a C2) mantém-se e os dados de nível, pontos fortes, áreas a desenvolver e foco recomendado são enviados ao Gemini para adaptar a conversa.
- Os últimos oito turnos são guardados localmente para dar continuidade entre sessões. O histórico é limitado e enviado ao backend quando se pede uma resposta à IA.
- O progresso e a avaliação CEFR existentes são preservados em `SharedPreferences`.
- A imagem de corpo inteiro de Sophia está incluída em `assets/images/sophia.png`.

## Arquitectura da IA

Flutter comunica com Google Apps Script, que chama o Gemini. A chave `GEMINI_API_KEY` deve permanecer nas Script Properties do Apps Script; nunca a coloques no Flutter, APK ou repositório.

O código do Apps Script actualizado encontra-se em `apps_script/Code.gs`. Para o colocar em produção, substitui o código da implementação Apps Script associada e publica uma nova versão da aplicação Web. O URL configurado em `lib/main.dart` deve corresponder ao URL dessa implementação.

## Requisitos e comandos

- Flutter SDK compatível com Dart `>=3.3.0 <4.0.0`.
- Android SDK para compilar a aplicação Android.

```bash
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```

O APK é criado em `build/app/outputs/flutter-apk/app-release.apk`.

## GitHub Actions

O workflow `.github/workflows/android.yml` executa `flutter pub get`, formata o código Dart, executa os testes e compila o APK de lançamento. O APK é publicado como artefacto `english-music-academy-apk` na execução do workflow.

## Limites conhecidos

- A personagem está integrada como imagem 3D estilizada de corpo inteiro, com animação de entrada. Ainda não é um modelo 3D articulado, não tem animação facial em tempo real nem sincronização labial.
- O reconhecimento de voz depende dos serviços e idiomas disponibilizados pelo Android no dispositivo. A transcrição não é uma avaliação fonética da pronúncia.
- O código local do Apps Script não actualiza por si só o deployment remoto. É necessária uma nova publicação do Apps Script para activar as alterações do backend.
- O ambiente de preparação não tem Flutter/Dart nem Android SDK instalados; por isso, a compilação final do APK e os testes Flutter têm de ser confirmados no GitHub Actions ou num ambiente com Flutter instalado.
