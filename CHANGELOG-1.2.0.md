# Versão 1.2.0 — intérprete automático

- Removida a seleção manual do sentido PT→EN / EN→PT.
- Cada turno de fala passa a usar o idioma detectado pelo reconhecimento de voz.
- Ativada a detecção e a troca automática entre `pt-BR` e `en-US` no Android 14+ quando o serviço de reconhecimento oferece suporte.
- Incluído ML Kit Language ID para identificar o idioma do texto quando o reconhecimento não fornece a tag.
- A tradução passa a seguir automaticamente a direção inversa da fala detectada.
- O Text-to-Speech escolhe a voz de destino por turno, alternando entre inglês e português.
- A reprodução automática é obrigatória no modo de conversa.
- A escuta só reinicia depois de a tradução terminar de ser falada, com breve intervalo para reduzir eco.
- Tradução digitada também identifica automaticamente o idioma.
- Adicionados testes unitários para o roteamento de idioma.
- Versão original desta alteração: 1.2.0 / versionCode 17.
