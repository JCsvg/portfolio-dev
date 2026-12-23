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
        'O sistema é uma plataforma onde servidores municipais fazem cursos de capacitação: entram em uma turma, estudam os módulos, respondem questionários e recebem certificado.',
        'Nos questionários, cada tentativa guarda uma cópia das questões e do gabarito. As objetivas são corrigidas na hora, e as abertas e os PDFs vão para o professor.',
        'O boletim junta as notas em uma média ponderada por turma e por módulo, usa a melhor tentativa e define quem foi aprovado.',
        'Os cursos podem formar trilhas: o próximo só libera quando o anterior é concluído, e o servidor confere essa regra antes da matrícula.',
        'O certificado sai em PDF com um código assinado (HMAC-SHA256), que qualquer pessoa confere em uma página pública para saber se é verdadeiro.',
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
        'Participei do desenvolvimento do MOBIcode, app de mobilidade urbana para Londrina.',
        'Apresentei o MOBIcode no Pró-Ensino 2025 e 2026.',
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
        'Presidi por dois anos a empresa júnior de tecnologia da UEL.',
        'Liderei a administração e a reestruturação da empresa.',
        'Cuidei da gestão da equipe e da organização dos processos internos.',
        'Criei um curso de Flutter e usei na capacitação de novos membros.',
        'Acompanhei a parte técnica dos projetos para clientes, com foco em Flutter.',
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
        'Estou cursando o mestrado em Ciência da Computação na UEL.',
        'A linha de pesquisa é Metodologias e Técnicas de Computação.',
        'Continuo a pesquisa do TCC sobre diretrizes de IHC para jogos de RPG.',
        'Meu trabalho agora é na aplicação dessas diretrizes.',
      ],
    ),
    EducationItem(
      title: 'Bacharelado em Ciência da Computação',
      institution: 'Universidade Estadual de Londrina (UEL) · Londrina, PR',
      period: '2021 a 2026',
      highlights: [
        'Programação e algoritmos: estruturas de dados, orientação a objetos e complexidade.',
        'Sistemas: arquitetura de computadores, sistemas operacionais, redes e sistemas distribuídos.',
        'Software e dados: engenharia de software, banco de dados, IHC e governança de TI.',
        'IA e imagem: aprendizado de máquina, processamento de imagens e computação gráfica.',
        'Base teórica: cálculo, álgebra linear, estatística, autômatos e computabilidade.',
      ],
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
      summary: 'Do filme ao pagamento, com assento e lanchonete. O PostgreSQL impede vender o mesmo assento duas vezes. A demo tem sala em perspectiva, reserva de 90 segundos e pagamento simulado.',
      techStack: [
        'PHP 8.4',
        'React 19',
        'TypeScript',
        'Vite',
        'PostgreSQL 18',
        'Docker',
      ],
      visualKind: ProjectVisualKind.cinemaSeats,
      imageAsset: 'assets/projects/cinetela-demo-inicio.webp',
      gallery: [
        (
          asset: 'assets/projects/cinetela-demo-inicio.webp',
          caption: 'Filmes em cartaz',
        ),
        (
          asset: 'assets/projects/cinetela-demo-sala.webp',
          caption: 'Sala em perspectiva e reserva',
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
      id: 'rpgpedia',
      title: 'RPGPedia',
      subtitle: 'Fichas e mesa virtual de Feiticeiros & Maldições',
      status: 'Em andamento',
      category: ProjectCategory.fullStack,
      summary:
          'Fichas que fazem as contas, mesa com editor de mapas e névoa de guerra, '
          'campanhas e acervo, tudo no navegador. Ainda sem contas nem partida '
          'pela internet. Projeto de fã, sem fins lucrativos.',
      techStack: ['React', 'TypeScript', 'Vite', 'Canvas 2D'],
      visualKind: ProjectVisualKind.fightingGame,
      imageAsset: 'assets/projects/rpgpedia-capa.webp',
      gallery: [
        (asset: 'assets/projects/rpgpedia-capa.webp', caption: 'Capa'),
        (
          asset: 'assets/projects/rpgpedia-mesa.webp',
          caption: 'Mestre e jogador lado a lado',
        ),
        (
          asset: 'assets/projects/rpgpedia-ficha.webp',
          caption: 'Ficha de exemplo',
        ),
      ],
      liveUrl: 'https://jcsvg.github.io/rpgpedia/',
      repoUrl: 'https://github.com/JCsvg/rpgpedia',
    ),
    ProjectItem(
      id: 'pizzaria',
      subtitle: 'Pedidos com montagem da pizza e horário',
      title: "Papa's Pizza",
      status: 'Concluído',
      category: ProjectCategory.fullStack,
      summary: 'Monte a pizza, escolha o horário de retirada e acompanhe o pedido até o balcão. Na demo, cardápio, cozinha e entrega são simulados.',
      techStack: ['Ruby on Rails', 'Flutter Web', 'PostgreSQL', 'Docker'],
      visualKind: ProjectVisualKind.p2pWhiteboard,
      imageAsset: 'assets/projects/pizzaria-demo.webp',
      gallery: [
        (asset: 'assets/projects/pizzaria-demo.webp', caption: 'Cardápio'),
        (
          asset: 'assets/projects/pizzaria-demo-montagem.webp',
          caption: 'Montagem da pizza',
        ),
        (
          asset: 'assets/projects/pizzaria-demo-mobile.webp',
          caption: 'Montagem no celular',
        ),
      ],
      repoUrl: 'https://github.com/JCsvg/pizzaria',
      liveUrl: 'https://jcsvg.github.io/pizzaria/',
    ),
    ProjectItem(
      id: 'ensalamento',
      subtitle: 'Grade de salas com controle de conflitos',
      title: 'Campus: Software de Ensalamento',
      status: 'Concluído',
      category: ProjectCategory.fullStack,
      summary: 'Gera a grade semanal a partir das preferências dos docentes, compara cenários e troca aulas de sala sem sobrepor horários. A demo usa dados de exemplo.',
      techStack: ['FastAPI', 'React', 'TypeScript', 'PostgreSQL', 'Docker'],
      visualKind: ProjectVisualKind.p2pWhiteboard,
      imageAsset: 'assets/projects/ensalamento-demo.webp',
      gallery: [
        (
          asset: 'assets/projects/ensalamento-demo.webp',
          caption: 'Grade gerada',
        ),
        (
          asset: 'assets/projects/ensalamento-v4-detalhe.webp',
          caption: 'Detalhes da aula na versão local',
        ),
        (
          asset: 'assets/projects/ensalamento-preferencias.webp',
          caption: 'Preferências dos docentes',
        ),
        (
          asset: 'assets/projects/ensalamento-v3-mobile.webp',
          caption: 'Consulta no celular',
        ),
      ],
      repoUrl: 'https://github.com/JCsvg/ensalamento',
      liveUrl: 'https://jcsvg.github.io/ensalamento/',
    ),
    ProjectItem(
      id: 'gerenciador-de-tarefas',
      subtitle: 'Tarefas, Pomodoro e semana planejada',
      title: 'Ritmo - Gerenciador de tarefas',
      status: 'Concluído',
      category: ProjectCategory.fullStack,
      summary: 'Tarefas por prazo e etapa, Pomodoro por tarefa, calendário de foco de 52 semanas e semana planejada por prazo e prioridade.',
      techStack: ['Ruby on Rails', 'TypeScript', 'Tailwind CSS', 'PostgreSQL'],
      visualKind: ProjectVisualKind.p2pWhiteboard,
      imageAsset: 'assets/projects/ritmo-demo.webp',
      gallery: [
        (
          asset: 'assets/projects/ritmo-demo.webp',
          caption: 'Agenda, Pomodoro e calendário de foco',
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
      liveUrl: 'https://jcsvg.github.io/gerenciador-de-tarefas/',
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
      summary: 'Os participantes desenham em grupo. No app Flutter os traços vão direto entre os computadores, com relógios de Lamport e troca de coordenador. A versão web tem quadro entre abas, laboratório de rede e cinco jogos de desenho.',
      techStack: [
        'Flutter',
        'Dart',
        'signals',
        'Python',
        'Sockets TCP',
        'JavaScript',
        'Docker',
      ],
      visualKind: ProjectVisualKind.p2pWhiteboard,
      imageAsset: 'assets/projects/quadro-demo.webp',
      gallery: [
        (
          asset: 'assets/projects/quadro-demo.webp',
          caption: 'Quadro na versão web',
        ),
        (
          asset: 'assets/projects/quadro-demo-lab.webp',
          caption: 'Laboratório de rede',
        ),
        (
          asset: 'assets/projects/sdwb-sala.webp',
          caption: 'Criação da sala no app',
        ),
        (
          asset: 'assets/projects/sdwb-dupla.webp',
          caption: 'Desenho sincronizado no app',
        ),
      ],
      repoUrl: 'https://github.com/JCsvg/quadro-branco',
      liveUrl: 'https://jcsvg.github.io/quadro-branco/',
    ),
    ProjectItem(
      id: 'surveys-so',
      subtitle: 'Três anos de pesquisa num só banco',
      discipline: 'Banco de Dados II',
      status: 'Concluído',
      title: 'Integração de Surveys Stack Overflow',
      category: ProjectCategory.dataSql,
      summary: '203.812 respostas das pesquisas de 2023 a 2025 integradas em PostgreSQL. O painel compara áreas, evolução, mapa, combinações e salários, e mostra o SQL de cada análise.',
      techStack: ['PostgreSQL 18', 'PL/pgSQL', 'SQL', 'Docker', 'TypeScript'],
      visualKind: ProjectVisualKind.databaseSchema,
      imageAsset: 'assets/projects/surveys-demo.webp',
      gallery: [
        (
          asset: 'assets/projects/surveys-demo.webp',
          caption: 'Painel com linguagens mais usadas',
        ),
      ],
      repoUrl: 'https://github.com/JCsvg/stackoverflow-survey-dashboard',
      liveUrl: 'https://jcsvg.github.io/stackoverflow-survey-dashboard/',
    ),
    ProjectItem(
      id: 'alpr',
      subtitle: 'Lê placas sem usar deep learning',
      discipline: 'Processamento de Imagens',
      status: 'Concluído',
      title: 'Reconhecedor de Placas (ALPR)',
      category: ProjectCategory.systems,
      summary: 'Trabalho final de Processamento de Imagens: acha a placa na foto e lê os caracteres com técnicas clássicas e Tesseract. A demo web usa placas sintéticas e tem uma cancela de estacionamento.',
      techStack: [
        'Python',
        'OpenCV',
        'NumPy',
        'Tesseract',
        'JavaScript',
        'pytest',
      ],
      visualKind: ProjectVisualKind.licensePlate,
      imageAsset: 'assets/projects/alpr-demo.webp',
      gallery: [
        (
          asset: 'assets/projects/alpr-demo.webp',
          caption: 'Laboratório no navegador',
        ),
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
      liveUrl: 'https://jcsvg.github.io/crUEL_PDI_Reconhedor_de_Placas/',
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
      subtitle: 'Loja de roupas com duas filiais',
      discipline: 'Banco de Dados I',
      status: 'Concluído',
      title: 'Avesso · Controle de Estoque',
      category: ProjectCategory.dataSql,
      summary: 'Venda, troca, devolução, transferência e curva ABC numa loja de roupas, simuladas no navegador. Nasceu em Banco de Dados I, com uma API em FastAPI que grava a venda numa única transação no MySQL.',
      techStack: ['FastAPI', 'MySQL', 'TypeScript', 'JavaScript', 'pytest'],
      visualKind: ProjectVisualKind.databaseSchema,
      imageAsset: 'assets/projects/avesso-demo.webp',
      gallery: [
        (
          asset: 'assets/projects/avesso-demo.webp',
          caption: 'Grade por cor e tamanho',
        ),
        (
          asset: 'assets/projects/estoque-vendas.webp',
          caption: 'Vendas na API original de licenças',
        ),
      ],
      repoUrl: 'https://github.com/JCsvg/software-store-api',
      liveUrl: 'https://jcsvg.github.io/software-store-api/',
    ),
    ProjectItem(
      id: 'catalogo-neo4j',
      subtitle: 'Filmes, elenco e avaliações em grafo',
      discipline: 'Banco de Dados II',
      repoUrl: 'https://github.com/JCsvg/BD2T2',
      title: 'Catálogo de Filmes com Neo4j',
      status: 'Concluído',
      category: ProjectCategory.dataSql,
      summary: 'Ligue dois atores pelo menor número de filmes num desafio diário com 650 filmes. O catálogo original filtra 9.125 filmes e consulta elenco e avaliações no Neo4j.',
      techStack: ['Neo4j', 'Cypher', 'FastAPI', 'TypeScript', 'JavaScript'],
      visualKind: ProjectVisualKind.databaseSchema,
      imageAsset: 'assets/projects/neo4j-demo.webp',
      gallery: [
        (
          asset: 'assets/projects/neo4j-demo.webp',
          caption: 'Conexão entre atores',
        ),
        (
          asset: 'assets/projects/filmes-painel.webp',
          caption: 'Catálogo de 9.125 filmes',
        ),
      ],
      liveUrl: 'https://jcsvg.github.io/BD2T2/',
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
      summary: 'Pinte as faces do cubo 3×3 e avance um giro por vez na solução de Kociemba. Dá para compartilhar o cubo por link, separar as peças e comparar com a busca até quatro giros.',
      techStack: ['TypeScript', 'React', 'Three.js', 'cubejs', 'Vite'],
      visualKind: ProjectVisualKind.cube,
      imageAsset: 'assets/projects/cubix-demo.webp',
      liveUrl: 'https://jcsvg.github.io/cubix/',
      repoUrl: 'https://github.com/JCsvg/cubix',
      gallery: [
        (
          asset: 'assets/projects/cubix-demo.webp',
          caption: 'Cubo 3D e solução',
        ),
      ],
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
