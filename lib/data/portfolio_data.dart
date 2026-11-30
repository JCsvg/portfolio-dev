import '../models/portfolio_models.dart';

/// Fonte única e editável de todo o conteúdo do portfólio.
///
/// TODO(JC): ajuste textos, links exatos dos repositórios e caminhos de imagem
/// em `assets/projects/` conforme for capturando telas dos projetos.
class PortfolioData {
  const PortfolioData._();

  static const ProfileData profile = ProfileData(
    brandMark: 'jc.dev',
    name: 'João Carlos',
    shortName: 'JC',
    roleHeadline: 'Desenvolvedor Full Stack.',
    terminalPrompt: 'jc@JCsvg:~\$ whoami',
    availabilityLabel:
        'Disponível para estágio flexível ou júnior em 2027 · Londrina, PR',
    location: 'Londrina, PR',
    email: 'jota.santos.correia@gmail.com',
    githubUrl: 'https://github.com/JCsvg',
    linkedinUrl: 'https://www.linkedin.com/in/jo%C3%A3o-carlos-09700719b/',
    lattesUrl: 'http://lattes.cnpq.br/8933955749860918',
    heroSummary:
        'Mestrando em Ciência da Computação na UEL. '
        'Construo aplicações web e mobile, do banco de dados à tela que o usuário vê.',
    aboutParagraphs: [
      'Sou João Carlos, chamado de JC. Concluo o bacharelado em Ciência da '
          'Computação na Universidade Estadual de Londrina (UEL) em dezembro '
          'de 2026 e pretendo iniciar o mestrado em 2027. Fiz parte da diretoria '
          'da Codifica, empresa júnior da UEL, de 2023 a 2025.',
      'No dia a dia trabalho de ponta a ponta: do back-end em PHP/Laravel, '
          'Python e PostgreSQL às interfaces web em React e mobile em Flutter. '
          'Também participo de pesquisa em otimização de código C/C++ com '
          'LLVM/RISC-V e desenvolvo meu TCC com 10 a 12 diretrizes de IHC para '
          'jogos de RPG voltadas a jogadores com TDAH.',
    ],
    codeCardLines: [
      CodeLineData(text: 'final dev = {'),
      CodeLineData(text: "  'nome': 'João Carlos (JC)',", highlightKey: 'nome'),
      CodeLineData(text: "  'cidade': 'Londrina, PR',", highlightKey: 'cidade'),
      CodeLineData(
        text: "  'formacao': 'CC · UEL (Dez/2026)',",
        highlightKey: 'formacao',
      ),
      CodeLineData(
        text: "  'stack': ['Laravel', 'React', 'Flutter', 'SQL', 'C/C++'],",
        highlightKey: 'stack',
      ),
      CodeLineData(text: "  'so': 'Arch Linux (Omarchy)',", highlightKey: 'so'),
      CodeLineData(
        text: "  'meta2027': 'Mestrado + estágio flexível ou júnior',",
        highlightKey: 'meta2027',
      ),
      CodeLineData(text: '};'),
    ],
  );

  static const List<MetricItem> metrics = [
    MetricItem(
      value: '270 h',
      label: 'Estágio GAIA GovLearn',
      detail: 'PHP 8.4, Laravel 13, React 19 e PostgreSQL 17 no AVA da UEL.',
    ),
    MetricItem(
      value: '2.085 h',
      label: 'PET Computação & Design',
      detail: 'Extensão universitária desde setembro de 2024 na UEL.',
    ),
    MetricItem(
      value: '55 telas',
      label: 'Aplicativo MOBIcode',
      detail: 'Interface em Flutter para mobilidade urbana em Londrina.',
    ),
    MetricItem(
      value: 'Dez/2026',
      label: 'Conclusão na UEL',
      detail: 'Ciência da Computação, nota 10,0 em TCC I e IA.',
    ),
  ];

  static const List<SkillCategory> skillCategories = [
    SkillCategory(
      title: 'Linguagens',
      skills: [
        'PHP',
        'Dart',
        'Python',
        'TypeScript',
        'C/C++',
        'Bash',
        'Ruby',
        'LaTeX',
      ],
    ),
    SkillCategory(
      title: 'Frameworks',
      skills: ['Rails', 'FastAPI', 'Flutter', 'React', 'Tailwind CSS'],
    ),
    SkillCategory(
      title: 'Banco de Dados',
      skills: ['PostgreSQL', 'Neo4j', 'MySQL'],
    ),
    SkillCategory(
      title: 'Ferramentas',
      skills: ['Git', 'LLVM', 'RISC-V', 'Linux', 'Docker'],
    ),
    SkillCategory(
      title: 'Conceitos',
      skills: [
        'POO',
        'SOLID',
        'Design Patterns',
        'Scrum/Kanban',
        'API RESTful',
      ],
    ),
  ];

  static const List<ExperienceItem> experiences = [
    ExperienceItem(
      role: 'Estágio em desenvolvimento full stack',
      organization: 'Departamento de Computação da UEL (GAIA GovLearn)',
      period: 'Set 2026 a Atual',
      badge: '270 h',
      bullets: [
        'Desenvolvo um ambiente virtual de aprendizagem para capacitação de servidores municipais (cursos, turmas, módulos, matrículas, submissões e boletim).',
        'Atuo do back-end em PHP 8.4 e Laravel 13 com PostgreSQL 17 às interfaces em React 19, TypeScript, Inertia e Tailwind.',
        'Entreguei a Fase 0 (segurança) e mantenho deploy com Docker Compose no Coolify e verificações de CI.',
      ],
      tags: [
        'PHP 8.4',
        'Laravel 13',
        'React 19',
        'TypeScript',
        'PostgreSQL 17',
      ],
    ),
    ExperienceItem(
      role: 'Pesquisa em otimização de código e compiladores',
      organization: 'UEL · Projeto Teiu (nº 14742)',
      period: 'Abr 2026 a Atual',
      badge: 'Pesquisa C/C++',
      bullets: [
        'Colaboro no projeto de otimização de código com casamento e reescrita de padrões (SMR) em C/C++ com foco em GEMM.',
        'Documento o toolchain LLVM/RISC-V com extensão matricial XMPE em relatórios técnicos e testes com QEMU e GDB.',
      ],
      tags: ['C/C++', 'LLVM', 'RISC-V', 'QEMU', 'Python/GDB'],
    ),
    ExperienceItem(
      role: 'PET Computação & Design',
      organization: 'ProPET / UEL',
      period: 'Set 2024 a Atual',
      badge: '2.085 h',
      bullets: [
        'Participei do desenvolvimento do MOBIcode, aplicativo de mobilidade urbana de Londrina com 55 telas em Flutter apresentado no Pró-Ensino 2025 e 2026.',
        'Colaborei na elaboração de apostila técnica de Python para leitores sem experiência prévia em programação.',
      ],
      tags: ['Flutter', 'Dart', 'Python', 'Extensão'],
    ),
  ];

  static const List<EducationItem> educationItems = [
    EducationItem(
      title: 'Bacharelado em Ciência da Computação',
      institution: 'Universidade Estadual de Londrina (UEL) · Londrina, PR',
      period: '2021 a Dez/2026',
      highlights: [
        'Último semestre pelo currículo 2020/1, com defesa do TCC entre novembro e dezembro de 2026.',
        'Maiores notas: Inteligência Artificial (10,0), Tópicos (10,0), TCC I (10,0), Sistemas Distribuídos (9,5), Engenharia de Software II (9,3) e IHC (9,0).',
        'TCC: proposta de 10 a 12 diretrizes de interface para jogos de RPG voltadas a jogadores com TDAH.',
      ],
    ),
    EducationItem(
      title: 'Cursos complementares e eventos científicos',
      institution: 'Certificados e apresentações acadêmicas',
      period: '2022 a 2026',
      highlights: [
        'Formação em Flutter na Udemy (140,5 h em 3 cursos: Flutter 5 em 1, Android/iOS e Flutter 2.0 Web, concluídos em out/2026).',
        'Introdução a Docker (Udemy) e Introdução a MySQL (Alfahelix).',
        'Apresentações no Pró-Ensino 2025 e 2026 (MOBIcode) e no EAIC 2026 (TCC).',
      ],
    ),
  ];

  // Cada projeto tem título, descrição, stack, foto e link. Projeto sem foto
  // usa a ilustração de `visualKind`. Com `gallery` vazia, a janela mostra a
  // capa (`imageAsset`) inteira.
  static const List<ProjectItem> projects = [
    ProjectItem(
      id: 'cinetela',
      title: 'CineTela',
      category: ProjectCategory.fullStack,
      summary:
          'Sistema de venda de ingressos de cinema, da escolha do filme e da sessão '
          'até o assento, a lanchonete e o pagamento. O banco grava cada pedido numa '
          'transação e não deixa vender o mesmo assento duas vezes.',
      techStack: [
        'PHP 8.4',
        'React 19',
        'TypeScript',
        'Vite',
        'PostgreSQL 18',
        'Docker',
      ],
      visualKind: ProjectVisualKind.cinemaSeats,
      imageAsset: 'assets/projects/cinetela-home.webp',
      gallery: [
        (
          asset: 'assets/projects/cinetela-home.webp',
          caption: 'Filmes em cartaz',
        ),
        (
          asset: 'assets/projects/cinetela-filme.webp',
          caption: 'Sessões do filme',
        ),
        (
          asset: 'assets/projects/cinetela-assentos.webp',
          caption: 'Escolha de assentos',
        ),
        (
          asset: 'assets/projects/cinetela-lanchonete.webp',
          caption: 'Lanchonete',
        ),
      ],
      repoUrl: 'https://github.com/JCsvg/cinetela',
      liveUrl: 'https://jcsvg.github.io/cinetela/',
    ),
    ProjectItem(
      id: 'mobicode',
      title: 'MOBIcode',
      category: ProjectCategory.mobile,
      summary:
          'App de mobilidade urbana para o transporte coletivo de Londrina, feito em '
          'equipe no PET e apresentado no Pró-Ensino 2025 e 2026. Fiz o app em Flutter '
          'a partir do protótipo no Figma e escrevi a especificação do banco de dados.',
      techStack: [
        'Flutter',
        'Dart',
        'signals',
        'HTTP',
        'Spring Boot',
        'PostgreSQL',
      ],
      visualKind: ProjectVisualKind.mobileScreens,
      imageAsset: 'assets/projects/mobicode-capa.webp',
      repoUrl: 'https://github.com/PET-CODE-UEL/mobicode',
    ),
    ProjectItem(
      id: 'sdwb',
      title: 'SDWB · Quadro Branco Distribuído',
      category: ProjectCategory.mobile,
      summary:
          'Quadro branco em que os participantes de uma sala desenham juntos, com os '
          'traços indo direto de um computador para os outros. Foi feito para a '
          'disciplina de Sistemas Distribuídos, usa relógios de Lamport e troca o '
          'coordenador quando ele sai.',
      techStack: [
        'Flutter',
        'Dart',
        'signals',
        'Python',
        'Sockets TCP',
        'Docker',
      ],
      visualKind: ProjectVisualKind.p2pWhiteboard,
      gallery: [
        (asset: 'assets/projects/sdwb-sala.webp', caption: 'Criação da sala'),
        (
          asset: 'assets/projects/sdwb-quadro.webp',
          caption: 'Quadro branco compartilhado',
        ),
      ],
      repoUrl: 'https://github.com/JCsvg/quadro-branco',
    ),
    ProjectItem(
      id: 'surveys-so',
      title: 'Integração de Surveys Stack Overflow',
      category: ProjectCategory.dataSql,
      summary:
          'Trabalho de Banco de Dados 2 que integra as pesquisas de desenvolvedores do '
          'Stack Overflow de 2023 a 2025 num esquema normalizado no PostgreSQL. Funções '
          'e triggers em PL/pgSQL fazem a carga e mantêm a integração atualizada.',
      techStack: ['PostgreSQL 18', 'PL/pgSQL', 'SQL', 'Docker', 'mise'],
      visualKind: ProjectVisualKind.databaseSchema,
      imageAsset: 'assets/projects/surveys.webp',
    ),
    ProjectItem(
      id: 'alpr',
      title: 'Reconhecedor de Placas (ALPR)',
      category: ProjectCategory.systems,
      summary:
          'Sistema que localiza a placa na foto de um veículo, identifica se ela é '
          'Antiga ou Mercosul e lê os caracteres. É o trabalho final de Processamento '
          'de Imagens, com a detecção feita só por técnicas clássicas, sem deep '
          'learning.',
      techStack: ['Python', 'OpenCV', 'NumPy', 'Tesseract', 'pytest'],
      visualKind: ProjectVisualKind.licensePlate,
      imageAsset: 'assets/projects/alpr-placa.webp',
      gallery: [
        (
          asset: 'assets/projects/alpr-placa.webp',
          caption: 'Placa localizada na foto',
        ),
        (
          asset: 'assets/projects/alpr-etapas.webp',
          caption: 'Etapas do reconhecimento',
        ),
      ],
      repoUrl: 'https://github.com/JCsvg/crUEL_PDI_Reconhedor_de_Placas',
    ),
    ProjectItem(
      id: 'spark-clima',
      title: 'Análise Climática com Apache Spark',
      category: ProjectCategory.dataSql,
      summary:
          'Análise feita em dupla que cruza séries históricas de temperatura e de '
          'emissões de CO2 num cluster Apache Spark em Docker. Minha parte foi a sessão '
          'Spark, a limpeza dos dados (ETL) e as quatro primeiras perguntas.',
      techStack: ['Python', 'PySpark 4.1', 'Docker', 'Jupyter', 'matplotlib'],
      visualKind: ProjectVisualKind.sparkPipeline,
      imageAsset: 'assets/projects/spark-clima.webp',
      repoUrl: 'https://github.com/JCsvg/spark-analise-climatica',
    ),
    ProjectItem(
      id: 'controle-estoque',
      title: 'Controle de Estoque',
      category: ProjectCategory.dataSql,
      summary:
          'Sistema de terminal em Python que controla o estoque de uma loja, com preço '
          'de custo, preço de venda e quantidade de cada produto no MySQL. A venda só '
          'passa se houver saldo, baixa o estoque na hora e gera um recibo com data.',
      techStack: ['Python', 'MySQL', 'SQL', 'mysql-connector'],
      visualKind: ProjectVisualKind.databaseSchema,
      imageAsset: 'assets/projects/estoque-capa.webp',
      gallery: [
        (
          asset: 'assets/projects/estoque-menu.webp',
          caption: 'Menu e tabela do estoque',
        ),
        (
          asset: 'assets/projects/estoque-vendas.webp',
          caption: 'Vendas com cliente, vendedor e produto',
        ),
        (
          asset: 'assets/projects/estoque-vendedor.webp',
          caption: 'Vendas de um vendedor',
        ),
      ],
      repoUrl: 'https://github.com/JCsvg/Projeto-BD',
    ),
    ProjectItem(
      id: 'sistema-solar',
      title: 'Simulador do Sistema Solar',
      category: ProjectCategory.systems,
      summary:
          'Simulação 3D do Sistema Solar com planetas texturizados, órbitas e câmera '
          'livre controlada pelo teclado. Foi um exercício da disciplina de Computação '
          'Gráfica, escrito em Python sobre o OpenGL.',
      techStack: ['Python', 'Pygame', 'PyOpenGL', 'NumPy'],
      visualKind: ProjectVisualKind.solarSystem,
      imageAsset: 'assets/projects/sistema-solar.webp',
      repoUrl: 'https://github.com/JCsvg/crUEL-Computacao_Grafica',
    ),
    ProjectItem(
      id: 'medieval-fighters',
      title: 'Medieval Fighters',
      category: ProjectCategory.systems,
      summary:
          'Jogo de luta 2D para dois jogadores no mesmo teclado, em que um Necromante '
          'enfrenta um Cavaleiro em rounds com placar. Fiz o jogo em Python para o PET '
          'CODE da UEL.',
      techStack: ['Python', 'pygame', 'PyInstaller'],
      visualKind: ProjectVisualKind.fightingGame,
      imageAsset: 'assets/projects/medieval-ataque.webp',
      gallery: [
        (
          asset: 'assets/projects/medieval-ataque.webp',
          caption: 'Ataque do Necromante',
        ),
        (
          asset: 'assets/projects/medieval-magia.webp',
          caption: 'Pulo com magia',
        ),
        (
          asset: 'assets/projects/medieval-cavaleiro.webp',
          caption: 'Golpe do Cavaleiro',
        ),
      ],
      repoUrl:
          'https://github.com/PET-CODE-UEL/jogos-pet/tree/main/medieval-fighters',
    ),
  ];

  static const resumeFile = 'Joao-Carlos-Curriculo.pdf';

  static const List<ContactItem> contacts = [
    ContactItem(
      label: 'E-mail',
      value: 'jota.santos.correia@gmail.com',
      actionLabel: 'Enviar e-mail',
      url: 'mailto:jota.santos.correia@gmail.com',
      copyableValue: 'jota.santos.correia@gmail.com',
    ),
    ContactItem(
      label: 'GitHub',
      value: 'github.com/JCsvg',
      actionLabel: 'Ver repositórios',
      url: 'https://github.com/JCsvg',
    ),
    ContactItem(
      label: 'LinkedIn',
      value: 'Perfil',
      actionLabel: 'Conectar',
      url: 'https://www.linkedin.com/in/jo%C3%A3o-carlos-09700719b/',
    ),
    ContactItem(
      label: 'Currículo',
      value: 'Currículo em PDF',
      actionLabel: 'Baixar currículo',
      url: resumeFile,
    ),
    ContactItem(
      label: 'Currículo Lattes',
      value: 'CNPq · 8933955749860918',
      actionLabel: 'Abrir Lattes',
      url: 'http://lattes.cnpq.br/8933955749860918',
      copyableValue: '8933955749860918',
    ),
  ];
}
