
/**
 * English Music Academy
 * Professor IA — Conversação livre com Gemini
 */

function doGet() {
  return jsonOutput({
    status: 'online',
    service: 'English Music Academy',
    ai: 'Gemini'
  });
}

function doPost(e) {
  try {
    var data = JSON.parse(
      (e && e.postData && e.postData.contents) || '{}'
    );

    var apiKey = PropertiesService
      .getScriptProperties()
      .getProperty('GEMINI_API_KEY');

    if (!apiKey) {
      throw new Error('GEMINI_API_KEY não encontrada.');
    }

    var teacher = String(data.teacher || 'James');
    var personality = String(
      data.personality || 'Professor paciente e encorajador.'
    );
    var level = String(data.level || 'iniciante');
    var question = String(
      data.question || 'Hello! What is your name?'
    );
    var answer = String(data.answer || '');
    var history = String(data.history || '');

    if (!answer.trim()) {
      throw new Error('A resposta do aluno está vazia.');
    }

    var prompt = [
      'És o professor de inglês americano da English Music Academy.',
      'O teu nome é ' + teacher + '.',
      'Personalidade: ' + personality,
      'Nível do aluno: ' + level + '.',

      'Fala com o aluno de forma natural, simpática e motivadora.',
      'Usa inglês americano natural nas perguntas e na conversa.',
      'Usa inglês americano natural na conversa. O campo articulationPt é a única exceção em português europeu e serve exclusivamente para instruções físicas de articulação.',

      'CONTEXTO DA CONVERSA:',
      'Pergunta anterior: ' + question,
      'Resposta do aluno: ' + answer,
      'Histórico disponível: ' + history,

      'REGRAS PEDAGÓGICAS:',
      'O aluno é livre de responder com as suas próprias palavras.',
      'Nunca exijas uma resposta previamente definida.',
      'Compreende o significado da resposta pelo contexto.',
      'Não confundas erros gramaticais com falta de compreensão.',
      'Se a resposta comunicar uma ideia adequada, correct=true.',
      'Nunca coloques avaliações, erros, traduções, transcrições ou palavras inglesas em português. Se for útil, teacherResponse pode reformular naturalmente a resposta em inglês americano.',
      'Se a resposta não fizer sentido no contexto, correct=false. A explicação ao aluno deve ser natural e respeitosa, sem atribuir erros de pronúncia que não foram efetivamente avaliados.',
      'Nunca inventes erros que o aluno não cometeu.',
      'Não obrigues o aluno a repetir uma frase apenas por ser diferente de um exemplo.',

      'CONTINUAÇÃO:',
      'Cria sempre uma próxima pergunta natural.',
      'Relaciona a próxima pergunta com aquilo que o aluno disse.',
      'Adapta a dificuldade ao nível do aluno.',
      'Não repitas desnecessariamente a pergunta anterior.',
      'teacherResponse deve ser uma frase natural do professor em inglês.',
      'Não termines a conversa depois de uma resposta.',

      'DEVOLVE APENAS JSON VÁLIDO com estes campos:',
      'correct (boolean),',
      'articulationPt (string),',
      'correctedEnglish (string),',
      'topic (string),',
      'nextEnglish (string),',
      'nextPortuguese (string),',
      'nextExpected (string),',
      'teacherResponse (string).',

      'nextExpected é apenas um exemplo de resposta provável.',
      'Nunca é uma resposta obrigatória.',
      'articulationPt contém apenas instruções físicas sobre língua, lábios, dentes, abertura da boca, fluxo de ar ou vibração. Nunca contém palavras inglesas, explicações gramaticais ou avaliações.',
    ].join('\n');

    var url =
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-3.5-flash-lite:generateContent';

    var payload = {
      contents: [{
        parts: [{ text: prompt }]
      }],
      generationConfig: {
        temperature: 0.7,
        responseMimeType: 'application/json',
        maxOutputTokens: 900
      }
    };

    var response = UrlFetchApp.fetch(url, {
      method: 'post',
      contentType: 'application/json',
      headers: {
        'x-goog-api-key': apiKey
      },
      payload: JSON.stringify(payload),
      muteHttpExceptions: true
    });

    var status = response.getResponseCode();
    var body = response.getContentText();

    if (status < 200 || status >= 300) {
      throw new Error(
        'Erro Gemini (' + status + '): ' + body.substring(0, 1000)
      );
    }

    var gemini = JSON.parse(body);
    var candidate = gemini.candidates &&
      gemini.candidates[0];

    var parts = candidate &&
      candidate.content &&
      candidate.content.parts;

    var text = parts && parts[0] && parts[0].text;

    if (!text) {
      throw new Error('O Gemini não devolveu conteúdo.');
    }

    var result = JSON.parse(text);

    result.correct = result.correct === true;

    [
      'articulationPt',
      'correctedEnglish',
      'topic',
      'nextEnglish',
      'nextPortuguese',
      'nextExpected',
      'teacherResponse'
    ].forEach(function(key) {
      result[key] = String(result[key] || '');
    });

    if (!result.nextEnglish) {
      throw new Error('O Gemini não criou a próxima pergunta.');
    }

    return jsonOutput(result);

  } catch (error) {
    return jsonOutput({
      status: 'error',
      message: String(error && error.message || error)
    });
  }
}

function jsonOutput(value) {
  return ContentService
    .createTextOutput(JSON.stringify(value))
    .setMimeType(ContentService.MimeType.JSON);
}

/** Teste manual no editor do Apps Script. */
function testarGemini() {
  var testEvent = {
    postData: {
      contents: JSON.stringify({
        teacher: 'James',
        personality: 'Paciente e motivador',
        level: 'iniciante',
        question: 'Hello! What is your name?',
        answer: 'My name Ana. I from Portugal.',
        history: ''
      })
    }
  };

  var result = doPost(testEvent).getContent();
  Logger.log(result);
}

