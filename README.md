# Portfólio de desenvolvedor

Portfólio de desenvolvedor do João Carlos, feito em Flutter Web.

Site: https://jcsvg.github.io/portfolio-dev/

Mapa do Brasil com 16 projetos (cada cidade é um projeto) e link por projeto, por exemplo https://jcsvg.github.io/portfolio-dev/?projeto=cinetela.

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

As fontes Pixelify Sans, VT323 e DM Sans usam a SIL Open Font License 1.1 (`assets/fonts/PixelifySans-OFL.txt`, `assets/fonts/VT323-OFL.txt` e `assets/fonts/DMSans-OFL.txt`). Os ícones em `assets/icons/` vêm do Devicon, sob licença MIT (`assets/icons/Devicon-LICENSE.txt`).
