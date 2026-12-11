# TradutorTempoReal 1.4.0 — intérprete automático PT-BR ↔ EN

Projeto Android nativo em Kotlin para conversas faladas entre português brasileiro e inglês. **Não é necessário escolher o sentido da tradução:** cada fala é identificada separadamente e traduzida para o outro idioma.

## Como deve funcionar a conversa

1. Toque em **Iniciar intérprete automático** e autorize o microfone.
2. Uma pessoa fala em português ou inglês.
3. O reconhecimento fecha a fala após uma pausa breve.
4. O app identifica o idioma daquela fala e traduz para o outro idioma.
5. O Android reproduz a tradução com a voz correspondente.
6. Só depois de terminar a reprodução, o app volta a ouvir a próxima pessoa.

Assim, a primeira pessoa pode falar português, a segunda responder em inglês, e a próxima fala pode voltar a ser em português. O idioma é escolhido por fala, não fica preso à fala anterior.

## Detecção automática de idioma

- **Android 14 (API 34) ou superior:** o app solicita ao serviço de reconhecimento a detecção entre `pt-BR` e `en-US` e a troca automática do modelo de fala, usando sensibilidade equilibrada.
- **Fallback de identificação:** quando o serviço não informa o idioma detectado, o ML Kit Language ID identifica o idioma a partir do texto reconhecido.
- **Android 10 a 13:** não existe a API padrão de troca automática de idioma do reconhecimento de fala. O app usa `pt-BR` como idioma inicial e tenta identificar o texto reconhecido com ML Kit. A transcrição de fala inglesa pode depender do serviço de voz instalado e pode não funcionar tão bem quanto em Android 14+ com troca de idioma compatível.
- A documentação do Android informa que os extras de detecção/troca podem não ter efeito em serviços de reconhecimento que não os implementem. Os modelos `pt-BR` e `en-US` precisam estar disponíveis no serviço de voz utilizado.

## Tradução e qualidade

1. **Gemini 3.8 Flash (preferencial):** quando a opção estiver ativada e uma chave válida estiver configurada, envia o texto reconhecido ao Gemini. O prompt está orientado a interpretação de conversa: sentido, intenção, tom, naturalidade, expressões idiomáticas e conteúdo integral.
2. **ML Kit Translate (alternativa):** sem chave ou quando o Gemini falhar, usa os modelos PT↔EN do ML Kit. Na primeira utilização de cada sentido, os modelos podem precisar ser baixados. Depois disso, a tradução pode funcionar sem conexão.
3. **ML Kit Language ID:** usado como alternativa quando o serviço de reconhecimento não fornece a identificação da fala.

O ML Kit local é uma alternativa para conversas simples; para expressões idiomáticas, falas ambíguas e termos técnicos, o Gemini tende a oferecer melhor contexto. Não se deve prometer qualidade equivalente entre os dois motores.

## Reprodução de voz e prevenção de eco

- A voz de saída é escolhida pelo idioma de destino de cada tradução: `en-US` ou `pt-BR`.
- A escuta é retomada após o evento de conclusão do Text-to-Speech, com uma pequena pausa adicional. Isso evita que o app reconheça a própria tradução falada como se fosse uma nova fala da conversa.
- No modo de conversa ao vivo, toda tradução falada é reproduzida automaticamente. O botão **Ouvir tradução** também permite repetir a última fala.
- A qualidade/disponibilidade de cada voz depende dos pacotes Text-to-Speech instalados no telefone.

## O que esta versão faz — e o que não faz

- Reconhece fala pelo serviço de reconhecimento de voz do Android.
- Identifica automaticamente português ou inglês por fala nos aparelhos/serviços compatíveis com language switching do Android 14+.
- Usa ML Kit Language ID como fallback de identificação do texto.
- Traduz cada fala individualmente e reproduz a tradução automaticamente.
- Retoma a escuta após a reprodução da tradução.
- Permite digitar texto em qualquer um dos dois idiomas; o app identifica o idioma e traduz para o outro.
- Captura áudio reproduzido por outros aplicativos compatíveis por meio de MediaProjection e AudioPlaybackCapture.
- Funciona com a tela do TradutorTempoReal minimizada por meio de um serviço em primeiro plano.
- **Não é uma sessão Gemini Live:** a captura de apps é segmentada por pausas, enviada para interpretação e reproduzida por trechos.

## Requisitos no Windows

- Windows 10/11 64-bit.
- Android Studio instalado.
- JDK 17.
- Android SDK Platform 36.
- Android SDK Build-Tools e Platform-Tools.
- Internet na primeira compilação para baixar Gradle, plugins e dependências.

O projeto preserva `applicationId = com.tradutor.temporeal`, `minSdk = 29`, `targetSdk = 35`, `compileSdk = 36`, AGP 8.13.2, Gradle 8.13, Kotlin 2.0.21 e JDK 17. A versão é `1.4.0` (`versionCode 21`).

## Compilar o APK

1. Extraia esta pasta para um caminho curto, por exemplo `C:\dev\TradutorTempoReal`.
2. Abra a raiz do projeto no Android Studio (a pasta que contém `settings.gradle.kts`).
3. No **Tools > SDK Manager**, confirme que **Android 16 / API 36** e as Build-Tools estão instaladas.
4. Execute `COMPILAR_APK.bat` com duplo clique, ou rode no PowerShell aberto na raiz:

```powershell
Set-ExecutionPolicy -Scope Process Bypass
.\compilar-apk.ps1
```

O script verifica JDK/SDK, limpa o build, executa testes unitários e gera o APK debug. A saída é registrada em `logs\build-AAAAMMDD-HHMMSS.log`.

Para pular testes JVM:

```powershell
.\compilar-apk.ps1 -PularTestes
```

APK gerado:

```text
dist\TradutorTempoReal-v1.4.0-debug.apk
```

## Configurar a chave Gemini

1. Instale e abra o APK.
2. Toque em **Configurar chave Gemini**.
3. Cole uma chave criada no Google AI Studio e salve.
4. Mantenha **Priorizar Gemini** ativado.

A chave é guardada nas preferências privadas do app, mas pode ser extraída do APK/dispositivo. Não distribua um APK contendo sua chave pessoal. Para publicar para terceiros, mova chamadas de API para um backend com autenticação e controle de uso.

## Teste recomendado no telefone

1. Instale a versão 1.4.0 e abra o app.
2. Configure a chave Gemini, caso vá testar a tradução contextual.
3. Toque em **Iniciar intérprete automático**. A reprodução automática já é obrigatória neste modo.
4. Diga uma frase em português e faça uma pausa; confira que o resultado é falado em inglês.
5. Em seguida, outra pessoa responde em inglês; confira que a tradução é falada em português.
6. Alterne os idiomas várias vezes sem tocar em nenhuma configuração.
7. Teste frases curtas, nomes próprios, números, expressões idiomáticas e ambiente com ruído.
8. Para o melhor reconhecimento bidirecional, use Android 14+ e confirme que o serviço de voz possui modelos de português (Brasil) e inglês (EUA).

## Privacidade e limitações

- O microfone só é usado após a permissão e ao iniciar a interpretação.
- O serviço de reconhecimento de voz do Android pode processar áudio localmente ou pela rede, conforme aparelho/provedor/configurações.
- No modo microfone tradicional, com Gemini ativado, o texto reconhecido é enviado ao Google para tradução.
- No modo de captura de outros aplicativos, segmentos de áudio bruto WAV são enviados ao Gemini 3.8 Flash para detecção de idioma, transcrição e tradução. Não use esse modo com conteúdo privado sem consentimento das pessoas envolvidas.
- No modo ML Kit Translate, a tradução do texto é feita no aparelho após o download dos modelos.
- A chave Gemini armazenada no app pode ser extraída. Não use uma chave com privilégios ou orçamento que você não queira expor.
- O projeto gera APK debug, adequado para teste. Para distribuição, configure assinatura release própria, política de privacidade, consentimento e backend para a chave.


## Intérprete unificado (v1.4.0): microfone + todos os apps ao mesmo tempo

Há **um único botão** e **um único serviço em primeiro plano**. Ao iniciar, o serviço captura simultaneamente:

1. **Microfone** (pessoas falando perto do aparelho);
2. **Áudio reproduzido por qualquer outro app** (Chrome, players, mensageiros…) via AudioPlaybackCapture/MediaProjection.

As duas fontes alimentam a **mesma fila**, o **mesmo motor** (Gemini: detecta PT/EN, transcreve e traduz) e a **mesma voz TTS**. Uma fonte nunca derruba a outra; ligar/desligar não depende mais de "modo".

Regras que evitam conflito:
- O microfone é ignorado enquanto o intérprete fala (e por 0,7 s depois), para não traduzir a própria voz.
- A voz do app e do mecanismo TTS é excluída da captura de apps.
- Se o microfone ouvir pelo alto-falante o mesmo áudio já capturado digitalmente do app (transcrição ≥ 60% igual nos últimos 25 s), o eco é descartado.
- Se você recusar a janela de captura do Android, o intérprete segue só com o microfone; se o Android revogar a captura dos apps, o microfone continua ativo.

Requisitos/limites: chave Gemini e internet (o modo microfone offline com `SpeechRecognizer`/ML Kit foi substituído por esse fluxo único); `RECORD_AUDIO` e confirmação de captura a cada sessão; o Android só entrega usos `MEDIA`, `GAME` e `UNKNOWN` e apps com DRM/bloqueio de captura, chamadas, alarmes e notificações não são capturáveis. Em chamadas de voz/vídeo o Android pode silenciar o microfone de apps em segundo plano. Prefira fones de ouvido para evitar eco acústico.
