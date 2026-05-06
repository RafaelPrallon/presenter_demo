# 🏗️ Guia Detalhado: Implementação de Padrões em Rails

## 📚 Índice
1. [Conceitos Fundamentais](#conceitos)
2. [Diferenças Práticas](#diferenças)
3. [Implementação Passo a Passo](#implementação)
4. [Exemplos Reais](#exemplos)
5. [Testes](#testes)

---

## <a id="conceitos"></a>1. Conceitos Fundamentais

### 🎭 Presenter Pattern

**O que é?**
Um Presenter é uma classe que encapsula a lógica de **formatação** de um objeto para apresentação nas views.

**Responsabilidades:**
- Formatar strings (truncar, maiúsculas, etc)
- Formatar datas
- Formatar números (moeda, percentual)
- Aplicar regras de apresentação simples
- Delegar ao modelo quando apropriado

**Exemplo Conceitual:**
```
Post Model (dados puros)
    ↓
PostPresenter (formata para apresentação)
    ↓
HTML View (exibe dados formatados)
```

### 📊 View Object Pattern

**O que é?**
Um View Object é uma classe que **agrega** dados de múltiplas fontes para criação de uma view complexa.

**Responsabilidades:**
- Coletar dados de múltiplos modelos
- Calcular valores agregados
- Aplicar regras de negócio de apresentação
- Organizar dados para consumo da view

**Exemplo Conceitual:**
```
Post Model
Author Model    ↘
Comments Model  ─→ PostStatsViewObject → View
```

---

## <a id="diferenças"></a>2. Diferenças Práticas

### Cenário: Exibir post com estatísticas

#### ❌ Sem Padrões (Anti-pattern)

**Controller:**
```ruby
class PostsController < ApplicationController
  def show
    @post = Post.find(params[:id])
  end
end
```

**View:**
```erb
<h1><%= @post.title.truncate(50) %></h1>
<p><%= @post.content.truncate(150, omission: '...') %></p>
<p><%= @post.published_at.strftime('%d de %B de %Y') %></p>

<!-- Lógica complexa na view -->
<p>Comments: <%= @post.comments.count %></p>
<p>Unique authors: <%= @post.comments.distinct.count('author_id') %></p>

<% if @post.comments.count > 5 && @post.comments.distinct.count('author_id') > 2 %>
  <div class="featured">⭐ Featured</div>
<% end %>
```

**Problemas:**
- ❌ Lógica na view
- ❌ Difícil de testar
- ❌ Código duplicado se usado em múltiplas views
- ❌ Acoplamento forte

#### ✅ Com Presenter

**Controller:**
```ruby
class PostsController < ApplicationController
  def show
    post = Post.find(params[:id])
    @presenter = PostPresenter.new(post)
  end
end
```

**Presenter:**
```ruby
class PostPresenter
  def initialize(post)
    @post = post
  end

  def formatted_title
    @post.title.truncate(50)
  end

  def preview_content
    @post.content.truncate(150, omission: '...')
  end

  def formatted_published_at
    @post.published_at.strftime('%d de %B de %Y')
  end
end
```

**View:**
```erb
<h1><%= @presenter.formatted_title %></h1>
<p><%= @presenter.preview_content %></p>
<p><%= @presenter.formatted_published_at %></p>
```

**Benefícios:**
- ✅ View limpa
- ✅ Fácil de testar
- ✅ Formato reutilizável
- ✅ Lógica centralizada

#### ✅ Com View Object (para dados complexos)

**Controller:**
```ruby
class PostsController < ApplicationController
  def show
    post = Post.find(params[:id])
    @presenter = PostPresenter.new(post)
    @stats = PostStatsViewObject.new(post)
  end
end
```

**View Object:**
```ruby
class PostStatsViewObject
  def initialize(post)
    @post = post
  end

  def total_comments
    @post.comments.count
  end

  def unique_commenters
    @post.comments.distinct.count('author_id')
  end

  def should_feature?
    total_comments > 5 && unique_commenters > 2
  end
end
```

**View:**
```erb
<h1><%= @presenter.formatted_title %></h1>

<div class="stats">
  <p>Comments: <%= @stats.total_comments %></p>
  <p>Unique authors: <%= @stats.unique_commenters %></p>

  <% if @stats.should_feature? %>
    <div class="featured">⭐ Featured</div>
  <% end %>
</div>
```

**Benefícios:**
- ✅ View ainda mais limpa
- ✅ Lógica agregada testável
- ✅ Decisões de business logic claras
- ✅ Fácil modificar critérios de featured

---

## <a id="implementação"></a>3. Implementação Passo a Passo

### Passo 1: Criar a Pasta

```bash
mkdir app/presenters
mkdir app/view_objects
```

### Passo 2: Implementar Presenter

**app/presenters/post_presenter.rb:**
```ruby
class PostPresenter
  def initialize(post)
    @post = post
  end

  # Métodos de formatação
  def formatted_title
    @post.title.truncate(50)
  end

  def formatted_date
    @post.created_at.strftime('%d/%m/%Y')
  end

  # Acesso aos dados originais
  def title
    @post.title
  end

  def id
    @post.id
  end

  # Acesso ao modelo quando necessário
  def post
    @post
  end
end
```

### Passo 3: Usar no Controller

**app/controllers/posts_controller.rb:**
```ruby
class PostsController < ApplicationController
  def index
    @posts = Post.all.map { |post| PostPresenter.new(post) }
  end

  def show
    post = Post.find(params[:id])
    @presenter = PostPresenter.new(post)
  end
end
```

### Passo 4: Usar na View

**app/views/posts/index.html.erb:**
```erb
<% @posts.each do |presenter| %>
  <h5><%= presenter.formatted_title %></h5>
  <p><%= presenter.formatted_date %></p>
<% end %>
```

### Passo 5: Implementar View Object (opcional)

**app/view_objects/post_stats_view_object.rb:**
```ruby
class PostStatsViewObject
  def initialize(post)
    @post = post
  end

  def total_comments
    @post.comments.count
  end

  def engagement_score
    (total_comments * 10) + bonus_points
  end

  private

  def bonus_points
    @post.published_at.present? ? 5 : 0
  end
end
```

### Passo 6: Usar ambos no Controller

```ruby
def show
  post = Post.find(params[:id])
  @presenter = PostPresenter.new(post)
  @stats = PostStatsViewObject.new(post)
end
```

---

## <a id="exemplos"></a>4. Exemplos Reais

### Exemplo 1: E-commerce - Produto

#### ProductPresenter
```ruby
class ProductPresenter
  def initialize(product)
    @product = product
  end

  # Formatação
  def formatted_price
    number_to_currency(@product.price)
  end

  def formatted_title
    @product.title.upcase
  end

  def discount_badge
    return nil unless @product.discount_percentage > 0
    "-#{@product.discount_percentage}%"
  end

  def availability_text
    @product.stock > 0 ? "In Stock" : "Out of Stock"
  end
end
```

#### ProductStatsViewObject
```ruby
class ProductStatsViewObject
  def initialize(product)
    @product = product
  end

  def total_reviews
    @product.reviews.count
  end

  def average_rating
    @product.reviews.average(:rating).round(1)
  end

  def total_sales
    @product.orders.count
  end

  def best_seller?
    total_sales > 100
  end

  def trending?
    recent_sales > 20
  end

  private

  def recent_sales
    @product.orders.where("created_at > ?", 7.days.ago).count
  end
end
```

### Exemplo 2: Admin Dashboard - Usuário

#### UserPresenter
```ruby
class UserPresenter
  def initialize(user)
    @user = user
  end

  def full_name
    "#{@user.first_name} #{@user.last_name}"
  end

  def formatted_email
    mail_to(@user.email)
  end

  def avatar_url
    @user.avatar_url || default_avatar
  end

  def status_badge
    status = @user.active? ? "Active" : "Inactive"
    "<span class='badge badge-#{status.downcase}'>#{status}</span>"
  end

  private

  def default_avatar
    "https://example.com/default.png"
  end
end
```

#### UserStatsViewObject
```ruby
class UserStatsViewObject
  def initialize(user)
    @user = user
  end

  def total_orders
    @user.orders.count
  end

  def total_spent
    @user.orders.sum(:total)
  end

  def lifetime_value
    number_to_currency(total_spent)
  end

  def premium_member?
    total_spent > 1000
  end

  def member_since
    @user.created_at.strftime("%B %Y")
  end

  def summary
    {
      name: @user.full_name,
      orders: total_orders,
      spent: lifetime_value,
      premium: premium_member?
    }
  end
end
```

---

## <a id="testes"></a>5. Testes

### Testando Presenter

```ruby
require 'test_helper'

class PostPresenterTest < ActiveSupport::TestCase
  def setup
    @post = Post.create!(
      title: "A Very Long Title That Should Be Truncated When Displayed",
      created_at: 2.days.ago
    )
    @presenter = PostPresenter.new(@post)
  end

  def test_formatted_title_truncates
    assert_equal "A Very Long Title That Should Be Trunca...", @presenter.formatted_title
  end

  def test_formatted_title_respects_max_length
    assert @presenter.formatted_title.length <= 50
  end

  def test_formatted_date_returns_correct_format
    assert_match /\d{2}\/\d{2}\/\d{4}/, @presenter.formatted_date
  end

  def test_returns_original_object
    assert_equal @post, @presenter.post
  end
end
```

### Testando View Object

```ruby
require 'test_helper'

class PostStatsViewObjectTest < ActiveSupport::TestCase
  def setup
    @post = Post.create!(title: "Test")
    @stats = PostStatsViewObject.new(@post)
  end

  def test_calculates_comment_count
    2.times { @post.comments.create!(content: "Good post!") }
    assert_equal 2, @stats.total_comments
  end

  def test_engagement_score_increases_with_comments
    previous_score = @stats.engagement_score
    @post.comments.create!(content: "Comment 1")
    new_stats = PostStatsViewObject.new(@post)
    assert new_stats.engagement_score > previous_score
  end

  def test_featured_post_criteria
    refute @stats.should_feature?

    10.times { @post.comments.create!(content: "Great!") }
    new_stats = PostStatsViewObject.new(@post)
    assert new_stats.should_feature?
  end

  def test_summary_returns_hash
    summary = @stats.summary
    assert summary.is_a?(Hash)
    assert summary.key?(:title)
    assert summary.key?(:comments)
  end
end
```

### Testando Controller

```ruby
class PostsControllerTest < ActionDispatch::IntegrationTest
  def setup
    @post = Post.create!(title: "Test Post")
  end

  def test_show_uses_presenter
    get post_path(@post)
    assert_equal PostPresenter, assigns(:presenter).class
  end

  def test_show_uses_view_object
    get post_path(@post)
    assert_equal PostStatsViewObject, assigns(:stats).class
  end

  def test_index_wraps_posts_in_presenter
    get posts_path
    assert assigns(:posts).first.is_a?(PostPresenter)
  end
end
```

---

## 🎓 Resumo de Boas Práticas

### ✅ Faça:
1. **Separar preocupações** - Presenter para formato, ViewObject para agregação
2. **Tesar isoladamente** - Teste Presenters e ViewObjects sem mocks
3. **Manter controllers limpos** - Use padrões no controller
4. **Reutilizar Presenters** - Use em múltiplas actions/views
5. **Documentar métodos** - Deixe claro o que cada método faz

### ❌ Evite:
1. ❌ Lógica de view em modelos
2. ❌ Lógica de modelo em Presenters
3. ❌ ViewObject para formato (use Presenter)
4. ❌ Presenter para agregação (use ViewObject)
5. ❌ Expor objetos Ruby na view (sempre use Presenter)

---

**Padrões bem aplicados = Rails Maintainable! 🚀**
