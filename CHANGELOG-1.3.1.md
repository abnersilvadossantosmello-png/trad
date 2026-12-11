# TradutorTempoReal 1.3.1

## Correção de compilação

- Removida a chamada `Notification.Builder.setSilent(true)`, que não existe na API Android usada pelo projeto.
- Mantido o canal de notificação `IMPORTANCE_LOW`, com `setSound(null, null)` e `enableVibration(false)`, que fornece a notificação persistente silenciosa exigida pelo serviço em primeiro plano.
- Mantidos `setOnlyAlertOnce(true)`, a captura de áudio via MediaProjection e a reprodução automática da tradução.
- Incrementado `versionCode` para 20 e `versionName` para 1.3.1.

## Compilação

Execute `COMPILAR_APK.bat` no Windows. O APK esperado será `dist\TradutorTempoReal-v1.3.1-debug.apk`.

Esta correção elimina o erro de símbolo não resolvido identificado na linha 338 de `AppAudioInterpreterService.kt`. A compilação Android integral precisa ser confirmada no ambiente Windows com o Android SDK instalado.
