# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end

# Limpar dados anteriores
Post.destroy_all
Author.destroy_all
Comment.destroy_all

# Criar autores
author1 = Author.create!(
  name: "João Silva",
  email: "joao@example.com"
)

author2 = Author.create!(
  name: "Maria Santos",
  email: "maria@example.com"
)

author3 = Author.create!(
  name: "Pedro Oliveira",
  email: "pedro@example.com"
)

# Post 1 - Popular com muitos comentários
post1 = Post.create!(
  title: "Introdução aos Padrões de Projeto em Ruby on Rails",
  content: "Neste artigo exploraremos os padrões Presenter e ViewObject, dois práticas essenciais para manter o código limpo e testável em aplicações Rails. Esses padrões ajudam a separar preocupações e melhoram significativamente a manutenibilidade do código.\n\nO Presenter é um padrão que encapsula a lógica de formatação de dados para apresentação nas views. Ele recebe um modelo ActiveRecord e fornece métodos de conveniência para formatar os atributos de forma legível.\n\nJá o ViewObject é um padrão mais avançado que agrega dados de múltiplas fontes, combinando informações de vários modelos para apresentação complexa.",
  author: author1,
  published_at: 7.days.ago
)

# Post 2 - Rascunho sem publicação
post2 = Post.create!(
  title: "Advanced Rails Patterns That Will Blow Your Mind",
  content: "Este é um post em rascunho sobre padrões avançados de Rails. Ainda estou trabalhando no conteúdo...",
  author: author2,
  published_at: nil
)

# Post 3 - Recentemente publicado
post3 = Post.create!(
  title: "Como estruturar um projeto Rails grande e escalável",
  content: "Quando você está desenvolvendo uma aplicação Rails que crescerá significativamente, é importante pensar em arquitetura desde o início. Neste artigo, compartilho as melhores práticas aprendidas ao longo dos anos trabalhando com grandes bases de código Rails.\n\nOs padrões que discutiremos incluem Services, Presenters, ViewObjects, Decorators e muito mais. Cada um tem seu lugar específico na arquitetura de uma aplicação bem estruturada.",
  author: author3,
  published_at: 2.hours.ago
)

# Adicionar comentários ao Post 1
10.times do |i|
  Comment.create!(
    content: "Comentário técnico #{i + 1}: Excelente explicação sobre este padrão! Claramente estruturado e fácil de entender.",
    post: post1,
    author: [author1, author2, author3].sample,
    created_at: (5 - i).hours.ago
  )
end

# Algumas respostas dos autores
3.times do |i|
  Comment.create!(
    content: "Resposta do autor #{i + 1}: Obrigado pelo feedback! Fico feliz que tenha ajudado.",
    post: post1,
    author: author1,
    created_at: (4 - i).hours.ago
  )
end

# Post 3 - Comentários recentes
5.times do |i|
  Comment.create!(
    content: "Ótimas dicas! Estou implementando isso no meu projeto agora: #{i + 1}",
    post: post3,
    author: [author1, author2, author3].sample,
    created_at: (20 - i * 5).minutes.ago
  )
end

puts "✅ Dados de exemplo criados com sucesso!"
puts "📊 Total: #{Author.count} autores, #{Post.count} posts, #{Comment.count} comentários"
