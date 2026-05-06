# frozen_string_literal: true

##
# PostStatsViewObject é um VIEW OBJECT que encapsula dados COMPLEXOS de
# múltiplas fontes para exibição em uma view.
#
# Responsabilidades:
# - AGREGAR dados de múltiplas modelos (Post, Comments, Author)
# - COMBINAR e TRANSFORMAR dados para o consumo da view
# - ENCAPSULAR lógica de negócio complexa de apresentação
#
# Diferenças do Presenter:
# - ViewObject: foca em AGREGAR dados de múltiplas fontes
# - Presenter: foca em FORMATAR dados de um único objeto
#
# Exemplo de uso:
#   stats = PostStatsViewObject.new(post)
#   stats.engagement_score  # => 85
#   stats.comment_summary   # => "15 comentários, 8 autores"
#
class PostStatsViewObject
  def initialize(post)
    @post = post
  end

  # ===== Estatísticas de Comentários =====

  def total_comments
    @post.comments.count
  end

  def unique_commenters
    @post.comments.distinct.count('author_id')
  end

  def comment_summary
    case total_comments
    when 0
      'Sem comentários'
    when 1
      '1 comentário, 1 autor'
    else
      "#{total_comments} comentários, #{unique_commenters} autores"
    end
  end

  # ===== Estatísticas de Engajamento =====

  def engagement_score
    # Score simples baseado em comentários
    binding.pry
    score = (total_comments * 10) + (unique_commenters * 15)
    [score, 100].min # Max 100
  end

  def engagement_level
    case engagement_score
    when 0..25
      'Baixo'
    when 26..55
      'Médio'
    when 56..80
      'Alto'
    else
      'Muito Alto'
    end
  end

  def engagement_badge
    case engagement_level
    when 'Baixo'
      '🔵 Baixo'
    when 'Médio'
      '🟡 Médio'
    when 'Alto'
      '🟢 Alto'
    else
      '🔴 Muito Alto'
    end
  end

  # ===== Tempo e Recência =====

  def hours_since_creation
    ((Time.current - @post.created_at) / 3600).floor
  end

  def days_since_creation
    ((Time.current - @post.created_at) / 86400).floor
  end

  def time_ago_label
    case
    when hours_since_creation < 1
      'Há menos de 1 hora'
    when hours_since_creation < 24
      "Há #{hours_since_creation} horas"
    when days_since_creation == 1
      'Ontem'
    when days_since_creation < 7
      "Há #{days_since_creation} dias"
    else
      "Há #{(days_since_creation / 7).round} semanas"
    end
  end

  # ===== Informações do Autor =====

  def author_posts_count
    @post.author.posts.count
  end

  def author_total_comments
    @post.author.comments.count
  end

  def author_stats
    {
      posts: author_posts_count,
      comments: author_total_comments
    }
  end

  # ===== Recomendação de Ação =====

  def should_feature? # Destaque em homepage?
    engagement_score > 60 && total_comments > 5
  end

  def should_promote? # Promover em newsletter?
    engagement_score > 40 && days_since_creation < 3
  end

  # ===== Relatório Resumido =====

  def summary
    {
      title: @post.title,
      comments: total_comments,
      unique_commenters: unique_commenters,
      engagement: engagement_level,
      engagement_score: engagement_score,
      time_ago: time_ago_label,
      author_info: author_stats,
      featured: should_feature?,
      promote: should_promote?
    }
  end

  # Acesso ao objeto original
  def post
    @post
  end
end
