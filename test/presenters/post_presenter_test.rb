require 'test_helper'

class PostPresenterTest < ActiveSupport::TestCase
  def setup
    @author = Author.create!(name: "João Silva", email: "joao@example.com")
    @post = Post.create!(
      title: "Introdução aos Padrões de Projeto em Ruby on Rails - Um Guia Completo",
      content: "Lorem ipsum dolor sit amet, consectetur adipiscing elit. " * 20,
      author: @author,
      published_at: 2.days.ago
    )
    @presenter = PostPresenter.new(@post)
  end

  # ===== Testes de Formatação de Título =====

  def test_formatted_title_truncates_long_titles
    assert_equal "Introdução aos Padrões de Projeto em Ruby on Ra...", @presenter.formatted_title
  end

  def test_formatted_title_respects_max_length
    assert @presenter.formatted_title.length <= 50
  end

  def test_short_title_not_truncated
    short_post = Post.create!(title: "Short", author: @author)
    presenter = PostPresenter.new(short_post)
    assert_equal "Short", presenter.formatted_title
  end

  # ===== Testes de Preview do Conteúdo =====

  def test_preview_content_truncates
    assert @presenter.preview_content.end_with?("...")
  end

  def test_preview_content_respects_limit
    assert @presenter.preview_content.length <= 153 # 150 + "..."
  end

  # ===== Testes de Formatação de Data =====

  def test_formatted_published_at_shows_correct_date
    formatted = @presenter.formatted_published_at
    # Verificar que o formato contém partes esperadas
    assert_match /\d{1,2}\s+de\s+\w+\s+de\s+\d{4}\s+às\s+\d{2}:\d{2}/, formatted
  end

  def test_formatted_published_at_shows_not_published
    draft_post = Post.create!(title: "Draft", author: @author, published_at: nil)
    presenter = PostPresenter.new(draft_post)
    assert_equal "Não publicado", presenter.formatted_published_at
  end

  # ===== Testes de Informações do Autor =====

  def test_author_name
    assert_equal @author.name, @presenter.author_name
  end

  def test_author_full_info_includes_email
    assert_includes @presenter.author_full_info, @author.email
    assert_includes @presenter.author_full_info, @author.name
  end

  # ===== Testes de Status =====

  def test_publication_status_when_published
    assert_equal "✓ Publicado", @presenter.publication_status
  end

  def test_publication_status_when_draft
    draft_post = Post.create!(title: "Draft", author: @author, published_at: nil)
    presenter = PostPresenter.new(draft_post)
    assert_equal "○ Rascunho", presenter.publication_status
  end

  def test_status_color_class_for_published
    assert_equal "text-success", @presenter.status_color_class
  end

  def test_status_color_class_for_draft
    draft_post = Post.create!(title: "Draft", author: @author, published_at: nil)
    presenter = PostPresenter.new(draft_post)
    assert_equal "text-secondary", presenter.status_color_class
  end

  # ===== Testes de Badge =====

  def test_status_badge_contains_span
    assert_includes @presenter.status_badge, "<span"
    assert_includes @presenter.status_badge, "</span>"
  end

  def test_status_badge_contains_status_text
    assert_includes @presenter.status_badge, @presenter.publication_status
  end

  # ===== Testes de Delegação =====

  def test_delegates_title_to_post
    assert_equal @post.title, @presenter.title
  end

  def test_delegates_id_to_post
    assert_equal @post.id, @presenter.id
  end

  def test_returns_original_post_object
    assert_equal @post, @presenter.post
  end

  # ===== Testes de Acesso a Atributos =====

  def test_content_delegation
    assert_equal @post.content, @presenter.content
  end

  def test_published_at_delegation
    assert_equal @post.published_at, @presenter.published_at
  end
end
