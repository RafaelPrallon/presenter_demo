class PostsController < ApplicationController
  def index
    # Usando PRESENTER para formatação de dados individuais
    @posts = Post.all.map { |post| PostPresenter.new(post) }
  end

  def show
    post = Post.find(params[:id])

    # Usando PRESENTER para formatar dados do post individual
    @presenter = PostPresenter.new(post)

    # Usando VIEW OBJECT para agregar dados complexos de múltiplas fontes
    @stats = PostStatsViewObject.new(post)
  end
end
