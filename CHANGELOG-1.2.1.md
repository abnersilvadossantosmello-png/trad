# Versão 1.2.1 — correção de compilação

- Corrigido o erro Kotlin `onLanguageDetection overrides nothing` removendo o override incompatível com o SDK usado na compilação informada.
- A identificação de idioma de cada fala é feita pelo ML Kit Language ID sobre o texto final reconhecido, que já está incluído no projeto.
- A solicitação de troca automática de idioma do Android 14+ continua habilitada para serviços que a suportem; o encaminhamento PT-BR ↔ EN não depende do callback do reconhecedor.
- Mantida a tradução automática em cada sentido e a reprodução da tradução com a voz de destino correspondente.
- `versionName` atualizado para `1.2.1` e `versionCode` para `18`.
- Nome do APK de saída atualizado para `TradutorTempoReal-v1.2.1-debug.apk`.

## Observação de compatibilidade

O reconhecimento de fala é fornecido pelo serviço instalado no aparelho. A qualidade de reconhecimento bidirecional depende do suporte a `pt-BR` e `en-US`; no Android 14+ o app solicita language switching. Em dispositivos/serviços que não implementem essa função, o ML Kit ainda identifica o texto recebido, mas não consegue corrigir uma transcrição que o serviço de voz tenha reconhecido incorretamente.
