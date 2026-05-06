# frozen_string_literal: true

##
# PostPresenter é um PRESENTER que encapsula a lógica de FORMATAÇÃO de dados
# de um Post para apresentação na view.
#
# Responsabilidades:
# - Formatar strings, datas, números
# - Aplicar regras de negócio simples de apresentação
# - Evitar lógica de apresentação nas views
#
# Diferenças do ViewObject:
# - Presenter: foca em FORMATAR dados de um único objeto
# - ViewObject: foca em AGREGAR e COMBINAR dados de múltiplas fontes
#
class PostPresenter
  def initialize(post)
    @post = post
  end

  # Título formatado e limitado
  def formatted_title
    @post.title.truncate(50)
  end

  # Conteúdo com limite de caracteres para preview
  def preview_content
    @post.content.truncate(150, omission: '...')
  end

  # Data formatada de forma legível
  def formatted_published_at
    return 'Não publicado' if @post.published_at.blank?

    @post.published_at.strftime('%d de %B de %Y às %H:%M')
  end

  # Autor completo
  def author_name
    @post.author.name
  end

  # Autor com email
  def author_full_info
    "#{@post.author.name} (#{@post.author.email})"
  end

  # Status de publicação
  def publication_status
    @post.published_at.present? ? '✓ Publicado' : '○ Rascunho'
  end

  # Cor CSS baseada no status
  def status_color_class
    @post.published_at.present? ? 'text-success' : 'text-secondary'
  end

  # Badge HTML para status
  def status_badge
    "<span class='#{status_color_class}'>#{publication_status}</span>"
  end

  # Delegação de atributos do modelo
  def title
    @post.title
  end

  def content
    @post.content
  end

  def id
    @post.id
  end

  def published_at
    @post.published_at
  end

  # Acesso ao objeto original quando necessário
  def post
    @post
  end
end
