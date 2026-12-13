# Correção da Conversa Guiada com IA

- Removida a indicação de resposta esperada/predefinida do ecrã da Conversa Guiada.
- O botão de microfone está no bloco de resposta da conversa com o professor.
- O reconhecimento de voz usa `en_US` e envia o texto reconhecido ao Apps Script/Gemini.
- A avaliação é semântica e usa a pergunta atual e a resposta livre do aluno, sem comparar com uma frase fixa.
- Quando a resposta está correta, o Gemini gera a próxima pergunta e o professor continua a conversa por voz.
- Quando existe um erro, o professor explica em português europeu e apresenta uma forma corrigida em inglês.
- O fluxo de conversa não altera os contadores de exercícios de pronúncia nem atribui XP por frases pré-definidas.

O Apps Script atualizado está em `apps_script/Code.gs`. Depois de substituir o ficheiro no projeto Apps Script, é necessário implementar uma nova versão da aplicação Web para que as alterações do servidor fiquem ativas.


## Tratamento de falhas de ligação

Se o Apps Script/Gemini não responder, a aplicação mantém a pergunta atual, mostra a causa do erro e permite tentar novamente. A falha não é contabilizada como resposta errada nem faz avançar a conversa.
