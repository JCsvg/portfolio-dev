# Portfólio de desenvolvedor

Portfólio de desenvolvedor do João Carlos, feito em Flutter Web.

Site: https://jcsvg.github.io/portfolio-dev/

Mapa com 18 projetos, Modo recrutador (lista direta com demos e currículo) e link por projeto, por exemplo https://jcsvg.github.io/portfolio-dev/?projeto=cinetela.

## Rodar localmente

```bash
flutter pub get
flutter run -d chrome
```

## Gerar o build

```bash
flutter build web --release --base-href /portfolio-dev/
```

O resultado fica em `build/web/`.

## Conteúdo

Textos, projetos, stack e contatos ficam em `lib/data/portfolio_data.dart`.

## Licenças de terceiros

As fontes Pixelify Sans e VT323 usam a SIL Open Font License 1.1 (`assets/fonts/PixelifySans-OFL.txt` e `assets/fonts/VT323-OFL.txt`). Os ícones em `assets/icons/` vêm do Devicon, sob licença MIT (`assets/icons/Devicon-LICENSE.txt`).
