# English Music Academy

Aplicação Flutter para aprender inglês americano desde o nível inicial, com interface em português de Portugal.

## Incluído nesta versão

- Interface inicial e primeira lição com frases essenciais.
- Reprodução de voz em inglês dos Estados Unidos (`en-US`) através de `flutter_tts`.
- Controlo de velocidade da voz.
- Exercício de compreensão.
- Conversação guiada com quatro falas.
- Captura de voz pelo microfone e reconhecimento de fala em inglês (`speech_to_text`).
- Apresentação do texto reconhecido e indicador simples de correspondência de palavras.
- Permissões Android para microfone e acesso à Internet.
- Workflow GitHub Actions para compilar e disponibilizar o APK como artefacto.

## Requisitos

- Flutter SDK (canal stable; Dart 3.3 ou superior).
- Android SDK para compilar localmente.
- Android 5.0 (API 21) ou superior.

## Executar localmente

```bash
flutter pub get
flutter run
```

## Gerar APK localmente

```bash
flutter build apk --release
```

O APK será criado em `build/app/outputs/flutter-apk/app-release.apk`.

## Gerar APK pelo GitHub

1. Envia o conteúdo deste ZIP para a raiz do teu repositório GitHub (incluindo as pastas `android`, `lib` e `.github`).
2. Faz commit para a branch `main` ou `master`.
3. No GitHub, abre o separador **Actions**.
4. Aguarda a execução **Build English Music Academy APK**.
5. Abre a execução concluída e descarrega o artefacto `english-music-academy-apk`.

Também podes iniciar a compilação manualmente em **Actions → Build English Music Academy APK → Run workflow**.

## Sobre o reconhecimento de voz

O Android pode pedir autorização para utilizar o microfone na primeira utilização. O reconhecimento depende do serviço de voz instalado/disponível no dispositivo e, em muitos equipamentos, de ligação à Internet. Se o Android não disponibilizar reconhecimento em inglês americano, verifica as definições de idioma e voz do dispositivo.

A percentagem apresentada é uma comparação simples entre palavras esperadas e reconhecidas. **Não é uma medição fonética nem uma certificação da pronúncia.** O plugin usa o serviço de reconhecimento de voz do sistema; a aplicação não guarda nem envia gravações para um servidor próprio.

## Nota de estado

O projeto e os ficheiros de configuração foram preparados, mas este ambiente não tem Flutter/Android SDK instalado. Por isso, não foi possível executar `flutter analyze` nem compilar/testar o APK aqui. A compilação efetiva deve ser confirmada no GitHub Actions e depois num telemóvel Android.


## Atualização de voz (dezembro de 2026)

Esta versão inclui a seleção persistente de Professor/Professora, com escolha de voz por idioma (inglês americano e português de Portugal), demonstração ao mudar de professor e fallback para as vozes disponíveis no Android.


## Professores virtuais — primeira fase

A Conversação Guiada inclui agora quatro perfis selecionáveis: Emma, James, Sophie e William. Cada perfil tem uma personalidade pedagógica definida, apresentação própria e seleção de voz feminina/masculina quando o dispositivo disponibiliza essas vozes. A escolha fica guardada no dispositivo.

**Nota:** esta fase prepara os perfis e a experiência de seleção. A ligação a respostas geradas por IA ainda requer um serviço de backend seguro com uma chave da API OpenAI. A chave nunca deve ser colocada no código Flutter, no APK ou no repositório público.


## Ajuste da voz em português de Portugal

- A aplicação procura especificamente vozes `pt-PT` instaladas no Android.
- Quando o motor TTS disponibiliza metadados, dá prioridade às vozes de maior qualidade e, em caso de empate, à menor latência.
- A voz portuguesa deixa de ser filtrada pelo género do professor, evitando que a aplicação ignore a melhor voz `pt-PT` disponível.
- A fala portuguesa usa velocidade moderada e tom neutro para evitar uma entoação artificial.

A naturalidade final depende das vozes instaladas no Android. Para obter uma voz neural de melhor qualidade, o utilizador poderá ter de instalar/transferir uma voz portuguesa de alta qualidade nas definições de Texto para voz do dispositivo. Esta alteração seleciona a melhor voz disponível; não cria uma voz neural nova.


## Conversa Guiada com IA (Gemini)

A Conversa Guiada comunica com o Google Apps Script, que por sua vez chama o Gemini. A chave da API fica nas **Script Properties** do Google Apps Script; nunca é incluída no APK.

1. Abre o projeto Google Apps Script associado à aplicação.
2. Substitui o conteúdo de `Código.js` pelo ficheiro `Código.js` incluído no ZIP `English_Music_Academy_Google_IA.zip`.
3. Em **Definições do projeto → Propriedades do script**, cria `GEMINI_API_KEY` com a tua chave Gemini.
4. Em **Implementar → Gerir implementações**, edita a implementação da aplicação Web e cria uma nova versão. Mantém execução como tu e acesso para qualquer pessoa.
5. Confirma que o URL da aplicação Web corresponde ao endereço `_guidedAiUrl` em `lib/main.dart`.

A aplicação envia a pergunta, a resposta reconhecida, o nível e o perfil do professor. O Gemini avalia o sentido da resposta (não exige correspondência literal), prepara a correção em português europeu quando necessário e gera a próxima pergunta em inglês americano. Se a ligação falhar, a aplicação recorre às perguntas locais predefinidas.

**Importante:** o URL de implementação usado no código é o que foi partilhado na conversa. Não foi possível confirmar a implementação remota neste ambiente. Depois de atualizar o Apps Script, testa primeiro abrindo o URL no navegador: deve aparecer um JSON com `status: online`.
