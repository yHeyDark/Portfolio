# Átrio e Carimbo: apps de memória, com código aberto

Portfólio de UX/UI e web design de Derik, com dois apps Android para baixar, usar e modificar.

**O código é open source, sob a [licença MIT](LICENSE).** Você pode usar, estudar, mudar e redistribuir, inclusive em projetos comerciais. Basta manter o aviso da licença.

| App | O que faz | Página | Baixar | Código |
|---|---|---|---|---|
| **Átrio** | Palácio da memória: guarde informações em lugares que você já conhece | [Ver](https://yheydark.github.io/portfolio/05-atrio/) | [APK 0.1.1](https://github.com/yHeyDark/portfolio/raw/main/05-atrio/atrio-0.1.1.apk) | [apps/atrio](apps/atrio) |
| **Carimbo** | Lembretes de remédio, consulta, treino, refeição e água | [Ver](https://yheydark.github.io/portfolio/04-carimbo/) | [APK 1.0.0](https://github.com/yHeyDark/portfolio/raw/main/04-carimbo/carimbo-1.0.0.apk) | [apps/carimbo](apps/carimbo) |

<p>
  <img src="05-atrio/telas/palacios.png" width="200" alt="Átrio: lista de palácios da memória">
  <img src="05-atrio/telas/percurso2.png" width="200" alt="Átrio: resposta revelada em um percurso">
  <img src="04-carimbo/telas/v2-caderneta.png" width="200" alt="Carimbo: caderneta da semana">
  <img src="04-carimbo/telas/v2-novo.png" width="200" alt="Carimbo: cadastro de uma consulta">
</p>

Portfólio completo: https://yheydark.github.io/portfolio/

## Instalar no Android

1. Baixe o APK pelo celular.
2. Abra o arquivo e autorize a instalação pelo navegador. O Android avisa porque o app não vem da Play Store.
3. No Carimbo, permita as notificações para receber os lembretes.

Os dois apps funcionam sem conta e guardam os dados só no celular. Desinstalar o app apaga os dados.

> **Carimbo é um protótipo.** Não use como único controle de remédios.

## Rodar o código

Os apps são feitos em [Flutter](https://docs.flutter.dev/get-started/install).

```bash
git clone https://github.com/yHeyDark/portfolio.git
cd portfolio/apps/atrio     # ou apps/carimbo
flutter pub get
flutter test
flutter run
```

Para gerar o APK: `flutter build apk --release`.

## Contribuir

Achou um problema ou tem uma ideia? Abra uma [issue](https://github.com/yHeyDark/portfolio/issues) ou envie um pull request.

## Pastas

- `apps/`: código dos dois apps
- `04-carimbo/` e `05-atrio/`: páginas dos projetos e APKs
- `01-grao-e-brasa/`, `02-fluxo/` e `03-atelier-norte/`: sites conceituais, de marcas fictícias

## Licenças de terceiros

As fontes Space Grotesk, Inter, Barlow Condensed, Atkinson Hyperlegible e Kalam usam a SIL Open Font License. O texto de cada uma está junto dos arquivos, em `apps/`.

Carimbo e as pesquisas do estudo de caso foram feitos com apoio de IA (Claude). O estudo descreve o que é hipótese, simulação e teste ainda a realizar.
