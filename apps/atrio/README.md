# Átrio (Flutter)

Código aberto, sob a licença MIT.

App de palácio da memória (método de loci). Versão 0.1.1, tema amarelo.

- O usuário informa **só o nome** na primeira abertura.
- Tudo é salvo **no próprio celular** (`shared_preferences`, um JSON só). Sem internet, sem conta.
- Telas: Onboarding · Palácios · Editor (estações reordenáveis) · Estação · Percurso · Revisar · Progresso.

## Rodar

```bash
flutter pub get
flutter run
```

Este repositório inclui só a pasta do Android. Para outras plataformas: `flutter create --org br.atrio --project-name atrio .`

Testes: `flutter test`.

As fontes (Space Grotesk + Inter) ficam em `assets/google_fonts/` e o pacote `google_fonts` as usa direto do app, sem internet.
Ao usar um peso novo, inclua o `.ttf` dele nessa pasta.

## Estrutura

```
lib/
  main.dart        raiz: onboarding se não há nome, senão o app
  theme.dart       cores (AC) e tema, versão amarela
  models.dart      Station, Palace, ReviewLog
  store.dart       AtrioStore (ChangeNotifier + armazenamento local) e AtrioScope
  widgets.dart     AccentCard, PlainCard, PillChip, TwoWeightTitle...
  screens/         uma tela por arquivo
```

## Preparado para o próximo passo (email e senha)

- O JSON salvo tem um bloco `user` (hoje `{name}`), pronto para receber `email` e dados de conta.
- Toda leitura/escrita passa pelo `AtrioStore`. Para ligar a um backend, troque `_read`/`_persist`
  por chamadas à API; as telas não mudam.
- **Nunca guarde a senha no celular.** Quando houver cadastro, o servidor guarda o hash e o app guarda só o token de sessão,
  em `flutter_secure_storage`.

## Fora desta versão

Foto, áudio e desenho nas estações; revisão espaçada (agenda de revisões); notificações; login.
