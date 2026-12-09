/// Conteúdo do site. Fonte da verdade: CV de dez/2026 (ver CLAUDE.md).
///
/// Ao alterar textos aqui, atualize também o bloco `#seo-content` e o JSON-LD
/// de `web/index.html`, que é o que os buscadores leem.
library;

import '../i18n.dart';

abstract final class Profile {
  static const name = 'Marcos Lima';
  static const fullName = 'Marcos Dalessandro C. Lima';
  static const email = 'mdclima12@gmail.com';
  static const linkedin = 'https://linkedin.com/in/marcos-dalessandro-c-148250191';
  static const github = 'https://github.com/DevDaleee';
  static const location = Tx('Picos, Piauí, Brazil', 'Picos, Piauí, Brasil');

  static const role = Tx('Software Engineer · Flutter + Go', 'Engenheiro de Software · Flutter + Go');
  static const openTo = Tx(
    'Open to Flutter (front-end), Go (back-end) and Flutter + Go roles',
    'Aberto a vagas Flutter (front-end), Go (back-end) e Flutter + Go',
  );
  static const tagline = Tx(
    'I build mobile apps end to end, from the Flutter screen to the Go service behind it. '
        '2+ years shipping to the Play Store and App Store at two companies.',
    'Construo apps de ponta a ponta, da tela em Flutter ao serviço em Go por trás dela. '
        'Mais de 2 anos publicando na Play Store e na App Store em duas empresas.',
  );

  static const summary = Tx(
    'Over 2 years of professional experience with Flutter, with apps published on the Play Store and the '
        'App Store at two companies. I work end to end: architecture (Clean Architecture, DDD), MobX, native '
        'integrations in Kotlin and Swift, automated tests, CI/CD with GitHub Actions and Fastlane, code review '
        'and mentoring. Today I also build back-end services in Go.',
    'Mais de 2 anos de experiência profissional com Flutter e apps publicados na Play Store e na App Store em '
        'duas empresas. Trabalho de ponta a ponta: arquitetura (Clean Architecture, DDD), MobX, integrações '
        'nativas em Kotlin e Swift, testes automatizados, CI/CD com GitHub Actions e Fastlane, code review e '
        'mentoria. Hoje também desenvolvo back-end em Go.',
  );

  static String cvPath(Lang lang) => lang == Lang.pt ? 'cv/cv_marcos_lima_pt.pdf' : 'cv/cv_marcos_lima_en.pdf';
}

class Metric {
  const Metric(this.value, this.label, this.source);
  final Tx value;
  final Tx label;
  final String source;
}

const metrics = [
  Metric(
    Tx('6s → 2.5s', '6s → 2,5s'),
    Tx('app startup after the DDD rewrite', 'inicialização após a reescrita com DDD'),
    'IATrain',
  ),
  Metric(Tx.same('5'), Tx('internal field-safety libraries', 'bibliotecas internas de segurança em campo'), 'Brisanet'),
  Metric(Tx.same('50'), Tx('automated tests + 1 E2E', 'testes automatizados + 1 E2E'), 'IATrain'),
  Metric(Tx.same('~150'), Tx('active paying users', 'usuários ativos pagantes'), 'IATrain'),
  Metric(
    Tx('Merit', 'Mérito'),
    Tx(
      'innovation award for rewriting a library that blocked technicians',
      'de inovação por reescrever uma biblioteca que travava os técnicos',
    ),
    'Brisanet',
  ),
];

class Job {
  const Job({
    required this.company,
    required this.role,
    required this.period,
    required this.context,
    required this.bullets,
    required this.stack,
    this.note,
  });
  final String company;
  final Tx role;
  final Tx period;
  final Tx context;
  final List<Tx> bullets;
  final List<String> stack;
  final Tx? note;
}

const jobs = [
  Job(
    company: 'Brisanet Telecomunicações',
    role: Tx('Software Engineer (Junior)', 'Engenheiro de Software (Júnior)'),
    period: Tx('Mar 2025 – Nov 2026', 'mar/2025 – nov/2026'),
    context: Tx(
      '14-person team building apps and libraries for field technicians.',
      'Time de 14 pessoas, apps e bibliotecas para os técnicos de campo.',
    ),
    bullets: [
      Tx(
        'Built an ecosystem of 5 internal field-safety libraries, used by every Brisanet technician.',
        'Criei um ecossistema de 5 bibliotecas internas de segurança em campo, usadas por todos os técnicos da Brisanet.',
      ),
      Tx(
        'Received an innovation merit award for rewriting a library that was blocking technicians\' work at scale.',
        'Recebi mérito de inovação por reescrever uma biblioteca que travava em massa o trabalho dos técnicos.',
      ),
      Tx(
        'Flutter apps with Clean Architecture + MobX, published on the Play Store and App Store; also worked on a native Java app.',
        'Apps Flutter com Clean Architecture + MobX, publicados na Play Store e App Store; também trabalhei em um app nativo em Java.',
      ),
      Tx(
        'Shared the mentoring of 2 interns for 6 months; daily code review as author and reviewer.',
        'Dividi a mentoria de 2 estagiários por 6 meses; code review diário como autor e revisor.',
      ),
    ],
    stack: ['Flutter', 'MobX', 'Clean Architecture', 'Java'],
    note: Tx('Internal code — details in interview.', 'Código interno, detalhes em entrevista.'),
  ),
  Job(
    company: 'IATrain',
    role: Tx('Software Engineer (Junior)', 'Engenheiro de Software (Júnior)'),
    period: Tx('Apr 2024 – present', 'abr/2024 – atual'),
    context: Tx(
      'Training app for Android and iOS with ~150 active paying users; 5-person team.',
      'App de treinos para Android e iOS com ~150 usuários ativos pagantes; time de 5 pessoas.',
    ),
    bullets: [
      Tx(
        'Rewrote the codebase with DDD: startup dropped from 6 s to 2.5 s (-58%), with fewer crashes and better store ratings.',
        'Reescrevi a base de código com DDD: a inicialização caiu de 6 s para 2,5 s (-58%), com menos crashes e melhores avaliações nas lojas.',
      ),
      Tx(
        'Suite of 50 tests (unit, widget and integration) + 1 E2E test, covering JSON parsing and grey-screen failures.',
        'Suíte de 50 testes (unitários, de widget e de integração) + 1 teste E2E, cobrindo o parsing de JSON e as falhas de tela cinza.',
      ),
      Tx(
        'CI/CD with GitHub Actions + Fastlane: tests on every commit and automatic deploy of commits tagged "release" (previously all manual).',
        'CI/CD com GitHub Actions + Fastlane: testes em todo commit e deploy automático dos commits marcados como "release" (antes era tudo manual).',
      ),
      Tx(
        'Staging environment with the back-end in Docker, on an internal server reached through Tailscale and exposed via ngrok.',
        'Ambiente de homologação com o back-end em Docker, num servidor interno acessado por Tailscale e exposto via ngrok.',
      ),
      Tx(
        'Native features in Kotlin and Swift (home-screen widgets, custom notifications).',
        'Recursos nativos em Kotlin e Swift (widgets de tela inicial, notificações personalizadas).',
      ),
      Tx(
        'Payments, subscriptions and workout components; rebuilt the whole UI from the designer\'s layouts; app translated into 5+ languages.',
        'Pagamentos, assinatura e componentes de treino; recriei toda a UI a partir dos layouts da designer; app traduzido para 5+ idiomas.',
      ),
      Tx('Mentored 1 developer; continuous code review.', 'Mentorei 1 desenvolvedor; code review contínuo.'),
    ],
    stack: ['Flutter', 'DDD', 'Kotlin', 'Swift', 'GitHub Actions', 'Fastlane', 'Docker'],
  ),
  Job(
    company: 'TBKoch',
    role: Tx('Undergraduate Research', 'Iniciação Científica'),
    period: Tx('Mar 2021 – Aug 2023', 'mar/2021 – ago/2023'),
    context: Tx('Computer vision for tuberculosis diagnosis.', 'Visão computacional para diagnóstico de tuberculose.'),
    bullets: [
      Tx(
        'Computer vision model that classifies tuberculosis bacilli with 83% accuracy (1,500-image dataset).',
        'Modelo de visão computacional que classifica bacilos de tuberculose com 83% de acurácia (dataset de 1.500 imagens).',
      ),
      Tx(
        'App to access the model + 2 APIs (Node.js and Flask).',
        'App de acesso ao modelo + 2 APIs (Node.js e Flask).',
      ),
    ],
    stack: ['Python', 'Flutter', 'Node.js', 'Flask'],
  ),
];

class OtherProject {
  const OtherProject({
    required this.name,
    required this.summary,
    required this.stack,
    required this.thumb,
    this.url,
    this.screenshot,
  });
  final String name;
  final Tx summary;
  final List<String> stack;
  final String thumb; // texto monoespaçado da miniatura abstrata
  final String? screenshot; // print real do app (substitui a miniatura)
  final String? url;
}

const otherProjects = [
  OtherProject(
    name: 'Finance',
    summary: Tx(
      'Personal finance with categorized income and expenses and savings goals. Nest.js API hosted on Render.',
      'Finanças com receitas e despesas categorizadas e metas de economia. API Nest.js hospedada no Render.',
    ),
    stack: ['Flutter', 'Nest.js', 'PostgreSQL', 'Render'],
    thumb: 'goal ▓▓▓▓░░',
    screenshot: 'assets/images/prints/finance_home.png',
    url: 'https://github.com/DevDaleee/Finance-Mobile',
  ),
  OtherProject(
    name: 'Minecraft Mistery Hunt',
    summary: Tx(
      'Daily guessing game. Tested at the university with 30 users for 2 weeks.',
      'Jogo diário de adivinhação. Testado na universidade com 30 usuários por 2 semanas.',
    ),
    stack: ['Flutter', 'Firebase', 'Nest.js'],
    thumb: 'Daily #128',
    url: 'https://github.com/DevDaleee/MMH',
  ),
  OtherProject(
    name: 'TB-Koch App',
    summary: Tx(
      'App to access the tuberculosis classification model (83% accuracy, 1,500-image dataset).',
      'App de acesso ao modelo de classificação de tuberculose (83% de acurácia, dataset de 1.500 imagens).',
    ),
    stack: ['Flutter', 'Node.js', 'Flask'],
    thumb: 'acc = 0.83',
    url: 'https://github.com/PauloHenrique-UFPI/APP-KOCH',
  ),
  OtherProject(
    name: 'Green Grocer',
    summary: Tx('Virtual grocery store.', 'Quitanda virtual.'),
    stack: ['Flutter'],
    thumb: 'cart (3)',
    url: 'https://github.com/DevDaleee/GreenGrocery',
  ),
];

class StackGroup {
  const StackGroup(this.title, this.items);
  final Tx title;
  final List<String> items;
}

const stackGroups = [
  StackGroup(Tx('Mobile', 'Mobile'), ['Flutter', 'Dart', 'MobX', 'Provider', 'GetX', 'Kotlin', 'Swift', 'Java']),
  StackGroup(Tx('Back-end', 'Back-end'), [
    'Go',
    'chi',
    'pgx',
    'sqlc',
    'REST',
    'Microservices',
    'NATS JetStream',
    'JWT',
    'Nest.js',
    'Node.js',
    'FastAPI',
    'Flask',
    'Python',
  ]),
  StackGroup(Tx('Quality & delivery', 'Qualidade e entrega'), [
    'Unit / widget / integration / E2E tests',
    'GitHub Actions',
    'Fastlane',
    'Play Store',
    'App Store',
  ]),
  StackGroup(Tx('Data & infra', 'Dados e infra'), [
    'PostgreSQL',
    'Firebase',
    'Docker',
    'Docker Compose',
    'Nginx',
    'Tailscale',
    'ngrok',
    'Git / GitHub',
  ]),
];

const practices = Tx(
  'Practices: Clean Architecture, DDD, Clean Code, code review, mentoring, i18n, computer vision.',
  'Práticas: Clean Architecture, DDD, Clean Code, code review, mentoria, i18n, visão computacional.',
);

class Education {
  const Education(this.title, this.school, this.period);
  final Tx title;
  final String school;
  final Tx period;
}

const education = [
  Education(
    Tx('MSc in Computer Science', 'Mestrado em Ciência da Computação'),
    'UFPI',
    Tx('Feb 2026 – present', 'fev/2026 – atual'),
  ),
  Education(
    Tx('BSc in Information Systems', 'Bacharelado em Sistemas de Informação'),
    'UFPI',
    Tx('Mar 2019 – Aug 2025', 'mar/2019 – ago/2025'),
  ),
  Education(
    Tx('Technical degree in Computer Networks', 'Técnico em Redes de Computadores'),
    'EEEP Joaquim Filomeno Noronha',
    Tx('2019', '2019'),
  ),
];

const languages = [
  (Tx('Portuguese', 'Português'), Tx('native', 'nativo')),
  (
    Tx('English', 'Inglês'),
    Tx('advanced, C1 (Duolingo English Test 2026)', 'avançado, C1 (Duolingo English Test 2026)'),
  ),
  (Tx('Spanish', 'Espanhol'), Tx('basic', 'básico')),
];
