# English Music Academy — versão 0.2

Aplicação Flutter de aprendizagem de inglês americano para iniciantes, em português de Portugal.

## Interface atualizada
- Navegação inferior com três áreas: **Início**, **Praticar** e **Progresso**.
- Lições com frases em inglês, tradução e pronúncia por voz.
- Prática com microfone e reconhecimento de fala em inglês americano (`en_US`).
- Comparação simples da frase reconhecida com a frase apresentada.
- Momento musical falado e conversação guiada.

## Criar o APK pelo GitHub
O workflow `.github/workflows/android.yml` cria a estrutura Android caso ainda não exista, configura as permissões de microfone e Internet e compila o APK de lançamento. O APK fica disponível em **Actions → execução concluída → Artifacts → English-Music-Academy-APK**.

## Nota sobre reconhecimento
O reconhecimento utiliza o serviço de voz disponível no Android (normalmente requer ligação à Internet e permissão do microfone). A comparação é aproximada e não avalia cientificamente o sotaque ou a qualidade fonética.
