# TradutorTempoReal 1.4.0

## Intérprete unificado
- Removida a separação entre "intérprete automático" (microfone, na Activity) e "captura de áudio dos apps" (serviço). Eles se derrubavam mutuamente (`requestAppAudioCapture` parava o microfone e `requestPermissionAndStart` parava a captura).
- Agora um único `AppAudioInterpreterService` (tipos `mediaProjection|microphone`) captura microfone e áudio de todos os apps simultaneamente, com fila, motor e voz TTS únicos.
- O microfone continua funcionando com a tela minimizada/bloqueada (antes dependia da Activity).
- Anti-eco: microfone silenciado durante o TTS; eco do alto-falante duplicando o áudio do app é descartado por similaridade de transcrição.
- Falha ou recusa de uma fonte não derruba a outra.
- Interface: um botão "Iniciar/Parar intérprete (microfone + todos os apps)"; a origem (Microfone / Áudio dos apps) aparece em cada tradução.
- Novo `FOREGROUND_SERVICE_MICROPHONE` no manifest. `versionCode 21`.
