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
      role: 'Estágio no Instituto Eldorado',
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
    ExperienceItem(
      role: 'Membro do GEMP',
      organization:
          'Maratona de Programação · Universidade Estadual de Londrina (UEL)',
      period: '2024 a Atual',
      badge: 'Membro',
      bullets: [
        'Projeto da UEL que treina alunos para a Maratona de Programação desde 2013.',
        'Aulas, competições internas e preparação para a seletiva nacional.',
        'Desde 2024, treino algoritmos e estruturas de dados nas aulas e nos exercícios.',
        'Hoje atuo como professor voluntário.',
      ],
      tags: ['Algoritmos', 'Estruturas de dados'],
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

  static const List<ProjectItem> projects = [
    ProjectItem(
      id: 'cinetela',
      title: 'CineTela',
      category: ProjectCategory.fullStack,
      status: 'Concluído',
      impact: 'Venda de ingressos em que o banco impede que o mesmo assento saia para duas pessoas.',
      points: [
        'Índice único parcial: um ingresso ativo por assento e sessão; cancelar libera o lugar',
        'API em PHP 8.4 sem framework calcula o preço e grava o pedido numa única transação',
        'Vista da poltrona em perspectiva, desenhada em SVG',
      ],
      demoNote: 'sem API; reserva de 90 s entre abas do mesmo navegador e pagamento simulado.',
      techStack: [
        'PHP 8.4',
        'React 19',
        'TypeScript',
        'PostgreSQL 18',
        'Vite',
        'Docker',
      ],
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
      liveUrl: 'https://jcsvg.github.io/cinetela/',
      repoUrl: 'https://github.com/JCsvg/cinetela',
    ),
    ProjectItem(
      id: 'pizzaria',
      title: "Papa's Pizza",
      category: ProjectCategory.fullStack,
      status: 'Concluído',
      impact:
          'Duas compras disputam a última vaga de retirada, e só uma passa.',
      points: [
        'SELECT FOR UPDATE no horário: o teste dispara 2 compras e recebe 201 e 409',
        'Preço calculado no servidor, em centavos; o valor enviado pelo navegador é ignorado',
        'Cadastro com código de 6 dígitos por e-mail, válido por 15 min e até 5 tentativas',
      ],
      demoNote: 'cardápio, cozinha e entrega são simulados.',
      techStack: [
        'Ruby on Rails 8.1',
        'Flutter Web',
        'PostgreSQL',
        'Docker',
        'GitHub Actions',
      ],
      gallery: [
        (
          asset: 'assets/projects/pizzaria-demo.webp',
          caption: 'Montagem meio a meio',
        ),
        (
          asset: 'assets/projects/pizzaria-demo-pedido.webp',
          caption: 'Entrega simulada em andamento',
        ),
        (
          asset: 'assets/projects/pizzaria-demo-cozinha.webp',
          caption: 'Cozinha avança o pedido',
        ),
        (
          asset: 'assets/projects/pizzaria-demo-mobile.webp',
          caption: 'Montagem no celular',
        ),
      ],
      liveUrl: 'https://jcsvg.github.io/pizzaria/',
      repoUrl: 'https://github.com/JCsvg/pizzaria',
    ),
    ProjectItem(
      id: 'ensalamento',
      title: 'Campus: software de ensalamento',
      category: ProjectCategory.fullStack,
      status: 'Concluído',
      impact: 'Grade semanal sem sala nem professor em dois lugares ao mesmo tempo.',
      points: [
        'Duas restrições EXCLUDE (GiST) no PostgreSQL recusam horários sobrepostos',
        'Busca com retrocesso e poda aloca turmas pelas preferências, até 30 mil nós',
        'Refresh token rotativo: reusar um token antigo revoga a sessão inteira',
      ],
      demoNote: 'o planejador roda no navegador com dados de exemplo; API e banco ficam de fora.',
      techStack: [
        'FastAPI',
        'React',
        'TypeScript',
        'PostgreSQL',
        'Docker',
        'pytest',
      ],
      gallery: [
        (
          asset: 'assets/projects/ensalamento-demo.webp',
          caption: 'Grade gerada',
        ),
        (
          asset: 'assets/projects/ensalamento-demo-troca.webp',
          caption: 'Troca de aula à mão',
        ),
        (
          asset: 'assets/projects/ensalamento-demo-docentes.webp',
          caption: 'Preferências dos docentes',
        ),
        (
          asset: 'assets/projects/ensalamento-demo-mobile.webp',
          caption: 'Grade no celular',
        ),
      ],
      liveUrl: 'https://jcsvg.github.io/ensalamento/',
      repoUrl: 'https://github.com/JCsvg/ensalamento',
    ),
    ProjectItem(
      id: 'gerenciador-de-tarefas',
      title: 'Ritmo, gerenciador de tarefas',
      category: ProjectCategory.fullStack,
      status: 'Concluído',
      impact: 'Tarefas e Pomodoro sem que uma aba antiga sobrescreva a edição mais nova.',
      points: [
        'lock_version no Rails responde 409 a uma edição feita sobre versão antiga',
        'Planejador distribui os ciclos em 7 dias por prazo e prioridade, contando pausas',
        'Chuva, cafeteria e música sintetizadas com Web Audio, sem arquivos de som',
      ],
      demoNote: 'sem servidor Rails; tarefas no localStorage, com histórico de foco de exemplo.',
      techStack: [
        'Ruby on Rails',
        'TypeScript',
        'Tailwind CSS',
        'PostgreSQL',
        'Web Audio API',
      ],
      gallery: [
        (
          asset: 'assets/projects/ritmo-demo.webp',
          caption: 'Agenda e calendário de foco',
        ),
        (
          asset: 'assets/projects/ritmo-demo-quadro.webp',
          caption: 'Quadro em três colunas',
        ),
        (
          asset: 'assets/projects/ritmo-demo-plano.webp',
          caption: 'Retrospectiva do ano',
        ),
        (
          asset: 'assets/projects/ritmo-demo-mobile.webp',
          caption: 'Pomodoro no celular',
        ),
      ],
      liveUrl: 'https://jcsvg.github.io/gerenciador-de-tarefas/',
      repoUrl: 'https://github.com/JCsvg/gerenciador-de-tarefas',
    ),
    ProjectItem(
      id: 'mobicode',
      title: 'MOBIcode',
      category: ProjectCategory.mobile,
      status: 'Concluído',
      impact: 'Transporte coletivo de Londrina num app Flutter, projeto em equipe do PET.',
      points: [
        'Apresentado no Pró-Ensino 2025 e 2026',
        'Fiz o app: 23 telas em Flutter a partir do protótipo no Figma, com signals',
        'Cliente HTTP com API simulada que segue o contrato do back Spring Boot da equipe',
        'Escrevi a especificação do banco de dados; o back foi feito por colega da equipe',
      ],
      demoNote: 'não há demo publicada; rotas, mapa, recarga e passe usam dados simulados.',
      techStack: [
        'Flutter',
        'Dart',
        'signals',
        'HTTP',
        'Spring Boot',
        'PostgreSQL',
      ],
      gallery: [
        (asset: 'assets/projects/mobicode-capa.webp', caption: 'MOBIcode'),
      ],
      repoUrl: 'https://github.com/PET-CODE-UEL/mobicode',
    ),
    ProjectItem(
      id: 'sdwb',
      title: 'Quadro Branco SDWB',
      category: ProjectCategory.systems,
      status: 'Concluído',
      discipline: 'Sistemas Distribuídos',
      impact: 'Desenho em grupo por TCP entre os computadores; um servidor Python só cataloga salas.',
      points: [
        'Prepare e commit entre os pares, com 2 s de timeout, antes de o traço valer neles',
        'Relógio de Lamport decide quem fica com um objeto selecionado por duas pessoas',
        'Se o coordenador cai, o maior id restante assume e anuncia o novo endereço',
      ],
      demoNote: 'a versão web sincroniza abas do mesmo navegador e simula eleição e atraso num laboratório. A malha TCP é só do app.',
      techStack: [
        'Flutter',
        'Dart',
        'signals',
        'Python',
        'TCP',
        'JavaScript',
        'WebSocket',
        'Docker',
      ],
      gallery: [
        (
          asset: 'assets/projects/quadro-demo.webp',
          caption: 'Quadro na versão web',
        ),
        (
          asset: 'assets/projects/quadro-demo-lab.webp',
          caption: 'Empate no relógio de Lamport',
        ),
        (
          asset: 'assets/projects/quadro-demo-eleicao.webp',
          caption: 'Eleição de novo coordenador',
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
      liveUrl: 'https://jcsvg.github.io/quadro-branco/',
      repoUrl: 'https://github.com/JCsvg/quadro-branco',
    ),
    ProjectItem(
      id: 'surveys-so',
      title: 'Integração de surveys do Stack Overflow',
      category: ProjectCategory.dataSql,
      status: 'Concluído',
      discipline: 'Banco de Dados II',
      impact: 'Três anos de pesquisa do Stack Overflow integrados num esquema único em PostgreSQL.',
      points: [
        'Carga em PL/pgSQL: 90% em lote e 10% por triggers de insert, update e delete',
        '203.812 respostas em 1,6 MB; filtros e percentis calculados no navegador',
        '75 comparações automáticas conferem o painel com o SQL que ele mostra',
      ],
      demoNote: 'não há banco no ar; o site lê um arquivo gerado a partir do PostgreSQL.',
      techStack: [
        'PostgreSQL 18',
        'PL/pgSQL',
        'TypeScript',
        'SVG',
        'Docker',
        'Playwright',
      ],
      gallery: [
        (
          asset: 'assets/projects/surveys-demo.webp',
          caption: 'Linguagens mais usadas',
        ),
        (
          asset: 'assets/projects/surveys-demo-recortes.webp',
          caption: 'Brasil e Estados Unidos lado a lado',
        ),
        (
          asset: 'assets/projects/surveys-demo-stack.webp',
          caption: 'Salário de quem tem stack parecida',
        ),
        (
          asset: 'assets/projects/surveys-demo-mapa.webp',
          caption: 'Respostas pelo mundo',
        ),
      ],
      liveUrl: 'https://jcsvg.github.io/stackoverflow-survey-dashboard/',
      repoUrl: 'https://github.com/JCsvg/stackoverflow-survey-dashboard',
    ),
    ProjectItem(
      id: 'alpr',
      title: 'Reconhecedor de placas (ALPR)',
      category: ProjectCategory.systems,
      status: 'Concluído',
      discipline: 'Processamento de Imagens',
      impact: 'Detecção clássica de placas e leitura com Tesseract',
      points: [
        'Sobel, Otsu, morfologia e filtro de contornos por área, proporção e densidade',
        'Tesseract vota em 3 modos por caractere; a posição corrige O/0, I/1 e B/8',
        'Medido em 44 imagens: 27 placas localizadas e 17 lidas por inteiro',
      ],
      demoNote: 'placas sintéticas e Tesseract.js, sem localizar a placa no veículo; a cancela é simulada.',
      techStack: [
        'Python',
        'OpenCV',
        'NumPy',
        'Tesseract',
        'JavaScript',
        'pytest',
      ],
      gallery: [
        (
          asset: 'assets/projects/alpr-demo.webp',
          caption: 'Laboratório no navegador',
        ),
        (
          asset: 'assets/projects/alpr-etapas.webp',
          caption: 'Bordas (Sobel) de placa sintética',
        ),
        (
          asset: 'assets/projects/alpr-bateria.webp',
          caption: 'Bateria de teste',
        ),
      ],
      liveUrl: 'https://jcsvg.github.io/crUEL_PDI_Reconhedor_de_Placas/',
      repoUrl: 'https://github.com/JCsvg/crUEL_PDI_Reconhedor_de_Placas',
    ),
    ProjectItem(
      id: 'spark-clima',
      title: 'Análise climática com Apache Spark',
      category: ProjectCategory.dataSql,
      status: 'Concluído',
      discipline: 'Sistemas Distribuídos',
      impact: 'Temperatura e emissões de CO₂ limpas e cruzadas com PySpark num cluster em Docker.',
      points: [
        'Em dupla. Minha parte: sessão Spark, limpeza dos dados e as perguntas 1 a 4',
        'Nas minhas: média por década, ranking por janela, desvio padrão e correlação',
        'Cluster com master e N workers no Docker Compose, com os dados limpos em cache',
        'A demo refaz, tarefa a tarefa, execuções gravadas com 1 a 4 workers',
      ],
      demoNote: '6.383 médias anuais de 150 países (1970 a 2012) já exportadas; o site não roda Spark.',
      techStack: [
        'PySpark 4.1',
        'Python',
        'Docker',
        'Jupyter',
        'matplotlib',
        'TypeScript',
      ],
      gallery: [
        (
          asset: 'assets/projects/spark-clima-cluster.webp',
          caption: 'Execução gravada com 3 workers',
        ),
        (
          asset: 'assets/projects/spark-clima-cluster-meio.webp',
          caption: 'Tarefas em andamento com 4 workers',
        ),
        (
          asset: 'assets/projects/spark-clima-painel.webp',
          caption: 'Temperatura e emissões por país',
        ),
      ],
      liveUrl: 'https://jcsvg.github.io/spark-climate-dashboard/',
      repoUrl: 'https://github.com/JCsvg/spark-climate-dashboard',
    ),
    ProjectItem(
      id: 'controle-estoque',
      title: 'Avesso: controle de estoque',
      category: ProjectCategory.dataSql,
      status: 'Concluído',
      discipline: 'Banco de Dados I',
      impact: 'Estoque em que duas vendas simultâneas não levam a mesma última unidade.',
      points: [
        'FastAPI e MySQL: FOR UPDATE no saldo; o teste concorrente recebe 201 e 409',
        'Venda, baixa do estoque e pagamento entram numa única transação',
        'Loja em 2 filiais com curva ABC (80% e 95%) e sugestão de reposição',
      ],
      demoNote: 'a loja de roupas roda no navegador, com nomes, preços e pagamentos inventados. A API de Banco de Dados I (licenças de software) não está no ar.',
      techStack: [
        'FastAPI',
        'MySQL 8.4',
        'TypeScript',
        'JavaScript',
        'pytest',
        'Docker',
      ],
      gallery: [
        (
          asset: 'assets/projects/avesso-demo-vitrine.webp',
          caption: 'Vitrine da loja',
        ),
        (
          asset: 'assets/projects/avesso-demo-peca.webp',
          caption: 'Página da peça e saldo por loja',
        ),
        (
          asset: 'assets/projects/avesso-demo.webp',
          caption: 'Estoque por tamanho',
        ),
        (
          asset: 'assets/projects/avesso-demo-analises.webp',
          caption: 'Receita por dia e curva ABC',
        ),
        (
          asset: 'assets/projects/avesso-demo-retiradas.webp',
          caption: 'Retiradas com código',
        ),
      ],
      liveUrl: 'https://jcsvg.github.io/software-store-api/',
      repoUrl: 'https://github.com/JCsvg/software-store-api',
    ),
    ProjectItem(
      id: 'catalogo-neo4j',
      title: 'Cinedle: catálogo de filmes com Neo4j',
      category: ProjectCategory.dataSql,
      status: 'Concluído',
      discipline: 'Banco de Dados II',
      impact: 'Liga atores e filmes num grafo para achar o menor caminho entre duas pessoas.',
      points: [
        'Uma consulta Cypher pagina 9 filmes com elenco e média das avaliações',
        'Busca em largura no navegador acha o menor caminho entre dois atores',
        'No modo Clássico, cada palpite mostra quantos saltos no grafo faltam até o secreto',
      ],
      demoNote: 'site estático com 650 filmes em JSON. O Neo4j e o catálogo de 9.125 filmes rodam só localmente.',
      techStack: [
        'Neo4j',
        'Cypher',
        'FastAPI',
        'TypeScript',
        'JavaScript',
        'Docker',
      ],
      gallery: [
        (
          asset: 'assets/projects/neo4j-demo-palpites.webp',
          caption: 'Filme do dia: palpites em cores',
        ),
        (
          asset: 'assets/projects/neo4j-demo-modos.webp',
          caption: 'Os 4 modos do Cinedle',
        ),
        (asset: 'assets/projects/neo4j-demo-grafo.webp', caption: 'Modo Grafo'),
        (
          asset: 'assets/projects/neo4j-demo.webp',
          caption: 'Conexão entre atores',
        ),
      ],
      liveUrl: 'https://jcsvg.github.io/BD2T2/',
      repoUrl: 'https://github.com/JCsvg/BD2T2',
    ),
    ProjectItem(
      id: 'mao-amiga',
      title: 'Mão Amiga',
      category: ProjectCategory.mobile,
      status: 'Concluído',
      discipline: 'Engenharia de Software e Interação Humano-Computador',
      impact: 'App em Flutter que aproxima voluntários e ONGs, feito em equipe na UEL.',
      points: [
        'Dois perfis de demonstração, voluntário e ONG, com estado em signals',
        'Publicações, comentários, descoberta de ONGs e eventos filtrados por período',
        'Interface derivada do trabalho de IHC publicado em MarcoHenryz/ihc-trabalho',
      ],
      demoNote: 'não há demo publicada; login e dados são locais, e o back em Spring Boot não está ligado ao app.',
      techStack: ['Flutter', 'Dart', 'signals'],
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
      repoUrl: 'https://github.com/JCsvg/mao-amiga',
    ),
    ProjectItem(
      id: 'cubix',
      title: 'Cubix',
      category: ProjectCategory.systems,
      status: 'Concluído',
      impact: 'Resolve um cubo 3×3 pintado à mão e recusa configurações impossíveis.',
      points: [
        'Confere paridade e orientação das peças antes de chamar o solver',
        'Solução de Kociemba pela biblioteca cubejs, num Web Worker sem travar a tela',
        'Busca própria até 4 giros para comparar; posição compartilhável por link',
      ],
      demoNote: 'tudo roda no navegador, nada é simulado.',
      techStack: [
        'TypeScript',
        'React',
        'Three.js',
        'cubejs',
        'Web Workers',
        'Vite',
      ],
      gallery: [
        (
          asset: 'assets/projects/cubix-demo.webp',
          caption: 'Cubo 3D e solução',
        ),
        (
          asset: 'assets/projects/cubix-demo-expandida.webp',
          caption: 'Vista expandida',
        ),
        (
          asset: 'assets/projects/cubix-demo-professor.webp',
          caption: 'Modo professor',
        ),
      ],
      liveUrl: 'https://jcsvg.github.io/cubix/',
      repoUrl: 'https://github.com/JCsvg/cubix',
    ),
    ProjectItem(
      id: 'sistema-solar',
      title: 'Simulador do Sistema Solar',
      category: ProjectCategory.systems,
      status: 'Concluído',
      discipline: 'Computação Gráfica',
      impact: 'Cena 3D em que órbitas e rotações são compostas na pilha de matrizes do OpenGL.',
      points: [
        'Transformações hierárquicas: a Lua gira na Terra, que gira em torno do Sol',
        'Câmera em coordenadas esféricas, com zoom, órbita e deslocamento do foco',
        'Céu de 15 mil estrelas gerado por código no interior de uma esfera',
      ],
      demoNote: 'não há demo web; roda no computador, com tamanhos e velocidades ilustrativos.',
      techStack: ['Python', 'Pygame', 'PyOpenGL'],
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
      title: 'Chat TCP/UDP',
      category: ProjectCategory.systems,
      status: 'Concluído',
      discipline: 'Redes I',
      impact: 'Conversa entre dois computadores por TCP ou UDP, projeto em equipe de Redes I.',
      points: [
        'TCP com uma mensagem JSON por linha; o teste cobre mensagem que chega em pedaços',
        'UDP com apresentação inicial e pulso para perceber que o outro lado sumiu',
        'Rede numa thread própria, que fala com a tela por duas filas',
      ],
      demoNote: 'não há demo web; duas pessoas por sala, sem criptografia, e o UDP não retransmite.',
      techStack: ['Python', 'Pygame', 'socket', 'threading'],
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
      title: 'Medieval Fighters',
      category: ProjectCategory.systems,
      status: 'Em revisão',
      impact: 'Luta 2D para dois no mesmo teclado, feita com pygame.',
      points: [
        '7 animações por lutador, recortadas de uma spritesheet em grade',
        'Colisão do golpe, gravidade e tempo de recarga em Python com pygame',
        'Rounds com contagem regressiva, placar acumulado e tela inicial com controles',
      ],
      demoNote: 'não há demo web; roda no computador.',
      techStack: ['Python', 'pygame', 'PyInstaller'],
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
    ProjectItem(
      id: 'omarchy',
      title: 'Ferramentas para Omarchy: OManager e omagents',
      category: ProjectCategory.systems,
      status: 'Em andamento',
      impact: 'Editar a configuração do desktop sem quebrá-la e ver o limite de cada conta de IA.',
      points: [
        'OManager grava atalhos, recarrega o Hyprland e restaura o backup se der erro',
        'OManager troca plugins e temas na rede local por HTTPS (TLS 1.3); 260 testes',
        'omagents, derivado do omarchy.agents, do Omarchy: tokens e cotas por conta na barra',
      ],
      demoNote: 'não há demo web.',
      techStack: ['Python', 'Textual', 'QML', 'Lua', 'Hyprland', 'pytest'],
      gallery: [
        (
          asset: 'assets/projects/omanager-atalhos.webp',
          caption: 'OManager: atalhos do Hyprland',
        ),
        (
          asset: 'assets/projects/omanager-plugins.webp',
          caption: 'OManager: plugins',
        ),
      ],
      repoUrl: 'https://github.com/JCsvg/omarchy-manager',
      repoLabel: 'Código do OManager',
      extraRepo: (
        label: 'Código do omagents',
        url: 'https://github.com/JCsvg/omagents',
      ),
    ),
  ];

  /// Os três projetos do topo da página.
  static const List<Highlight> highlights = [
    (
      id: 'cinetela',
      name: 'CineTela',
      phrase: 'O PostgreSQL impede vender o mesmo assento duas vezes.',
      image: 'assets/projects/cinetela-demo-inicio.webp',
    ),
    (
      id: 'sdwb',
      name: 'Quadro Branco SDWB',
      phrase:
          'No app Flutter os traços vão direto entre os computadores, com '
          'relógios de Lamport e troca de coordenador.',
      image: 'assets/projects/quadro-demo.webp',
    ),
    (
      id: 'catalogo-neo4j',
      name: 'Cinedle',
      phrase:
          'Um filme secreto por dia: chute, leia as cores e chegue nele. Dados '
          'de um grafo no Neo4j.',
      image: 'assets/projects/neo4j-demo-palpites.webp',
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
