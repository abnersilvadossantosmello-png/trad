# TradutorTempoReal 1.3.0

## Captura de áudio de outros aplicativos

- Adicionado modo de captura de reprodução de outros aplicativos Android por `MediaProjection` + `AudioPlaybackCaptureConfiguration`.
- Captura feita em serviço em primeiro plano, mantendo a interpretação quando o app é minimizado.
- Notificação persistente configurada em canal `IMPORTANCE_LOW`, sem som e sem vibração. O Android exige essa notificação enquanto o serviço está ativo.
- Segmentação de áudio PCM mono 16 kHz com detecção simples de atividade de áudio e encerramento após pausa.
- Trechos WAV enviados ao Gemini 3.8 Flash para detectar idioma (pt/en), transcrever e traduzir em uma única chamada.
- Reprodução automática com Text-to-Speech do Android; a captura é pausada durante a fala do próprio intérprete para evitar realimentação.
- Exclusão do UID do próprio app na configuração de captura.
- Wake lock parcial enquanto a sessão de captura está ativa, com timeout de segurança de 8 horas.

## Limitações conhecidas

- A captura de outros apps exige Android 10+, permissão `RECORD_AUDIO` e consentimento MediaProjection concedido pelo usuário em cada sessão.
- A captura só recebe áudio com usos `USAGE_MEDIA`, `USAGE_GAME` ou `USAGE_UNKNOWN`, com política de captura liberada pelo app de origem. Conteúdo DRM/protegido, apps que bloqueiam captura, notificações/sons do sistema e apps em outro perfil podem não ser capturados.
- A interpretação direta de áudio de outros apps exige internet e chave Gemini configurada. O áudio dos trechos capturados é enviado ao Google para transcrição e tradução.
- O serviço permanece visível por uma notificação do Android; ela é silenciosa, mas não pode ser removida enquanto o serviço está ativo.
- O VAD atual usa nível de energia e pode enviar música/ruído para o Gemini; o modelo deve descartar conteúdo sem fala clara.
- A tradução de áudio por reprodução não é uma transcrição local/offline nesta versão.

## Build

- `versionName`: 1.3.0
- `versionCode`: 19
- APK debug em `dist\TradutorTempoReal-v1.3.0-debug.apk`.
