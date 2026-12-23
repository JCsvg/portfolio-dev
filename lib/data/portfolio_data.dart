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
    roleHeadline: 'Dev Full Stack Jr',
    terminalPrompt: 'jc@JCsvg:~\$ whoami',
    availabilityLabel: 'Estou procurando estágio ou vaga júnior com horário flexível em Londrina ou home office.',
    location: 'Londrina, PR',
    email: 'jota.santos.correia@gmail.com',
    githubUrl: 'https://github.com/JCsvg',
    linkedinUrl: 'https://www.linkedin.com/in/jcsvg/',
    lattesUrl: 'http://lattes.cnpq.br/8933955749860918',
    heroSummary:
        'Mestrando em Ciência da Computação na UEL. '
        'Construo aplicações web e mobile, do banco de dados à tela que o usuário vê.',
    aboutParagraphs: [
      'Sou João Carlos (JC). Concluí Ciência da Computação na UEL em dezembro '
          'de 2026, com um TCC de diretrizes de IHC para jogos de RPG. No mestrado, '
          'também na UEL, continuo essa pesquisa e trabalho na aplicação das '
          'diretrizes, na linha Metodologias e Técnicas de Computação.',
      'Presidi a Codifica, empresa júnior da UEL, de 2023 a 2025, e estive na '
          'diretoria do centro acadêmico em toda a graduação. Fui membro do PET '
          'Computação & Design de 2024 a 2026 e hoje sou colaborador. Nas horas '
          'livres, procuro criar/estudar alguns jogos e estudar game design.',
    ],
    codeCardLines: [
      CodeLineData(text: 'final dev = {'),
      CodeLineData(text: "  'nome': 'João Carlos (JC)',", highlightKey: 'nome'),
      CodeLineData(text: "  'cidade': 'Londrina, PR',", highlightKey: 'cidade'),
      CodeLineData(
        text: "  'formacao': 'Bacharel CC (2026) · Mestrando UEL',",
        highlightKey: 'formacao',
      ),
      CodeLineData(
        text: "  'foco': ['web', 'mobile', 'banco de dados'],",
        highlightKey: 'foco',
      ),
      CodeLineData(text: '};'),
    ],
  );

  static const List<MetricItem> metrics = [
    MetricItem(
      value: '2 anos',
      label: 'Presidente da Codifica',
      detail: 'Empresa júnior da UEL, de 2023 a 2025.',
    ),
    MetricItem(
      value: 'Desde 2024',
      label: 'PET Computação & Design',
      detail: 'Membro até 2026, hoje colaborador.',
    ),
    MetricItem(
      value: '2027',
      label: 'Mestrado na UEL',
      detail: 'Linha Metodologias e Técnicas de Computação.',
    ),
    MetricItem(
      value: '2026',
      label: 'Bacharel em Ciência da Computação',
      detail: 'UEL, com TCC em diretrizes de IHC para jogos de RPG.',
    ),
  ];

  static const List<SkillCategory> skillCategories = [
    SkillCategory(
      title: 'Linguagens',
      skills: [
        'PHP',
        'Java',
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
      title: 'Frameworks/Bibliotecas',
      skills: [
        'Rails',
        'Spring Boot',
        'FastAPI',
        'Flutter',
        'React',
        'Tailwind CSS',
        'Pygame',
      ],
    ),
    SkillCategory(
      title: 'Banco de Dados',
      skills: ['PostgreSQL', 'Neo4j', 'MySQL'],
    ),
    SkillCategory(title: 'Ferramentas', skills: ['Git', 'Linux', 'Docker']),
    SkillCategory(
      title: 'Testes e CI/CD',
      skills: ['GitHub Actions', 'Pytest'],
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
      organization: 'Departamento de Computação da UEL · AVA (GAIA GovLearn)',
      period: '2026',
      badge: 'Estágio',
      bullets: [
        'Desenvolvi partes de um ambiente virtual de aprendizagem para a capacitação de servidores públicos municipais, com cursos, turmas, matrículas, submissões e boletim.',
        'Trabalhei do banco de dados às interfaces web, com regras de negócio no back-end e telas em React.',
      ],
      tags: ['React', 'TypeScript', 'PostgreSQL', 'PHP', 'Docker'],
    ),
    ExperienceItem(
      role: 'Estágio na Eldorado',
      organization: 'Otimização de Código com Casamento e Reescrita de Padrões',
      period: '2026',
      badge: 'Estágio',
      bullets: [
        'Participei de um projeto que busca fazer a ferramenta SMR reescrever código C/C++ para acelerar programas, por exemplo trocando uma multiplicação de matrizes comum por uma função de biblioteca especializada.',
        'Construí versões em C e com intrinsics dos kernels de uma biblioteca de matrizes, que partia de código em assembly.',
        'Desenvolvi e alterei instruções de baixo nível para operações com matrizes, como leitura e escrita na memória com deslocamento, e documentei o uso em guias técnicos.',
        'Montei, com apoio de agentes de programação, pipelines de testes em scripts locais que geram casos, comparam o resultado obtido com o esperado e apontam as falhas.',
      ],
      tags: ['C/C++', 'Python', 'Bash', 'Testes'],
    ),
    ExperienceItem(
      role: 'PET Computação & Design',
      organization: 'ProPET / UEL',
      period: '2024 a Atual',
      badge: 'Bolsista/Colaborador',
      bullets: [
        'Fui membro até 2026 e sigo como colaborador durante o mestrado.',
        'Participei do desenvolvimento do MOBIcode, aplicativo em Flutter de mobilidade urbana para Londrina.',
        'Ajudei a escrever artigos do grupo e fui autor de alguns.',
        'Colaborei na apostila de Python do grupo.',
      ],
      tags: ['Flutter', 'Dart', 'Python', 'Extensão'],
    ),
    ExperienceItem(
      role: 'Empresa júnior da UEL',
      organization: 'Presidente da Codifica',
      period: '2023 a 2025',
      badge: 'Gestão',
      bullets: [
        'Ajudei na capacitação de novos membros com um curso de Flutter que criei.',
        'Liderei a administração e a reestruturação da empresa.',
      ],
      tags: ['Gestão', 'Empresa júnior', 'Flutter'],
    ),
  ];

  static const List<EducationItem> educationItems = [
    EducationItem(
      title: 'Mestrado em Ciência da Computação',
      institution: 'Universidade Estadual de Londrina (UEL) · Londrina, PR',
      period: '2027 a Atual',
      highlights: [
        'Linha de pesquisa Metodologias e Técnicas de Computação.',
        'Continuo a pesquisa do TCC sobre diretrizes de IHC para jogos de RPG e trabalho na aplicação delas.',
      ],
    ),
    EducationItem(
      title: 'Bacharelado em Ciência da Computação',
      institution: 'Universidade Estadual de Londrina (UEL) · Londrina, PR',
      period: '2021 a 2026',
      highlights: ['TCC: diretrizes de IHC para jogos de RPG.'],
    ),
    EducationItem(
      title: 'Certificações',
      institution: 'Udemy',
      period: '',
      highlights: [
        'Flutter na Udemy: Flutter 5 em 1, Flutter Android/iOS e Flutter 2.0 Web.',
        'Introdução a Docker (Udemy).',
        'Introdução a MySQL (Udemy).',
      ],
    ),
  ];

  // Cada projeto tem título, descrição, stack, foto e link. Projeto sem foto
  // usa a ilustração de `visualKind`. Com `gallery` vazia, a prévia mostra a
  // capa (`imageAsset`) inteira.
  static const List<ProjectItem> projects = [
    ProjectItem(
      id: 'cinetela',
      subtitle: 'Ingressos de cinema, do filme ao pagamento',
      status: 'Concluído',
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
      id: 'pizzaria',
      subtitle: 'Pedidos para retirada com vagas por horário',
      title: "Papa's Pizza",
      status: 'Concluído',
      category: ProjectCategory.fullStack,
      summary: 'Pizzas com bordas e adicionais, agendamento de retirada e painel da cozinha.',
      techStack: ['Ruby on Rails', 'Flutter Web', 'PostgreSQL', 'Docker'],
      visualKind: ProjectVisualKind.p2pWhiteboard,
      imageAsset: 'assets/projects/pizzaria-v3-inicio.webp',
      gallery: [
        (
          asset: 'assets/projects/pizzaria-v3-inicio.webp',
          caption: 'Cardápio e horários',
        ),
        (
          asset: 'assets/projects/pizzaria-v3-detalhe.webp',
          caption: 'Bordas e adicionais',
        ),
        (
          asset: 'assets/projects/pizzaria-v3-mobile.webp',
          caption: 'Montagem no celular',
        ),
      ],
      repoUrl: 'https://github.com/JCsvg/pizzaria',
    ),
    ProjectItem(
      id: 'ensalamento',
      subtitle: 'Grade de salas com controle de conflitos',
      title: 'Campus: Software de Ensalamento',
      status: 'Concluído',
      category: ProjectCategory.fullStack,
      summary: 'Grade semanal, busca de salas livres e realocação de aulas com controle de conflitos de sala e professor.',
      techStack: ['FastAPI', 'React', 'TypeScript', 'PostgreSQL', 'Docker'],
      visualKind: ProjectVisualKind.p2pWhiteboard,
      imageAsset: 'assets/projects/ensalamento-v3-inicio.webp',
      gallery: [
        (
          asset: 'assets/projects/ensalamento-v3-inicio.webp',
          caption: 'Semana da sala B-201',
        ),
        (
          asset: 'assets/projects/ensalamento-v3-detalhe.webp',
          caption: 'Detalhes da aula',
        ),
        (
          asset: 'assets/projects/ensalamento-v3-mobile.webp',
          caption: 'Consulta no celular',
        ),
      ],
      repoUrl: 'https://github.com/JCsvg/ensalamento',
    ),
    ProjectItem(
      id: 'gerenciador-de-tarefas',
      subtitle: 'Quadro de tarefas com prazo e prioridade',
      title: 'Ritmo - Gerenciador de tarefas',
      status: 'Concluído',
      category: ProjectCategory.fullStack,
      summary: 'Agenda por prazo e quadro de tarefas por etapa, filtros de prazo e prioridade e proteção contra edições simultâneas.',
      techStack: ['Ruby on Rails', 'TypeScript', 'Tailwind CSS', 'PostgreSQL'],
      visualKind: ProjectVisualKind.p2pWhiteboard,
      imageAsset: 'assets/projects/gerenciador-de-tarefas-v3-inicio.webp',
      gallery: [
        (
          asset: 'assets/projects/gerenciador-de-tarefas-v3-inicio.webp',
          caption: 'Agenda por prazo',
        ),
        (
          asset: 'assets/projects/gerenciador-de-tarefas-v3-detalhe.webp',
          caption: 'Quadro de tarefas',
        ),
        (
          asset: 'assets/projects/gerenciador-de-tarefas-v3-mobile.webp',
          caption: 'Agenda no celular',
        ),
      ],
      repoUrl: 'https://github.com/JCsvg/gerenciador-de-tarefas',
    ),
    ProjectItem(
      id: 'mobicode',
      subtitle: 'Transporte coletivo de Londrina, feito no PET',
      status: 'Concluído',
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
      subtitle: 'Desenho colaborativo ponto a ponto',
      discipline: 'Sistemas Distribuídos',
      status: 'Concluído',
      title: 'SDWB · Quadro Branco Distribuído',
      category: ProjectCategory.systems,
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
      imageAsset: 'assets/projects/sdwb-dupla.webp',
      gallery: [
        (asset: 'assets/projects/sdwb-inicio.webp', caption: 'Tela inicial'),
        (asset: 'assets/projects/sdwb-sala.webp', caption: 'Criação da sala'),
        (
          asset: 'assets/projects/sdwb-quadro.webp',
          caption: 'Quadro branco compartilhado',
        ),
        (
          asset: 'assets/projects/sdwb-dupla.webp',
          caption: 'Desenho sincronizado entre dois participantes',
        ),
        (
          asset: 'assets/projects/sdwb-notificacoes.webp',
          caption: 'Entrada de um participante na sala',
        ),
      ],
      repoUrl: 'https://github.com/JCsvg/quadro-branco',
    ),
    ProjectItem(
      id: 'surveys-so',
      subtitle: 'Três anos de pesquisa num só banco',
      discipline: 'Banco de Dados II',
      status: 'Concluído',
      title: 'Integração de Surveys Stack Overflow',
      category: ProjectCategory.dataSql,
      summary: 'Integrei as pesquisas de 2023 a 2025 no PostgreSQL. O painel permite comparar linguagens e modalidades de trabalho por ano e área de atuação.',
      techStack: ['PostgreSQL 18', 'PL/pgSQL', 'SQL', 'Docker', 'TypeScript'],
      visualKind: ProjectVisualKind.databaseSchema,
      imageAsset: 'assets/projects/surveys.webp',
      gallery: [
        (
          asset: 'assets/projects/surveys-painel.webp',
          caption: 'Linguagens e modalidades por ano e área',
        ),
      ],
      repoUrl: 'https://github.com/JCsvg/stackoverflow-survey-dashboard',
    ),
    ProjectItem(
      id: 'alpr',
      subtitle: 'Lê placas sem usar deep learning',
      discipline: 'Processamento de Imagens',
      status: 'Concluído',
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
      subtitle: 'Temperaturas e CO₂ com PySpark',
      discipline: 'Sistemas Distribuídos',
      status: 'Concluído',
      title: 'Análise Climática com Apache Spark',
      category: ProjectCategory.dataSql,
      summary: 'Análise em dupla de temperaturas e emissões de CO₂. Trabalhei na sessão Spark, na limpeza dos dados e nas quatro primeiras perguntas. O painel permite comparar países e períodos.',
      techStack: [
        'Python',
        'PySpark 4.1',
        'Docker',
        'Jupyter',
        'matplotlib',
        'TypeScript',
      ],
      visualKind: ProjectVisualKind.sparkPipeline,
      imageAsset: 'assets/projects/spark-clima.webp',
      gallery: [
        (
          asset: 'assets/projects/spark-clima-painel.webp',
          caption: 'Temperatura e emissões anuais',
        ),
      ],
      repoUrl: 'https://github.com/JCsvg/spark-climate-dashboard',
    ),
    ProjectItem(
      id: 'controle-estoque',
      subtitle: 'Venda de licenças numa única transação',
      discipline: 'Banco de Dados I',
      status: 'Concluído',
      title: 'Controle de Estoque',
      category: ProjectCategory.dataSql,
      summary: 'Painel de licenças de software com busca e registro de vendas. A API em FastAPI grava a compra, o pagamento e a baixa de estoque em uma única transação no MySQL.',
      techStack: ['FastAPI', 'MySQL', 'TypeScript', 'pytest'],
      visualKind: ProjectVisualKind.databaseSchema,
      imageAsset: 'assets/projects/estoque-capa.webp',
      gallery: [
        (
          asset: 'assets/projects/estoque-menu.webp',
          caption: 'Estoque de licenças',
        ),
        (
          asset: 'assets/projects/estoque-vendas.webp',
          caption: 'Vendas com cliente, vendedor e produto',
        ),
      ],
      repoUrl: 'https://github.com/JCsvg/software-store-api',
    ),
    ProjectItem(
      id: 'catalogo-neo4j',
      subtitle: 'Filmes, elenco e avaliações em grafo',
      discipline: 'Banco de Dados II',
      repoUrl: 'https://github.com/JCsvg/BD2T2',
      title: 'Catálogo de Filmes com Neo4j',
      status: 'Concluído',
      category: ProjectCategory.dataSql,
      summary: 'Catálogo de filmes com filtros por título, gênero e ano. A API consulta no Neo4j as relações entre filmes, elenco e avaliações.',
      techStack: ['Neo4j', 'Cypher', 'FastAPI', 'TypeScript'],
      visualKind: ProjectVisualKind.databaseSchema,
      imageAsset: 'assets/projects/filmes.webp',
      gallery: [
        (
          asset: 'assets/projects/filmes-painel.webp',
          caption: 'Catálogo de 9.125 filmes',
        ),
      ],
    ),
    ProjectItem(
      id: 'tormenta20',
      subtitle: 'Consulta aos dados do sistema de RPG',
      title: 'Tormenta20 API',
      status: 'Em andamento',
      category: ProjectCategory.dataSql,
      summary: 'Estou organizando os dados do livro para desenvolver uma API de consulta de Tormenta20.',
      techStack: ['Python', 'FastAPI', 'SQL'],
      visualKind: ProjectVisualKind.databaseSchema,
    ),
    ProjectItem(
      id: 'mao-amiga',
      subtitle: 'Aproxima voluntários e ONGs',
      discipline: 'Engenharia de Software e Interação Humano-Computador',
      repoUrl: 'https://github.com/JCsvg/mao-amiga',
      title: 'Mão Amiga',
      category: ProjectCategory.mobile,
      status: 'Concluído',
      summary: 'Aplicativo Flutter para aproximar voluntários e organizações. O protótipo de IHC permite acompanhar publicações, descobrir ONGs e consultar eventos com dois perfis de demonstração.',
      techStack: ['Flutter', 'Dart', 'Signals'],
      visualKind: ProjectVisualKind.mobileScreens,
      imageAsset: 'assets/projects/mao-amiga.webp',
      gallery: [
        (
          asset: 'assets/projects/mao-feed.webp',
          caption: 'Publicações de organizações',
        ),
        (
          asset: 'assets/projects/mao-login.webp',
          caption: 'Acesso ao aplicativo',
        ),
      ],
    ),
    ProjectItem(
      id: 'cubix',
      title: 'Cubix',
      subtitle: 'Cubo mágico 3D passo a passo',
      status: 'Concluído',
      category: ProjectCategory.systems,
      summary:
          'Escolha a cor do topo e da frente, pinte as faces do cubo mágico 3×3 '
          'e aperte Espaço para avançar um movimento por vez na solução de Kociemba.',
      techStack: ['TypeScript', 'React', 'Three.js', 'cubejs', 'Vite'],
      visualKind: ProjectVisualKind.cube,
      imageAsset: 'assets/projects/cubix.png',
      liveUrl: 'https://jcsvg.github.io/cubix/',
      repoUrl: 'https://github.com/JCsvg/cubix',
    ),
    ProjectItem(
      id: 'sistema-solar',
      subtitle: 'Planetas, órbitas e câmera livre',
      discipline: 'Computação Gráfica',
      status: 'Concluído',
      title: 'Simulador do Sistema Solar',
      category: ProjectCategory.systems,
      summary:
          'Simulação 3D do Sistema Solar com planetas texturizados, órbitas e câmera '
          'livre controlada pelo teclado. Foi um exercício da disciplina de Computação '
          'Gráfica, escrito em Python sobre o OpenGL.',
      techStack: ['Python', 'Pygame', 'PyOpenGL', 'NumPy'],
      visualKind: ProjectVisualKind.solarSystem,
      imageAsset: 'assets/projects/sistema-solar.webp',
      gallery: [
        (asset: 'assets/projects/solar-inicio.webp', caption: 'Tela inicial'),
        (
          asset: 'assets/projects/solar-controles.webp',
          caption: 'Controles da simulação',
        ),
        (
          asset: 'assets/projects/solar-sistema.webp',
          caption: 'Planetas e órbitas',
        ),
        (
          asset: 'assets/projects/sistema-solar.webp',
          caption: 'Simulação em 3D',
        ),
      ],
      repoUrl: 'https://github.com/JCsvg/crUEL-Computacao_Grafica',
    ),
    ProjectItem(
      id: 'chat-online-tcp-udp',
      subtitle: 'Conversa entre dois computadores',
      title: 'Chat Online TCP/UDP',
      discipline: 'Redes I',
      status: 'Concluído',
      category: ProjectCategory.systems,
      summary: 'Chat entre dois computadores via TCP/IP e UDP.',
      techStack: ['Python', 'Pygame', 'Sockets', 'TCP', 'UDP'],
      visualKind: ProjectVisualKind.p2pWhiteboard,
      imageAsset: 'assets/projects/chat-tcp-6a884218.webp',
      gallery: [
        (asset: 'assets/projects/chat-entrada.webp', caption: 'Criar sala'),
        (
          asset: 'assets/projects/chat-tcp-6a884218.webp',
          caption: 'Conversa por TCP',
        ),
        (
          asset: 'assets/projects/chat-udp-cb5db13c.webp',
          caption: 'Conversa por UDP',
        ),
      ],
      repoUrl: 'https://github.com/JCsvg/chat-online-tcp-udp',
    ),
    ProjectItem(
      id: 'medieval-fighters',
      subtitle: 'Luta 2D para dois no mesmo teclado',
      status: 'Em revisão',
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
          asset: 'assets/projects/medieval-menu.webp',
          caption: 'Tela inicial e controles dos dois jogadores',
        ),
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
      repoUrl: 'https://github.com/PET-CODE-UEL/jogos-pet/tree/main/medieval-fighters',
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
      url: 'https://www.linkedin.com/in/jcsvg/',
    ),
    ContactItem(
      label: 'Currículo',
      value: 'Currículo em PDF',
      actionLabel: 'Baixar currículo',
      url: resumeFile,
      copyableValue: 'https://drive.google.com/drive/folders/1dnWTi9xU_duKTdjhHuw6HDTk7UQTXH-P?usp=sharing',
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
