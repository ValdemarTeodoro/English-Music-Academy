/**
 * Backend da Conversa Guiada — English Music Academy.
 * Configure GEMINI_API_KEY em Definições do projeto > Propriedades do script.
 * Implementar como aplicação Web: executar como "Eu" e acesso "Qualquer pessoa".
 */
function doGet() {
  return jsonOutput({ status: 'online', service: 'English Music Academy', ai: 'Gemini' });
}

function doPost(e) {
  try {
    var data = JSON.parse((e && e.postData && e.postData.contents) || '{}');
    var apiKey = PropertiesService.getScriptProperties().getProperty('GEMINI_API_KEY');
    if (!apiKey) throw new Error('Chave GEMINI_API_KEY não encontrada nas propriedades do script.');

    var teacher = String(data.teacher || 'professor');
    var personality = String(data.personality || 'Professor paciente e encorajador.');
    var level = String(data.level || 'iniciante');
    var question = String(data.question || 'Hello! What is your name?');
    var answer = String(data.answer || '');
    var expected = String(data.expected || '');

    var prompt = [
      'És o motor pedagógico da aplicação English Music Academy.',
      'Responde exclusivamente com um objeto JSON válido, sem Markdown nem blocos de código.',
      'O professor chama-se ' + teacher + '. Personalidade: ' + personality,
      'Nível atual do aluno: ' + level + '.',
      'A conversa e as perguntas devem ser em inglês americano natural, adequadas ao nível.',
      'As explicações/correções em português devem ser exclusivamente em português europeu.',
      'Pergunta atual do professor: ' + question,
      'Resposta reconhecida do aluno: ' + answer,
      'Não existe resposta pré-definida nem frase obrigatória. O aluno pode responder livremente com palavras próprias.',
      'Avalia a resposta pelo seu significado e pelo contexto da pergunta anterior. Aceita respostas semanticamente corretas, mesmo que sejam diferentes de qualquer exemplo.',
      'Se houver erro gramatical ou resposta inadequada, correct=false e fornece uma explicação curta, clara e simpática em correctionPt e a frase corrigida em correctedEnglish.',
      'Se estiver correta, correct=true e correctionPt e correctedEnglish devem ser strings vazias. Não felicites nem elogies o aluno.',
      'Cria sempre a próxima pergunta, ajustada ao nível e ligada naturalmente ao que o aluno acabou de dizer.',
      'Não incluas felicitações, pontuação, XP nem comentários em português quando a resposta estiver correta.',
      'Campos obrigatórios: correct (boolean), correctionPt (string), correctedEnglish (string), topic (string), nextEnglish (string), nextPortuguese (string), nextExpected (string), teacherResponse (string).',
      'nextEnglish é a próxima pergunta em inglês. nextPortuguese é a tradução de apoio. nextExpected é um exemplo curto de resposta provável, não uma resposta obrigatória literal. teacherResponse deve ser a fala natural do professor em inglês para ligar a resposta do aluno à próxima pergunta.',
      'Mantém teacherResponse conciso. Não repitas a próxima pergunta em teacherResponse se isso soar redundante.'
    ].join('\n');

    var url = 'https://generativelanguage.googleapis.com/v1beta/models/gemini-3.5-flash-lite:generateContent';
    var payload = {
      contents: [{ parts: [{ text: prompt }] }],
      generationConfig: {
        responseMimeType: 'application/json',
        maxOutputTokens: 700
      }
    };
    var response = UrlFetchApp.fetch(url, {
      method: 'post',
      contentType: 'application/json',
      headers: { 'x-goog-api-key': apiKey },
      payload: JSON.stringify(payload),
      muteHttpExceptions: true
    });

    var status = response.getResponseCode();
    var body = response.getContentText();
    if (status < 200 || status >= 300) {
      throw new Error('Erro Gemini (' + status + '): ' + body.substring(0, 1000));
    }

    var gemini = JSON.parse(body);
    var text = gemini.candidates && gemini.candidates[0] &&
      gemini.candidates[0].content && gemini.candidates[0].content.parts &&
      gemini.candidates[0].content.parts[0] && gemini.candidates[0].content.parts[0].text;
    if (!text) throw new Error('O Gemini não devolveu conteúdo.');

    var result = JSON.parse(text);
    result.correct = result.correct === true;
    ['correctionPt', 'correctedEnglish', 'topic', 'nextEnglish',
      'nextPortuguese', 'nextExpected', 'teacherResponse'].forEach(function(key) {
      result[key] = String(result[key] || '');
    });
    if (!result.nextEnglish) throw new Error('O Gemini não criou a próxima pergunta.');
    return jsonOutput(result);
  } catch (error) {
    return jsonOutput({ status: 'error', message: String(error && error.message || error) });
  }
}

function jsonOutput(value) {
  return ContentService.createTextOutput(JSON.stringify(value))
    .setMimeType(ContentService.MimeType.JSON);
}

/** Teste manual no editor do Apps Script. */
function testarGemini() {
  var testEvent = { postData: { contents: JSON.stringify({
    teacher: 'Emma', personality: 'Paciente e encorajadora', level: 'iniciante',
    question: 'What is your name?', answer: 'My name is Ana', expected: 'My name is John'
  }) } };
  var result = doPost(testEvent).getContent();
  Logger.log(result);
}
