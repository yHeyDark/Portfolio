# Carimbo (Flutter)

App de lembretes em que cumprir é carimbar. Versão 2 do [estudo de caso](https://yheydark.github.io/portfolio/04-carimbo/). Código aberto, sob a licença MIT.

- `lib/dados.dart`: lembretes, carimbos, regras e gravação no aparelho
- `lib/avisos.dart`: notificações na hora e reforço 10 minutos depois
- `lib/visual.dart`: cores, tema e componentes (Carimbo, Marca, Capa)
- `lib/telas.dart`: Boas-vindas, Hoje, Alerta, Caderneta, Família, Ajustes e Novo lembrete

```
flutter test
flutter build apk --release --target-platform android-arm64,android-arm
```

O APK usa a chave de depuração. Para a Play Store, crie uma chave própria.
Família é só uma prévia: nada é enviado, porque não há servidor.
