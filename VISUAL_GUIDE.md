# 📊 Diagrama Visual dos Padrões

## Fluxo de Dados: Presenter

```
┌─────────────────────────────────┐
│   Database (Posts table)         │
├─────────────────────────────────┤
│ id: 1                           │
│ title: "Very Long Title..."     │
│ content: "Lorem ipsum..."       │
│ published_at: 2026-04-30        │
└─────────────────────────────────┘
            ↓
┌─────────────────────────────────┐
│   Post Model (ActiveRecord)     │
├─────────────────────────────────┤
│ @post.title                     │
│ @post.content                   │
│ @post.published_at              │
└─────────────────────────────────┘
            ↓
┌─────────────────────────────────┐
│   PostPresenter                 │
├─────────────────────────────────┤
│ formatted_title                 │
│   → "Very Long Title..."        │
│ preview_content                 │
│   → "Lorem ipsum..." (truncado) │
│ formatted_published_at          │
│   → "30 de abril de 2026"       │
└─────────────────────────────────┘
            ↓
┌─────────────────────────────────┐
│   HTML View                     │
├─────────────────────────────────┤
│ <h1>Very Long Title...</h1>    │
│ <p>Lorem ipsum...</p>           │
│ <small>30 de abril...</small>   │
└─────────────────────────────────┘
```

---

## Fluxo de Dados: View Object

```
┌────────────────┐    ┌────────────────┐    ┌────────────────┐
│  Post Model    │    │ Comments Model │    │ Author Model   │
├────────────────┤    ├────────────────┤    ├────────────────┤
│ title          │    │ content        │    │ name           │
│ created_at     │    │ author_id      │    │ email          │
│ published_at   │    │ post_id        │    │ posts (count)  │
└────────────────┘    └────────────────┘    └────────────────┘
      ↓                      ↓                      ↓
      └──────────────────────┼──────────────────────┘
                             ↓
         ┌─────────────────────────────────────┐
         │  PostStatsViewObject                │
         ├─────────────────────────────────────┤
         │ total_comments          → 15        │
         │ unique_commenters       → 8         │
         │ engagement_score        → 85        │
         │ engagement_level        → "Alto"    │
         │ time_ago_label          → "2 dias"  │
         │ author_posts_count      → 5         │
         │ should_feature?         → true      │
         │ should_promote?         → false     │
         └─────────────────────────────────────┘
                             ↓
              ┌──────────────────────────┐
              │   Dashboard / Detail     │
              │   View with Statistics   │
              └──────────────────────────┘
```

---

## Arquitetura em Camadas

```
┌─────────────────────────────────────────────────────────┐
│                    PRESENTATION LAYER                   │
│  HTML Views (.html.erb) - Exibe dados formatados        │
├─────────────────────────────────────────────────────────┤
│  @presenter          │  @stats           │  helpers     │
│  PostPresenter       │  ViewObject       │  h()         │
└─────────────────────────────────────────────────────────┘
                             ↑
┌─────────────────────────────────────────────────────────┐
│              PRESENTATION LOGIC LAYER                   │
│  - PostPresenter    (formato simples)                   │
│  - PostStatsViewObject (agregação complexa)            │
└─────────────────────────────────────────────────────────┘
                             ↑
┌─────────────────────────────────────────────────────────┐
│                CONTROLLER LAYER                         │
│  PostsController                                        │
│  - Fetcha dados                                         │
│  - Envolve em Presenter/ViewObject                      │
│  - Passa para view                                      │
└─────────────────────────────────────────────────────────┘
                             ↑
┌─────────────────────────────────────────────────────────┐
│                  BUSINESS LOGIC LAYER                   │
│  - Services                                             │
│  - Scopes                                               │
│  - Validators                                           │
└─────────────────────────────────────────────────────────┘
                             ↑
┌─────────────────────────────────────────────────────────┐
│                  MODELS LAYER                           │
│  Post, Author, Comment (ActiveRecord)                   │
│  - Validações                                           │
│  - Associações                                          │
│  - Scopes                                               │
└─────────────────────────────────────────────────────────┘
                             ↑
┌─────────────────────────────────────────────────────────┐
│                  DATABASE LAYER                         │
│  PostgreSQL / SQLite / MySQL                            │
└─────────────────────────────────────────────────────────┘
```

---

## Comparação Visual: Com vs Sem Padrões

### ❌ SEM PADRÕES (Anti-pattern)

```
         Controller
            ↓
         @post
            ↓
      View (logic heavy)
      ├── <% @post.title.truncate(50) %>
      ├── <% @post.content.truncate(150) %>
      ├── <% @post.published_at.strftime(...) %>
      └── <% if @post.comments.count > 5 %>
              <% logic complexa %>
          <% end %>

PROBLEMAS:
❌ Lógica espalhada na view
❌ Difícil de testar
❌ Acoplamento forte
❌ Código duplicado
```

### ✅ COM PADRÕES (Best practices)

```
Controller
├── Fetch Post
├── Wrap in Presenter
└── Wrap in ViewObject
     ↓
View (clean)
├── <%= @presenter.formatted_title %>
├── <%= @presenter.preview_content %>
├── <%= @presenter.formatted_published_at %>
└── <% if @stats.should_feature? %>
        ⭐ Featured
    <% end %>

BENEFÍCIOS:
✅ View limpa
✅ Fácil de testar
✅ Baixo acoplamento
✅ Sem duplicação
✅ Reutilizável
```

---

## Estrutura de Pastas do Projeto

```
blog_demo/
├── app/
│   ├── controllers/
│   │   └── posts_controller.rb          ← Usa Presenter + ViewObject
│   ├── models/
│   │   ├── author.rb
│   │   ├── post.rb
│   │   └── comment.rb
│   ├── presenters/                      ← 🎭 NOVO
│   │   └── post_presenter.rb
│   ├── view_objects/                    ← 📊 NOVO
│   │   └── post_stats_view_object.rb
│   └── views/
│       └── posts/
│           ├── index.html.erb           ← Usa Presenter
│           └── show.html.erb            ← Usa Presenter + ViewObject
├── test/
│   ├── presenters/                      ← Testes
│   │   └── post_presenter_test.rb
│   └── view_objects/                    ← Testes
│       └── post_stats_view_object_test.rb
├── db/
│   ├── seeds.rb
│   └── migrate/...
├── config/
│   └── routes.rb
├── MARKDOWN_README.md                   ← Documentação principal
└── IMPLEMENTATION_GUIDE.md              ← Guia detalhado
```

---

## Fluxo de Request: Exemplo Completo

```
User Request: GET /posts/1
    ↓
┌──────────────────────────────────┐
│ Rails Router Match               │
│ /posts/1 → posts#show            │
└──────────────────────────────────┘
    ↓
┌──────────────────────────────────┐
│ PostsController#show             │
│                                  │
│ post = Post.find(params[:id])   │
│ @presenter = PostPresenter.new   │
│ @stats = PostStatsViewObject.new │
│ render :show                     │
└──────────────────────────────────┘
    ↓
┌──────────────────────────────────┐
│ post_presenter.rb                │
│ - formula dados para exibição    │
│ - formata datas, strings         │
│ - acessa @post                   │
└──────────────────────────────────┘
    ↓
┌──────────────────────────────────┐
│ post_stats_view_object.rb        │
│ - agrega dados complexos         │
│ - calcula scores                 │
│ - acessa múltiplos modelos       │
└──────────────────────────────────┘
    ↓
┌──────────────────────────────────┐
│ ERB Template (show.html.erb)     │
│                                  │
│ <h1><%= @presenter.title %></h1> │
│ <p><%= @stats.summary %></p>     │
└──────────────────────────────────┘
    ↓
┌──────────────────────────────────┐
│ HTML Response                    │
│ (enviado ao navegador)           │
└──────────────────────────────────┘
```

---

## Ciclo de Vida do Presenter

```
┌─────────────────────┐
│  1. Instantiate     │
│  presenter =        │
│    PostPresenter    │
│    .new(post)       │
└─────────────────────┘
         ↓
┌─────────────────────┐
│  2. Call Methods    │
│  @presenter         │
│    .formatted_...   │
│    .preview_...     │
└─────────────────────┘
         ↓
┌─────────────────────┐
│  3. In View         │
│  <%= pipe           │
│      to ERB %>      │
└─────────────────────┘
         ↓
┌─────────────────────┐
│  4. HTML Output     │
│  <h1>Formatted</h1> │
│  <p>Preview</p>     │
└─────────────────────┘
         ↓
┌─────────────────────┐
│  5. Browser Render  │
│  User sees HTML     │
└─────────────────────┘
```

---

## Decision Tree: Presenter vs ViewObject

```
                 ┌─────────────────────────────┐
                 │  Preciso formatar dados?    │
                 └──────────┬──────────────────┘
                    ├─ SIM  │   NÃO
                    ▼       ▼
            PRESENTER?   Mais lógica?
                            │
                     ┌──────┴─────┐
                   SIM           NÃO
                    ▼            ▼
             VIEW OBJECT    Deixar na view
                            (Simple case)

Example:
─────────────────────────────────────────

"Quero truncar o título"
  └─→ Presenter ✓

"Quero calcular engagement score"
  └─→ ViewObject ✓

"Quero formatar data"
  └─→ Presenter ✓

"Quero agregar estatísticas de múltiplos modelos"
  └─→ ViewObject ✓

"Quero mostrar um se/senão simples"
  └─→View ou ViewObject (depende da complexidade)
```

---

## Métricas de Sucesso

```
┌─────────────────────────────────────────────────────────┐
│  Aplicação SEM Padrões                                  │
├─────────────────────────────────────────────────────────┤
│  Linhas de código na view:  500+                        │
│  Reutilização:             Baixa (20%)                  │
│  Testabilidade:            Difícil                      │
│  Tempo de manutenção:      Alto                         │
│  Acoplamento:              Forte                        │
└─────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────┐
│  Aplicação COM Padrões (Presenter + ViewObject)        │
├─────────────────────────────────────────────────────────┤
│  Linhas de código na view:  100 (↓ 80%)                │
│  Reutilização:             Alta (80%)                   │
│  Testabilidade:            Fácil ✓                      │
│  Tempo de manutenção:      Baixo ↓                      │
│  Acoplamento:              Fraco ↓                      │
└─────────────────────────────────────────────────────────┘
```

---

## Relacionamento Entre Objetos

```
┌─────────────────────────────────────────────────────────┐
│                   Post Model                            │
└─────────────────────────────────────────────────────────┘
           ↑                                    ↑
           │ Wrapped by                        │ Data source
           │                                   │
    ┌──────┴────────┐                  ┌──────┴────────┐
    │               │                  │               │
    ▼               ▼                  ▼               ▼
┌────────────┐  ┌──────────────┐  ┌────────────┐  ┌─────────────┐
│Presenter   │  │ ViewObject   │  │ Comment    │  │Author       │
├────────────┤  ├──────────────┤  ├────────────┤  ├─────────────┤
│formatted_* │  │total_comments│  │content     │  │name         │
│preview_*   │  │engagement_*  │  │post_id     │  │email        │
│status_*    │  │should_*      │  │author_id   │  │posts (many) │
└────────────┘  └──────────────┘  └────────────┘  └─────────────┘
     ↓                 ↓
     └────────┬────────┘
              ▼
        HTML View
```

---

## Boas Práticas em uma Imagem

```
✅ CORRETO

Controller:
  @presenter = PostPresenter.new(post)
  @stats = PostStatsViewObject.new(post)

Presenter:
  def formatted_title
    @post.title.truncate(50)
  end

ViewObject:
  def engagement_score
    (total_comments * 10) + bonus_points
  end

View:
  <%= @presenter.formatted_title %>
  <%= @stats.engagement_badge %>


❌ INCORRETO

Controller:
  @post = Post.find(id)
  # lógica aqui

Presenter:
  def calculate_score  # NÃO! ViewObject para isso
    ...
  end

ViewObject:
  def formatted_title  # NÃO! Presenter para isso
    ...
  end

View:
  <% if @post.comments.count > @post.views %>
    ⭐ Featured  <!-- NÃO! Lógica na view -->
  <% end %>
```

---

**Visualizações criadas para melhor compreensão técnica! 🎯**
