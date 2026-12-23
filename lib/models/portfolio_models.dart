/// Categorias de filtro da vitrine de projetos.
enum ProjectCategory {
  all('Todos'),
  fullStack('Web'),
  mobile('Mobile'),
  dataSql('Dados & SQL'),
  systems('Sistemas');

  const ProjectCategory(this.label);

  final String label;
}

/// Tipo de ilustração vetorial exibida quando o projeto ainda não tem imagem.
enum ProjectVisualKind {
  mobileScreens,
  cinemaSeats,
  p2pWhiteboard,
  databaseSchema,
  sparkPipeline,
  licensePlate,
  solarSystem,
  cube,
  fightingGame,
}

/// Dados principais de apresentação do perfil.
class ProfileData {
  const ProfileData({
    required this.brandMark,
    required this.name,
    required this.shortName,
    required this.roleHeadline,
    required this.terminalPrompt,
    required this.availabilityLabel,
    required this.location,
    required this.email,
    required this.githubUrl,
    required this.linkedinUrl,
    required this.lattesUrl,
    required this.heroSummary,
    required this.aboutParagraphs,
    required this.codeCardLines,
  });

  final String brandMark;
  final String name;
  final String shortName;
  final String roleHeadline;
  final String terminalPrompt;
  final String availabilityLabel;
  final String location;
  final String email;
  final String githubUrl;
  final String linkedinUrl;
  final String lattesUrl;
  final String heroSummary;
  final List<String> aboutParagraphs;
  final List<CodeLineData> codeCardLines;
}

/// Linha de código formatada para o card estilo IDE no hero.
class CodeLineData {
  const CodeLineData({required this.text, this.highlightKey});

  final String text;
  final String? highlightKey;
}

/// Cartão de métrica numérica da seção Sobre.
class MetricItem {
  const MetricItem({
    required this.value,
    required this.label,
    required this.detail,
  });

  final String value;
  final String label;
  final String detail;
}

/// Grupo de tecnologias exibido na seção Stack.
class SkillCategory {
  const SkillCategory({required this.title, required this.skills});

  final String title;
  final List<String> skills;
}

/// Entrada da linha do tempo de experiência profissional e pesquisa.
class ExperienceItem {
  const ExperienceItem({
    required this.role,
    required this.organization,
    required this.period,
    required this.badge,
    required this.bullets,
    required this.tags,
  });

  final String role;
  final String organization;
  final String period;
  final String badge;
  final List<String> bullets;
  final List<String> tags;
}

/// Card de formação acadêmica, cursos ou participações em eventos.
class EducationItem {
  const EducationItem({
    required this.title,
    required this.institution,
    required this.period,
    required this.highlights,
  });

  final String title;
  final String institution;
  final String period;
  final List<String> highlights;
}

/// Projeto exibido na lista: título, descrição, stack, foto e link.
class ProjectItem {
  const ProjectItem({
    required this.id,
    required this.title,
    required this.category,
    required this.subtitle,
    required this.summary,
    required this.techStack,
    required this.visualKind,
    this.status,
    this.discipline,
    this.gallery = const [],
    this.imageAsset,
    this.repoUrl,
    this.liveUrl,
  });

  final String id;
  final String title;
  final ProjectCategory category;
  final String subtitle;
  final String summary;
  final List<String> techStack;
  final ProjectVisualKind visualKind;
  final String? status;
  final String? discipline;
  final List<({String asset, String caption})> gallery;
  final String? imageAsset;
  final String? repoUrl;
  final String? liveUrl;
}

/// Canal de contato exibido na seção final.
class ContactItem {
  const ContactItem({
    required this.label,
    required this.value,
    required this.actionLabel,
    required this.url,
    String? copyableValue,
  }) : copyableValue = copyableValue ?? url;

  final String label;
  final String value;
  final String actionLabel;
  final String url;
  final String copyableValue;
}
