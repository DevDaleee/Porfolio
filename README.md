<div align="center">

<img src="portfolio_flutter/web/og-image.jpg" alt="Marcos Lima, Software Engineer · Flutter + Go" width="100%">

# Portfólio · Marcos Lima

**Engenheiro de Software, Flutter + Go.** Apps mobile de ponta a ponta, da tela em Flutter ao serviço em Go por trás dela.

[![Site](https://img.shields.io/badge/site-devdaleee--portfolio.web.app-00ADD8?style=for-the-badge&logo=firebase&logoColor=white&labelColor=0B0F14)](https://devdaleee-portfolio.web.app)
[![LinkedIn](https://img.shields.io/badge/LinkedIn-Marcos_Lima-54C5F8?style=for-the-badge&logo=linkedin&logoColor=white&labelColor=0B0F14)](https://linkedin.com/in/marcos-dalessandro-c-148250191)

![Flutter](https://img.shields.io/badge/Flutter-3.50-54C5F8?logo=flutter&logoColor=white&labelColor=0B0F14)
![Dart](https://img.shields.io/badge/Dart-WebAssembly-02569B?logo=dart&logoColor=white&labelColor=0B0F14)
![Go](https://img.shields.io/badge/Go-API-00ADD8?logo=go&logoColor=white&labelColor=0B0F14)
![Firebase Hosting](https://img.shields.io/badge/Firebase-Hosting-FFCA28?logo=firebase&logoColor=white&labelColor=0B0F14)
![GitHub Actions](https://img.shields.io/badge/CI%2FCD-GitHub_Actions-3FB950?logo=githubactions&logoColor=white&labelColor=0B0F14)

</div>

---

## O que é

Meu portfólio, feito do zero em **Flutter Web** e compilado para **WebAssembly**. A ideia do topo ("Phone + Terminal") resume como eu trabalho: um celular rodando um app Flutter ao lado de um terminal com os logs dos serviços Go. Ao tocar no livro do app, o progresso sobe, um pulso percorre a linha até o terminal e cada serviço registra o que fez:

```text
[gateway] PATCH /api/books/42 200 4ms
[books]   book.updated id=42 progress=65
[nats]    publish books.events seq=1082
[stats]   consumed seq=1082 (idempotent) ✓
```

Cada ação percorre o caminho inteiro, do toque na tela ao consumidor do evento.

## Destaques do site

| | |
|---|---|
| **Animação do topo** | Linha conectora desenhada com `CustomPainter`, recalculada a cada layout (vertical no celular). Toca sozinha a cada 4 s e para quando o usuário interage ou pede redução de movimento. |
| **PT / EN** | Todos os textos nos dois idiomas, escolha salva no navegador e idioma detectado na primeira visita. O botão "Baixar CV" entrega o currículo no idioma ativo. |
| **SEO em Flutter** | Conteúdo completo em HTML estático, árvore de semântica ligada (títulos viram `h1`–`h3`, links viram `<a href>`), Open Graph, JSON-LD, `robots.txt` e `sitemap.xml`. |
| **Acessibilidade** | Foco visível na navegação por teclado, contraste testado e textos alternativos nas imagens. |
| **Métricas reais** | Nada de "400 xícaras de café": só números do CV, como o tempo de inicialização de 6 s → 2,5 s e os 50 testes automatizados. |

## Projetos em destaque

<table>
  <tr>
    <td align="center" width="50%">
      <img src="prints/library_home.png" alt="App Biblioteca Pessoal" width="240"><br>
      <b><a href="https://github.com/DevDaleee/my-personal-lib">Biblioteca Pessoal</a></b><br>
      <sub>Microsserviços em Go (chi, pgx, sqlc), NATS JetStream com consumidor idempotente, Nginx + JWT, Docker Compose e cliente Flutter web.</sub>
    </td>
    <td align="center" width="50%">
      <img src="prints/finance_home.png" alt="App Finance" width="240"><br>
      <b><a href="https://github.com/DevDaleee/Finance-Mobile">Finance</a></b><br>
      <sub>Receitas e despesas categorizadas e metas de economia. Flutter + API Nest.js + PostgreSQL, hospedada no Render.</sub>
    </td>
  </tr>
</table>

<sub>Prints feitos com dados de teste.</sub>

O site também traz os estudos de caso do **IATrain** (app de treinos com ~150 usuários pagantes) e das **bibliotecas de segurança em campo da Brisanet**, além do Minecraft Mistery Hunt, do TB-Koch e do Green Grocer.

## Como funciona

```mermaid
flowchart LR
    V[visitante] --> H[Firebase Hosting<br/>Flutter Web / WASM]
    H -- "GET /api/projects" --> A[API em Go<br/>Render]
    H -. "API dormindo?" .-> J[projects.json<br/>embutido no app]
```

```mermaid
flowchart LR
    P[push na main] --> GA[GitHub Actions]
    GA --> T1[flutter analyze + test]
    T1 --> B[flutter build web --wasm] --> FH[Firebase Hosting]
    GA --> T2[go vet + go test + docker build]
    P --> R[Render: deploy da API]
    PR[pull request] --> GA
    GA -. preview .-> L[link temporário no PR]
```

- **Hospedagem gratuita**: Firebase Hosting (plano Spark), sem VPS nem domínio pago.
- **Carregamento**: enquanto o Flutter inicia, o visitante (e o Google) já vê o conteúdo em HTML.
- **Endereço antigo**: o `index.html` da raiz redireciona `devdaleee.github.io/Porfolio` para o site novo.

### A API em Go

A seção "Outros projetos" vem de uma API pequena em Go (`api/`), só com a biblioteca padrão:

| Rota | O que faz |
|---|---|
| `GET /api/projects` | Catálogo de projetos em JSON (EN e PT), com `ETag` e cache de 5 minutos |
| `GET /healthz` | Health check do Render |

- **Nunca bloqueia o site**: o plano gratuito do Render dorme e leva perto de um minuto para acordar. O app desenha na hora com a cópia embutida (`assets/data/projects.json`) e troca pela resposta da API quando ela chega. O rodapé só diz "built with Flutter + a Go API" quando a lista veio mesmo da API.
- **Uma fonte só**: a API embute `projects.json` no binário (`go:embed`); um teste em Go falha se a cópia do app divergir.
- **Pronta para produção, mesmo pequena**: CORS restrito ao site, timeouts no servidor, desligamento gracioso, logs estruturados (`slog`), imagem Docker de 14 MB (distroless, usuário sem privilégios) e testes com `-race`.

## Estrutura

```text
.
├── api/                        # API em Go (/api/projects)
│   ├── internal/projects/      # catálogo (projects.json), handler e testes
│   ├── internal/httpx/         # CORS e logs
│   ├── main.go
│   └── Dockerfile
├── portfolio_flutter/          # o site
│   ├── lib/
│   │   ├── data/content.dart   # todo o conteúdo, em EN e PT
│   │   ├── data/projects_repo.dart # lista de projetos: cópia local + API
│   │   ├── sections/           # topo, experiência, projetos, stack, contato
│   │   ├── widgets/            # celular + terminal, componentes comuns
│   │   ├── i18n.dart           # troca de idioma
│   │   └── theme.dart          # cores e tipografia do design system
│   ├── web/                    # index.html com SEO, sitemap, robots, CVs
│   └── firebase.json
├── .github/workflows/          # build, testes e deploy automáticos
├── render.yaml                 # blueprint da API no Render
├── cv/                         # currículos originais (PT e EN)
├── prints/                     # prints originais dos apps
└── index.html                  # redirecionamento do GitHub Pages
```

## Rodar localmente

```bash
cd portfolio_flutter
flutter pub get
flutter run -d chrome
```

Build de produção:

```bash
flutter build web --release --wasm
firebase deploy --only hosting   # deploy manual; na main o GitHub Actions faz isso sozinho
```

API local (em outro terminal):

```bash
cd api
go test ./...
go run .                                   # http://localhost:8080/api/projects
cd ../portfolio_flutter
flutter run -d chrome --dart-define=API_URL=http://localhost:8080
```

Todo o conteúdo fica em `lib/data/content.dart`, menos a lista de "Outros projetos", que fica em `api/internal/projects/projects.json` (copie para `portfolio_flutter/assets/data/` ao editar). Ao mudar um texto importante, atualize também o bloco `#seo-content` de `web/index.html`, que é o que o Google lê.

## Design

Fundo `#0B0F14`, destaque Go `#00ADD8`, Flutter `#54C5F8` e verde de log `#3FB950`. Tipografia **Inter** nos textos e **JetBrains Mono** no código, nas métricas e nos chips. Sem barras de porcentagem de skill, sem imagens de banco e sem emojis.

---

<div align="center">
<sub>Feito com Flutter · Picos, Piauí, Brasil</sub>
</div>
