# Portfólio de desenvolvedor

Portfólio de desenvolvedor do João Carlos, feito em Flutter Web.

Site: https://jcsvg.github.io/portfolio-dev/

Porto Ipê é uma cidade fictícia em pixel art com 17 projetos, um por prédio. O personagem anda pelas ruas até o projeto escolhido (clique, toque, setas ou a lista dos 17) e a descrição aparece ao lado do mapa (no celular, numa gaveta embaixo). Depois do mapa vêm o diário de missões, a ficha do personagem e o ponto de salvamento, com os contatos. Cada projeto tem link próprio, por exemplo https://jcsvg.github.io/portfolio-dev/?projeto=cinetela.

## Rodar localmente

```bash
flutter pub get
flutter run -d chrome
```

## Testar

```bash
flutter analyze
flutter test
```

`test/city_test.dart` confere que nenhum caminho do personagem passa por cima de um prédio.

## Gerar o build

```bash
flutter build web --release --base-href /portfolio-dev/
```

O resultado fica em `build/web/`.

## Conteúdo

Textos, projetos, stack e contatos ficam em `lib/data/portfolio_data.dart`. O mapa, os prédios, o personagem, as ações e as cenas do diário e do salvamento ficam em `lib/city/`, desenhados por código.

## Licenças de terceiros

As fontes Pixelify Sans, VT323 e DM Sans usam a SIL Open Font License 1.1 (`assets/fonts/PixelifySans-OFL.txt`, `assets/fonts/VT323-OFL.txt` e `assets/fonts/DMSans-OFL.txt`). Os ícones em `assets/icons/` vêm do Devicon, sob licença MIT (`assets/icons/Devicon-LICENSE.txt`).
