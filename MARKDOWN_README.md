# 🎯 Blog Demo - Padrões View Objects e Presenters em Rails

Uma aplicação Rails simples que demonstra duas práticas essenciais de arquitetura: **Presenters** e **View Objects**.

## 📋 Estrutura do Projeto

```
app/
├── models/
│   ├── author.rb          # Autor dos posts
│   ├── post.rb            # Post do blog
│   └── comment.rb         # Comentários nos posts
├── controllers/
│   └── posts_controller.rb # Controller que usa Presenter e ViewObject
├── presenters/            # 🎭 Padrão Presenter
│   └── post_presenter.rb
├── view_objects/          # 📊 Padrão View Object
│   └── post_stats_view_object.rb
└── views/posts/
    ├── index.html.erb     # Lista com Presenter
    └── show.html.erb      # Detalhes com Presenter + ViewObject
```

## 🎭 O que é um Presenter?

Um **Presenter** encapsula a lógica de **formatação** de dados de um objeto para apresentação nas views.

### Características:
- ✅ Responsabilidade: **Formatar dados**
- ✅ Dados: Um objeto (ex: Post)
- ✅ Lógica: Simples (truncar, formatar datas, etc)
- ✅ Reutilização: Altíssima (usado em múltiplas views)
- ✅ Localização: `app/presenters/`

### Métodos do PostPresenter:
```ruby
presenter = PostPresenter.new(post)

# Formatação de strings
presenter.formatted_title        # => "Introdução aos Padrões..."
presenter.preview_content        # => "Neste artigo exploraremos..."
presenter.status_badge           # => "<span class='text-success'>✓ Publicado</span>"

# Formatação de dados relacionados
presenter.formatted_published_at # => "30 de abril de 2026 às 15:30"
presenter.author_name            # => "João Silva"
presenter.author_full_info       # => "João Silva (joao@example.com)"

# Status e flags
presenter.publication_status     # => "✓ Publicado" ou "○ Rascunho"
presenter.status_color_class     # => "text-success" ou "text-secondary"
```

### Uso na View:
```erb
<%= link_to @presenter.formatted_title, post_path(@presenter.id) %>
<h6><%= @presenter.author_name %></h6>
<p><%= @presenter.preview_content %></p>
<small><%= @presenter.formatted_published_at %></small>
```

---

## 📊 O que é um View Object?

Um **View Object** agrega dados **complexos** de múltiplas fontes para apresentação estruturada.

### Características:
- ✅ Responsabilidade: **Agregar dados complexos**
- ✅ Dados: Múltiplas fontes (Ex: Post, Comments, Author)
- ✅ Lógica: Complexa (cálculos, agregações)
- ✅ Reutilização: Alta (usado em views complexas)
- ✅ Localização: `app/view_objects/`

### Métodos do PostStatsViewObject:
```ruby
stats = PostStatsViewObject.new(post)

# Estatísticas de comentários
stats.total_comments       # => 15
stats.unique_commenters    # => 8
stats.comment_summary      # => "15 comentários, 8 autores"

# Engajamento
stats.engagement_score     # => 85
stats.engagement_level     # => "Alto"
stats.engagement_badge     # => "🟢 Alto"

# Recência
stats.hours_since_creation # => 42
stats.time_ago_label       # => "Há 2 dias"

# Informações do autor
stats.author_posts_count   # => 5
stats.author_stats         # => { posts: 5, comments: 23 }

# Recomendações
stats.should_feature?      # => true (destaque na homepage?)
stats.should_promote?      # => false (newsletter?)

# Relatório completo
stats.summary              # => { title: "...", comments: 15, ... }
```

### Uso na View:
```erb
<div class="alert alert-warning">
  <%= @stats.engagement_badge %> (Score: <%= @stats.engagement_score %>/100)
</div>

<% if @stats.should_feature? %>
  <div class="alert alert-success">⭐ Destaque na homepage!</div>
<% end %>

<p><%= @stats.comment_summary %></p>
<p>Publicado <%= @stats.time_ago_label %></p>
```

---

## 🔄 Presenter vs ViewObject

| Aspecto | Presenter | ViewObject |
|---------|-----------|-----------|
| **Foco Principal** | Formatação de dados | Agregação de dados |
| **Responsabilidade** | Transformar um objeto em apresentável | Combinar múltiplas fontes |
| **Quantidade de Dados** | Um objeto | Múltiplos objetos |
| **Complexidade Lógica** | Simples | Complexa |
| **Exemplo** | `formatted_date`, `preview_text` | `engagement_score`, `summary` |
| **Reutilização** | Muito alta (muitas views) | Alta (poucas views complexas) |
| **Teste** | Fácil, isolado | Mais complexo, múltiplas dependências |

### Quando usar cada um?

#### Use **Presenter** quando:
- ✅ Precisa formatar um atributo de um modelo
- ✅ Evitar lógica de apresentação nas views
- ✅ Reutilizar formatação em múltiplas views
- ✅ Exemplos: datas, telefones, moeda, truncage

#### Use **View Object** quando:
- ✅ Precisa agregar dados de múltiplos modelos
- ✅ Calcular valores complexos (stats, scores)
- ✅ Tomar decisões baseado em múltiplos dados
- ✅ Exemplos: estatísticas, dashboards, resumos

---

## 🚀 Como Rodara Aplicação

### Instalação

```bash
cd blog_demo
bundle install
```

### Setup do Banco de Dados

```bash
rails db:create
rails db:migrate
rails db:seed  # Cria dados de exemplo
```

### Rodar o servidor

```bash
rails server
```

Acesse: `http://localhost:3000`

---

## 📁 Estrutura de Arquivos Principais

### [app/presenters/post_presenter.rb](app/presenters/post_presenter.rb)
Define como um Post deve ser apresentado na view.

```ruby
class PostPresenter
  def initialize(post)
    @post = post
  end

  def formatted_title
    @post.title.truncate(50)
  end

  def formatted_published_at
    @post.published_at.strftime('%d de %B de %Y às %H:%M')
  end
end
```

### [app/view_objects/post_stats_view_object.rb](app/view_objects/post_stats_view_object.rb)
Agrega dados complexos de múltiplas fontes.

```ruby
class PostStatsViewObject
  def initialize(post)
    @post = post
  end

  def engagement_score
    (total_comments * 10) + (unique_commenters * 15)
  end

  def summary
    { title: @post.title, comments: total_comments, ... }
  end
end
```

### [app/controllers/posts_controller.rb](app/controllers/posts_controller.rb)
Usa Presenter e ViewObject para preparar dados.

```ruby
class PostsController < ApplicationController
  def index
    @posts = Post.all.map { |post| PostPresenter.new(post) }
  end

  def show
    post = Post.find(params[:id])
    @presenter = PostPresenter.new(post)
    @stats = PostStatsViewObject.new(post)
  end
end
```

---

## 🔍 Exemplos de Uso

### No Controller
```ruby
def show
  post = Post.find(params[:id])
  
  # Presenter para formatar um post
  @presenter = PostPresenter.new(post)
  
  # ViewObject para agregar estatísticas
  @stats = PostStatsViewObject.new(post)
  
  # Helper para teste ou lógica
  redirect_to root_path if @stats.should_feature?
end
```

### Na View (index)
```erb
<% @posts.each do |presenter| %>
  <h5><%= link_to presenter.formatted_title, post_path(presenter.id) %></h5>
  <p><%= presenter.preview_content %></p>
  <small><%= presenter.formatted_published_at %></small>
<% end %>
```

### Na View (show)
```erb
<h1><%= @presenter.title %></h1>
<p>Por <%= @presenter.author_name %></p>

<div class="stats">
  <p><%= @stats.comment_summary %></p>
  <p><%= @stats.engagement_badge %> Score: <%= @stats.engagement_score %></p>
  <% if @stats.should_feature? %>
    ⭐ Featured Post
  <% end %>
</div>
```

---

## 🧪 Testando

### Teste do Presenter
```ruby
describe PostPresenter do
  let(:post) { Post.create(title: "Hello World", published_at: 2.days.ago) }
  let(:presenter) { PostPresenter.new(post) }

  it "truncates title" do
    expect(presenter.formatted_title.length).to be <= 50
  end

  it "formats published date" do
    expect(presenter.formatted_published_at).to match(/\d+ de .+ de \d+/)
  end
end
```

### Teste do ViewObject
```ruby
describe PostStatsViewObject do
  let(:post) { Post.create(title: "Test") }
  let(:stats) { PostStatsViewObject.new(post) }

  it "calculates engagement score" do
    create(:comment, post: post)
    expect(stats.engagement_score).to be > 0
  end

  it "determines feature recommendation" do
    15.times { create(:comment, post: post) }
    expect(stats.should_feature?).to be true
  end
end
```

---

## 💡 Boas Práticas

### ✅ DO's

1. **Isole a lógica de apresentação** em Presenters
2. **Agregue dados complexos** em ViewObjects
3. **Mantenha controllers limpos** usando esses padrões
4. **Reutilize Presenters** em múltiplas views
5. **Teste Presenters e ViewObjects** facilmente

### ❌ DON'Ts

1. ❌ Não coloque lógica de view em modelos
2. ❌ Não use `helper_method` para tudo
3. ❌ Não misture apresentação com negócio no controller
4. ❌ Não use ViewObjects apenas com um modelo
5. ❌ Não exponha lógica de cálculo nas views

---

## 📚 Recursos Adicionais

- [Ruby on Rails Performance Optimization](https://guides.rubyonrails.org/)
- [Refactoring Ruby - Presenters Pattern](https://thoughtbot.com/)
- [Avdi Grimm - Objects on Rails](https://www.devalot.com/articles/2013/01/01/objects-on-rails)
- [Thoughtbot Blog - Presenters](https://robots.thoughtbot.com/)

---

## 🎓 Conceitos Relacionados

### Decorador vs Presenter
- **Decorator**: Adiciona funcionalidades a um objeto
- **Presenter**: Formata para apresentação

### Service Object
- Encapsula lógica de negócio complexa
- Complementa Presenter/ViewObject

### View Component
- Component reutilizável
- Rails 6.1+
- Alternativa moderna ao Presenter

---

## 📝 Licença

MIT - Uso livre para fins educacionais

---

**Desenvolvido como exemplo educacional de arquitetura Rails** 🚀
