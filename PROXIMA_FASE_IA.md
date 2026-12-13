# Conversa Guiada com professor IA Gemini

Esta versão já contém a ligação da aplicação Flutter ao Google Apps Script e o backend da Conversa Guiada. Na Conversa Guiada, o texto reconhecido pelo microfone é enviado ao servidor; o Gemini avalia a resposta, fornece uma correção curta em português europeu apenas quando necessário e gera a próxima pergunta em inglês americano. A aplicação utiliza o professor selecionado e a sua personalidade.

## Configuração do servidor

1. No Google Apps Script associado ao URL configurado em `lib/main.dart`, coloca o conteúdo de `apps_script/Code.gs` no ficheiro de código do projeto.
2. Em Definições do projeto > Propriedades do script, confirma que existe `GEMINI_API_KEY` com uma chave Gemini válida. A chave fica no servidor e nunca deve ser colocada no APK ou no repositório.
3. Em Implementar > Gerir implementações, edita a implementação Web, escolhe Nova versão e implementa. Mantém Executar como: Eu e acesso: Qualquer pessoa.
4. Abre o URL `/exec`; o `doGet` deve devolver `status: online`.
5. Executa `testarGemini` no editor do Apps Script. Este teste chama o mesmo `doPost` usado pela aplicação e deve devolver os campos `correct`, `correctionPt`, `nextEnglish`, `nextPortuguese`, `nextExpected` e `teacherResponse`, entre outros.
6. Instala a aplicação atualizada e testa a Conversa Guiada com o microfone. Uma resposta aceite pelo servidor deve mostrar `IA Gemini ativa`; se houver falha, a aplicação apresenta a causa.

O backend deste ZIP utiliza `gemini-3.5-flash-lite` através de `generateContent`. O APK não publica o Apps Script nem configura a chave.
