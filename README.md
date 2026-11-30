# Portfólio de desenvolvedor

Portfólio de desenvolvedor do João Carlos, feito em Flutter Web.

Site: https://jcsvg.github.io/portfolio-dev/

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

As fontes DM Sans e IBM Plex Mono usam a SIL Open Font License 1.1 (`assets/fonts/DMSans-OFL.txt` e `assets/fonts/IBMPlexMono-OFL.txt`). Os ícones em `assets/icons/` vêm do Devicon, sob licença MIT (`assets/icons/Devicon-LICENSE.txt`).
