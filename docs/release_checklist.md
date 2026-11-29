# Checklist de lançamento — Fase A

Estado verificado em 2026-11-29: `flutter analyze` limpo, `flutter test` verde,
`flutter build apk --release` (61,8 MB, APK único com todas as ABIs) e
`flutter build ios --release --no-codesign` (20,7 MB) concluídos.

## Pendente (não dá para fazer só por código)
- [ ] **Áudios finais**: gravar/gerar as vozes (uma por oração, ver `PrayerKind`) em
      `assets/audio/<kind>.mp3` e conferir a licença de uso comercial do serviço de voz.
      Hoje não há áudio: o app lê só com texto (`AudioUnavailable`).
- [ ] **Marcas de tempo reais**: os JSON em `assets/audio/timings/` usam 450 ms por palavra
      (provisório). Regerar a partir do áudio final (serviço de voz ou ferramenta de alinhamento).
- [ ] Conferir o tamanho do app em release depois de incluir os áudios; preferir
      `flutter build appbundle` (Play Store entrega por ABI) em vez do APK único.
- [ ] **Ícone e nome definitivos** (nome de exibição provisório: "Terço"); gerar ícones Android/iOS.
- [ ] **Assinatura**: Android ainda usa a chave de debug em `android/app/build.gradle.kts`
      (criar keystore de release); iOS precisa de equipe/provisioning para arquivar.
- [ ] Identificador `br.com.terco.terco` é provisório; trocar antes de publicar (não muda depois).
- [ ] Testar em aparelho real: lembrete diário (Android 13+ pede permissão; iOS pede ao ligar),
      leitura com áudio, virada de dia 23:59→00:01 e troca de fuso.
- [ ] Revisar a versão em `pubspec.yaml` (`0.1.0+1`).

## Feito
- Permissão de notificações e receptores de agendamento/boot no `AndroidManifest.xml`.
- `compileSdk = 37` e *core library desugaring* (exigidos por `flutter_local_notifications` 23).
- Nome de exibição "Terço" no Android e no iOS.
