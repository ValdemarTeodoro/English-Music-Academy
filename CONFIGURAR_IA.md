# Configuração da IA Gemini

A aplicação já contém a ligação ao endpoint Google Apps Script configurado em `lib/main.dart`. Para a IA responder, o Web App do Apps Script tem de estar publicado com a versão mais recente do `apps_script/Code.gs`.

1. No Google Apps Script, abre o projeto que corresponde ao endereço configurado na aplicação.
2. Substitui o conteúdo do ficheiro de código pelo `apps_script/Code.gs` deste ZIP.
3. Em Definições do projeto > Propriedades do script, confirma que existe `GEMINI_API_KEY` com uma chave Gemini válida.
4. Clica em Implementar > Gerir implementações > Editar (lápis) > Nova versão > Implementar. Mantém Executar como: Eu e Quem tem acesso: Qualquer pessoa.
5. Abre o URL `/exec` da implementação. Deve devolver um JSON com `status: online`.
6. Na aplicação, abre Conversa Guiada e responde ao professor. Quando o pedido Gemini for bem-sucedido, a mensagem no ecrã indicará `IA Gemini ativa`. Se houver erro, a aplicação mostrará a causa em vez de ocultar a falha.

**Nota:** o APK não consegue ativar por si só uma chave Gemini nem publicar o Apps Script. A chave fica no Google Apps Script, não dentro do APK.
