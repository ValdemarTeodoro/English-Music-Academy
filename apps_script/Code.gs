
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

    // Avaliação inicial independente da conversação.
    if (data.action === 'placement') {
      return evaluatePlacement(data, apiKey);
    }

    var teacher = String(data.teacher || 'Sophia');
    var personality = String(
      data.personality || 'Sophia: professora adulta, descontraída, divertida, empática e motivadora.'
    );
    var level = String(data.level || 'iniciante');
    var question = String(
      data.question || 'Hello! What is your name?'
    );
    var answer = String(data.answer || '');
    var history = String(data.history || '').slice(-12000);
    var cefrLevel = String(data.cefrLevel || level || 'PRE-A1');
    var cefrStrengths = Array.isArray(data.cefrStrengths) ? data.cefrStrengths.join('; ') : '';
    var cefrNeedsWork = Array.isArray(data.cefrNeedsWork) ? data.cefrNeedsWork.join('; ') : '';
    var cefrNextFocus = String(data.cefrNextFocus || '');

    if (!answer.trim()) {
      throw new Error('A resposta do aluno está vazia.');
    }

    var prompt = [
      'És o professor de inglês americano da English Music Academy.',
      'O teu nome é ' + teacher + '.',
      'Personalidade: ' + personality,
      'Nível do aluno: ' + level + '.',
      'Nível CEFR/QECR registado: ' + cefrLevel + '.',
      'Pontos fortes conhecidos: ' + (cefrStrengths || 'ainda não identificados') + '.',
      'Áreas a desenvolver: ' + (cefrNeedsWork || 'observar durante a conversa') + '.',
      'Foco recomendado: ' + (cefrNextFocus || 'adaptar à conversa actual') + '.',

      'Fala com o aluno de forma natural, simpática e motivadora.',
      'Usa inglês americano natural nas perguntas e na conversa.',
      'Toda a voz da Sophia deve ser exclusivamente em inglês americano. Nunca produzas fala em português.',
      'correctionPt e articulationPt podem continuar em português europeu apenas para apresentação escrita no ecrã.',

      'CONTEXTO DA CONVERSA:',
      'Pergunta anterior: ' + question,
      'Resposta do aluno: ' + answer,
      'Histórico disponível: ' + history,

      'REGRAS PEDAGÓGICAS:',
      'O aluno é livre de responder com as suas próprias palavras.',
      'Nunca exijas uma resposta previamente definida.',
      'Compreende o significado da resposta pelo contexto.',
      'Não confundas erros gramaticais com falta de compreensão.',
      'A compreensão da intenção e a correcção linguística são avaliações distintas. Se a intenção for compreendida, correct=true para permitir que a conversa continue; indica separadamente qualquer melhoria linguística em correctionPt e correctedEnglish.',
      'Nunca coloques avaliações, erros, traduções, transcrições ou palavras inglesas em português. Se for útil, teacherResponse pode reformular naturalmente a resposta em inglês americano.',
      'Define correct=false apenas quando não conseguires compreender a intenção da resposta ou quando a resposta não fizer sentido no contexto. Nunca uses correct=false apenas por erros gramaticais.',
      'Nunca inventes erros que o aluno não cometeu.',
      'Não obrigues o aluno a repetir uma frase apenas por ser diferente de um exemplo. Não transformes a conversa num teste nem num exercício tradicional.',
      'O aluno é adulto. Usa temas adultos e um tom divertido, natural e respeitoso, sem linguagem infantil.',

      'CONTINUAÇÃO:',
      'Cria sempre uma próxima pergunta natural.',
      'Relaciona a próxima pergunta com aquilo que o aluno disse.',
      'Adapta a dificuldade ao nível CEFR, aos pontos fortes e às áreas a desenvolver, sem anunciar testes nem interromper a conversa.',
      'Se o nível ainda não foi avaliado, começa com inglês simples e aumenta gradualmente a complexidade conforme a compreensão demonstrada.',
      'Não repitas desnecessariamente a pergunta anterior.',
      'teacherResponse deve ser uma frase natural do professor em inglês.',
      'Não termines a conversa depois de uma resposta.',

      'AVALIAÇÃO LINGUÍSTICA:',
      'Avalia apenas o significado, a adequação contextual e a gramática da resposta escrita/transcrita.',
      'Não avalies a pronúncia através do texto reconhecido.',
      'Define correct=true sempre que a intenção do aluno seja compreendida, mesmo que existam erros gramaticais. Regista os erros relevantes em correctionPt e a versão natural em correctedEnglish, sem bloquear a conversa.',
      'Se existir um erro linguístico real, correctionPt explica-o brevemente em português europeu apenas por escrito.',
      'spokenCorrection contém uma explicação oral curta e simples do mesmo erro, exclusivamente em inglês americano. Se não houver erro, devolve uma string vazia.',
      'correctedEnglish apresenta a versão natural e correcta em inglês americano.',
      'spokenCorrection deve ensinar sem humilhar, explicar a regra com palavras simples e convidar à repetição apenas quando útil.',
      'articulationPt é opcional e contém exclusivamente instruções físicas sobre língua, lábios, dentes, abertura da boca, fluxo de ar ou vibração.',
      'Nunca uses articulationPt para avaliar, transcrever, classificar ou corrigir a pronúncia inglesa.',
      'Nunca inventes erros linguísticos ou de pronúncia.',
      'DEVOLVE APENAS JSON VÁLIDO com estes campos:',
      'correct (boolean),',
      'correctionPt (string),',
      'spokenCorrection (string),',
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

if (typeof result.correct !== 'boolean') {
  throw new Error('O Gemini não devolveu uma avaliação válida.');
}
    [
      'correctionPt',
      'spokenCorrection',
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


/**
 Avaliação inicial do nível de inglês segundo o QECR.
 * Recebe um conjunto de respostas do aluno e devolve uma classificação.
 */

function evaluatePlacement(data, apiKey) {
  var answers = Array.isArray(data.answers) ? data.answers : [];

  if (answers.length < 5 || answers.length > 12) {
    throw new Error('A avaliação necessita de 5 a 12 respostas.');
  }

  var cleanAnswers = [];

  answers.forEach(function(item) {
    if (!item || typeof item !== 'object') return;

    var question = String(item.question || '').trim();
    var answer = String(item.answer || '').trim();

    if (question && answer) {
      cleanAnswers.push({
        question: question.substring(0, 500),
        answer: answer.substring(0, 1500)
      });
    }
  });

  if (cleanAnswers.length < 5) {
    throw new Error('Existem menos de cinco respostas válidas.');
  }

  var prompt = [
    'És um avaliador pedagógico especializado em inglês americano da English Music Academy.',
    'Avalia o nível global de inglês do aluno segundo o QECR.',
    '',
    'CRITÉRIOS DOS NÍVEIS:',
    'PRE_A1: Não consegue ainda utilizar palavras ou expressões básicas de forma consistente. Compreensão e produção muito limitadas.',
    'A1: Compreende e utiliza expressões quotidianas muito simples. Consegue apresentar-se e responder a perguntas pessoais básicas com frases curtas.',
    'A2: Comunica em tarefas simples e rotineiras. Consegue descrever aspectos básicos da sua vida, passado e necessidades imediatas usando estruturas simples.',
    'B1: Consegue lidar com situações habituais, construir discurso simples ligado e explicar experiências, acontecimentos, planos e opiniões com alguma autonomia.',
    'B2: Comunica com espontaneidade e clareza sobre temas variados. Desenvolve argumentos, explica vantagens e desvantagens e utiliza estruturas linguísticas variadas.',
    'C1: Comunica de forma fluente, flexível e bem organizada. Utiliza linguagem complexa e adequada a contextos sociais, académicos ou profissionais.',
    'C2: Demonstra domínio muito elevado, preciso e flexível da língua, compreendendo nuances e expressando ideias complexas com grande naturalidade.',
    '',
    'MÉTODO DE AVALIAÇÃO:',
    '1. Analisa todas as respostas em conjunto.',
    '2. Considera compreensão demonstrada, vocabulário, gramática, construção de frases, variedade linguística e capacidade de desenvolver ideias.',
    '3. Considera a complexidade das perguntas respondidas. Uma resposta curta a uma pergunta simples não demonstra, por si só, capacidade de nível elevado.',
    '4. Distingue respostas memorizadas de evidências de comunicação autónoma, quando os dados permitirem.',
    '5. Não atribuas B2, C1 ou C2 sem evidências consistentes em várias respostas.',
    '6. Não atribuas um nível superior apenas porque uma frase está correcta.',
    '7. Se as respostas forem insuficientes, contraditórias ou muito curtas, escolhe o nível mais conservador e indica a baixa confiança.',
    '8. Não inventes competências que não estejam demonstradas.',
    '',
    'RESTRIÇÃO SOBRE PRONÚNCIA:',
    'Não avalies pronúncia, sotaque, entoação ou articulação através de texto transcrito.',
    'A avaliação considera exclusivamente evidências linguísticas presentes nas respostas.',
    '',
    'FORMATO DA RESPOSTA:',
    'Devolve exclusivamente JSON válido, sem Markdown.',
    'Campos obrigatórios:',
    'levelCode: PRE_A1, A1, A2, B1, B2, C1 ou C2.',
    'levelName: nome do nível em português europeu.',
    'confidence: número entre 0 e 1.',
    'strengths: lista de pontos fortes em português europeu.',
    'needsWork: lista de aspectos a desenvolver em português europeu.',
    'recommendation: recomendação pedagógica em português europeu.',
    'nextFocus: próximo foco de aprendizagem em português europeu.',
    '',
    'RESPOSTAS DO ALUNO:',
    JSON.stringify(cleanAnswers)
  ].join('\n');

  var url =
    'https://generativelanguage.googleapis.com/v1beta/models/gemini-3.5-flash-lite:generateContent';

  var response = UrlFetchApp.fetch(url, {
    method: 'post',
    contentType: 'application/json',
    headers: {
      'x-goog-api-key': apiKey
    },
    payload: JSON.stringify({
      contents: [{
        parts: [{ text: prompt }]
      }],
      generationConfig: {
        temperature: 0.1,
        responseMimeType: 'application/json',
        maxOutputTokens: 900
      }
    }),
    muteHttpExceptions: true
  });

  var status = response.getResponseCode();
  var body = response.getContentText();

  if (status < 200 || status >= 300) {
    throw new Error(
      'Erro Gemini na avaliação (' + status + '): ' +
      body.substring(0, 1000)
    );
  }

  var gemini = JSON.parse(body);
  var candidate = gemini.candidates && gemini.candidates[0];
  var parts = candidate && candidate.content &&
    candidate.content.parts;
  var resultText = parts && parts[0] && parts[0].text;

  if (!resultText) {
    throw new Error('O Gemini não devolveu a classificação.');
  }

  var result = JSON.parse(resultText);
  var allowed = ['PRE_A1', 'A1', 'A2', 'B1', 'B2', 'C1', 'C2'];

  if (!result || typeof result !== 'object' ||
      allowed.indexOf(String(result.levelCode)) === -1) {
    throw new Error('O Gemini devolveu um nível CEFR inválido.');
  }

  var confidence = Number(result.confidence);

  if (!isFinite(confidence) || confidence < 0 || confidence > 1) {
    throw new Error('O Gemini devolveu um valor de confiança inválido.');
  }

  var levelNames = {
    PRE_A1: 'Pré-iniciante',
    A1: 'Iniciante',
    A2: 'Elementar',
    B1: 'Intermédio',
    B2: 'Intermédio superior',
    C1: 'Avançado',
    C2: 'Domínio proficiente'
  };

  function cleanTextList(value) {
    if (!Array.isArray(value)) return [];

    return value
      .filter(function(item) {
        return typeof item === 'string';
      })
      .map(function(item) {
        return item.trim().substring(0, 300);
      })
      .filter(function(item) {
        return item.length > 0;
      })
      .slice(0, 8);
  }

  result.status = 'ok';
  result.levelName = levelNames[result.levelCode];
  result.confidence = confidence;
  result.strengths = cleanTextList(result.strengths);
  result.needsWork = cleanTextList(result.needsWork);
  result.recommendation = String(result.recommendation || '').trim();
  result.nextFocus = String(result.nextFocus || '').trim();

  if (!result.recommendation || !result.nextFocus) {
    throw new Error('A recomendação pedagógica está incompleta.');
  }

  return jsonOutput(result);
}


/** Teste manual da avaliação inicial no editor do Apps Script. */
function testarAvaliacaoInicial() {
  var testEvent = {
    postData: {
      contents: JSON.stringify({
        action: 'placement',
        answers: [
          { question: 'What is your name?', answer: 'My name is Ana.' },
          { question: 'Where are you from?', answer: 'I am from Portugal.' },
          { question: 'What do you do every day?', answer: 'I work and study English.' },
          { question: 'What did you do yesterday?', answer: 'Yesterday I visited my family.' },
          { question: 'What would you like to do in the future?', answer: 'I would like to travel and speak English.' },
          { question: 'Why is learning English important to you?', answer: 'Because I want to communicate with people from other countries.' }
        ]
      })
    }
  };

  var result = doPost(testEvent).getContent();
  Logger.log(result);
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

