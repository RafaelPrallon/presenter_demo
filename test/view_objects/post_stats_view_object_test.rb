require 'test_helper'

class PostStatsViewObjectTest < ActiveSupport::TestCase
  def setup
    @author = Author.create!(name: "João Silva", email: "joao@example.com")
    @post = Post.create!(
      title: "Test Post",
      content: "Test content",
      author: @author,
      published_at: 3.days.ago,
      created_at: 3.days.ago
    )
    @stats = PostStatsViewObject.new(@post)
  end

  # ===== Testes de Contagem de Comentários =====

  def test_total_comments_returns_zero_when_no_comments
    assert_equal 0, @stats.total_comments
  end

  def test_total_comments_counts_all_comments
    3.times { Comment.create!(post: @post, author: @author, content: "Comment") }
    stats = PostStatsViewObject.new(@post)
    assert_equal 3, stats.total_comments
  end

  # ===== Testes de Comentaristas Únicos =====

  def test_unique_commenters_returns_zero_when_no_comments
    assert_equal 0, @stats.unique_commenters
  end

  def test_unique_commenters_counts_distinct_authors
    author2 = Author.create!(name: "Maria", email: "maria@example.com")
    author3 = Author.create!(name: "Pedro", email: "pedro@example.com")

    Comment.create!(post: @post, author: @author, content: "Comment 1")
    Comment.create!(post: @post, author: @author, content: "Comment 2")
    Comment.create!(post: @post, author: author2, content: "Comment 3")
    Comment.create!(post: @post, author: author3, content: "Comment 4")

    stats = PostStatsViewObject.new(@post)
    assert_equal 3, stats.unique_commenters
  end

  # ===== Testes de Resumo de Comentários =====

  def test_comment_summary_when_no_comments
    assert_equal "Sem comentários", @stats.comment_summary
  end

  def test_comment_summary_with_one_comment
    Comment.create!(post: @post, author: @author, content: "Comment")
    stats = PostStatsViewObject.new(@post)
    assert_equal "1 comentário, 1 autor", stats.comment_summary
  end

  def test_comment_summary_with_multiple_comments
    2.times { Comment.create!(post: @post, author: @author, content: "Comment") }
    stats = PostStatsViewObject.new(@post)
    assert_includes stats.comment_summary, "2 comentários"
  end

  # ===== Testes de Engajamento =====

  def test_engagement_score_calculation
    # Score base sem comentários
    assert_equal 0, @stats.engagement_score

    # Adiciona comentários
    10.times { Comment.create!(post: @post, author: @author, content: "Comment") }
    stats = PostStatsViewObject.new(@post)
    # Pode ser 100 se maxed ou valor calculado
    assert stats.engagement_score > 0
  end

  def test_engagement_score_has_maximum
    # Adiciona muitos comentários
    20.times do |i|
      author = Author.create!(name: "Author #{i}", email: "author#{i}@example.com")
      Comment.create!(post: @post, author: author, content: "Comment")
    end

    stats = PostStatsViewObject.new(@post)
    assert stats.engagement_score <= 100
  end

  # ===== Testes de Nível de Engajamento =====

  def test_engagement_level_low
    assert_equal "Baixo", @stats.engagement_level
  end

  def test_engagement_level_medium
    # Adiciona apenas 2 comentários
    2.times { Comment.create!(post: @post, author: @author, content: "Comment") }
    stats = PostStatsViewObject.new(@post)
    # Score:  (2 * 10) + (1 * 15) = 35 => Médio (26-55)
    assert_equal "Médio", stats.engagement_level
  end

  def test_engagement_level_high
    # Score entre 56-80
    # (4 * 10) + (3 * 15) = 85 => não, vai ser Muito Alto
    # (3 * 10) + (3 * 15) = 75 => Alto (56-80)
    author2 = Author.create!(name: "Author 2", email: "author2@example.com")
    author3 = Author.create!(name: "Author 3", email: "author3@example.com")
    3.times { Comment.create!(post: @post, author: @author, content: "Comment") }
    Comment.create!(post: @post, author: author2, content: "Comment")
    Comment.create!(post: @post, author: author3, content: "Comment")
    stats = PostStatsViewObject.new(@post)
    print stats.engagement_score
    assert_equal "Alto", stats.engagement_level
  end

  def test_engagement_level_very_high
    # Score 81+ => Muito Alto
    20.times do |i|
      author = Author.create!(name: "Author #{i}", email: "author#{i}@example.com")
      Comment.create!(post: @post, author: author, content: "Comment")
    end
    stats = PostStatsViewObject.new(@post)
    assert_equal "Muito Alto", stats.engagement_level
  end

  # ===== Testes de Badge de Engajamento =====

  def test_engagement_badge_low
    assert_includes @stats.engagement_badge, "🔵"
  end

  def test_engagement_badge_very_high
    15.times do |i|
      author = Author.create!(name: "Author #{i}", email: "author#{i}@example.com")
      Comment.create!(post: @post, author: author, content: "Comment")
    end
    stats = PostStatsViewObject.new(@post)
    assert_includes stats.engagement_badge, "🔴"
  end

  # ===== Testes de Tempo =====

  def test_hours_since_creation
    hours = @stats.hours_since_creation
    assert hours > 0
    # Criado há 3 dias = ~72 horas
    assert hours >= 71  # Flexível para tolerância de tempo
  end

  def test_days_since_creation
    days = @stats.days_since_creation
    # Criado há 3 dias
    assert days >= 2   # Flexível para tolerância de tempo
  end

  def test_time_ago_label_less_than_hour
    recent_post = Post.create!(
      title: "Recent",
      author: @author,
      published_at: 30.minutes.ago,
      created_at: 30.minutes.ago
    )
    stats = PostStatsViewObject.new(recent_post)
    assert_equal "Há menos de 1 hora", stats.time_ago_label
  end

  def test_time_ago_label_yesterday
    post_yesterday = Post.create!(
      title: "Test",
      author: @author,
      created_at: 24.hours.ago
    )
    stats = PostStatsViewObject.new(post_yesterday)
    assert_equal "Ontem", stats.time_ago_label
  end

  # ===== Testes de Estatísticas do Autor =====

  def test_author_posts_count
    2.times { Post.create!(title: "Post", author: @author) }
    stats = PostStatsViewObject.new(@post)
    assert_equal 3, stats.author_posts_count
  end

  def test_author_total_comments
    5.times { Comment.create!(post: @post, author: @author, content: "Comment") }
    stats = PostStatsViewObject.new(@post)
    assert_equal 5, stats.author_total_comments
  end

  def test_author_stats_returns_hash
    stats_hash = @stats.author_stats
    assert_instance_of Hash, stats_hash
    assert_includes stats_hash, :posts
    assert_includes stats_hash, :comments
  end

  # ===== Testes de Recomendações =====

  def test_should_feature_requires_high_engagement
    refute @stats.should_feature?

    10.times do |i|
      author = Author.create!(name: "Author #{i}", email: "author#{i}@example.com")
      Comment.create!(post: @post, author: author, content: "Comment")
    end

    stats = PostStatsViewObject.new(@post)
    assert stats.should_feature?
  end

  def test_should_promote_checks_recency
    refute @stats.should_promote? # 3 days old

    recent_post = Post.create!(
      title: "Recent",
      author: @author,
      published_at: 2.hours.ago,
      created_at: 2.hours.ago
    )

    5.times { Comment.create!(post: recent_post, author: @author, content: "Comment") }
    stats = PostStatsViewObject.new(recent_post)
    assert stats.should_promote?
  end

  # ===== Testes de Resumo =====

  def test_summary_returns_hash
    summary = @stats.summary
    assert_instance_of Hash, summary
  end

  def test_summary_contains_expected_keys
    5.times { Comment.create!(post: @post, author: @author, content: "Comment") }
    stats = PostStatsViewObject.new(@post)
    summary = stats.summary

    assert_includes summary, :title
    assert_includes summary, :comments
    assert_includes summary, :unique_commenters
    assert_includes summary, :engagement
    assert_includes summary, :engagement_score
    assert_includes summary, :time_ago
    assert_includes summary, :author_info
    assert_includes summary, :featured
    assert_includes summary, :promote
  end

  # ===== Testes de Acesso ao Modelo Original =====

  def test_post_accessor
    assert_equal @post, @stats.post
  end
end
