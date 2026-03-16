# app.rb
require 'sinatra'
require 'sinatra/cors'
require 'json'
require 'securerandom'

set :allow_origin, "*"
set :allow_methods, "GET,HEAD,POST,OPTIONS"
set :allow_headers, "content-type,accept"
set :bind, '0.0.0.0'
set :port, ENV['PORT'] || 4567

# Класс узла дерева
class TreeNode
  attr_accessor :value, :left, :right, :id
  
  def initialize(value)
    @value = value
    @left = nil
    @right = nil
    @id = SecureRandom.uuid
  end
  
  def to_h
    {
      id: @id,
      value: @value,
      left: @left&.to_h,
      right: @right&.to_h
    }
  end
end

# Класс для работы с бинарным деревом поиска
class BinarySearchTree
  attr_reader :root
  
  def initialize
    @root = nil
  end
  
  def insert(value)
    if @root.nil?
      @root = TreeNode.new(value)
    else
      insert_node(@root, value)
    end
  end
  
  def insert_node(node, value)
    if value < node.value
      if node.left.nil?
        node.left = TreeNode.new(value)
      else
        insert_node(node.left, value)
      end
    else
      if node.right.nil?
        node.right = TreeNode.new(value)
      else
        insert_node(node.right, value)
      end
    end
  end
  
  # Поиск элемента с записью пройденного пути
  def search_with_path(value)
    path = []
    result = search_node(@root, value, path)
    {
      found: !result.nil?,
      path: path.map { |node| { id: node.id, value: node.value } },
      last_node: path.last ? { id: path.last.id, value: path.last.value } : nil
    }
  end
  
  def search_node(node, value, path)
    return nil if node.nil?
    
    path << node
    
    if value == node.value
      return node
    elsif value < node.value
      return search_node(node.left, value, path)
    else
      return search_node(node.right, value, path)
    end
  end
  
  def to_h
    @root&.to_h
  end
  
  # Генерация случайного дерева
  def self.generate_random(size = 15)
    tree = BinarySearchTree.new
    values = (1..100).to_a.sample(size)
    values.each { |v| tree.insert(v) }
    tree
  end
end

# Хранилище текущего дерева (в памяти)
$current_tree = BinarySearchTree.generate_random(15)

# Эндпоинты API

# Получить текущее дерево
get '/api/tree' do
  content_type :json
  {
    tree: $current_tree.to_h,
    size: 15
  }.to_json
end

# Сгенерировать новое дерево
post '/api/tree/generate' do
  content_type :json
  $current_tree = BinarySearchTree.generate_random(15)
  {
    tree: $current_tree.to_h,
    message: "Новое дерево сгенерировано"
  }.to_json
end

# Поиск элемента с трекингом пути
post '/api/search' do
  content_type :json
  request_body = JSON.parse(request.body.read)
  value = request_body['value'].to_i
  
  result = $current_tree.search_with_path(value)
  
  {
    search_result: result
  }.to_json
end

# Получить информацию о дереве
get '/api/tree/info' do
  content_type :json
  {
    size: 15,
    type: "Бинарное дерево поиска",
    description: "Случайное дерево из 15 чисел"
  }.to_json
end

# Здоровье сервиса
get '/api/health' do
  content_type :json
  { status: "ok", timestamp: Time.now }.to_json
end

# Для локального тестирования
if __FILE__ == $0
  puts "Tree Search Backend запущен на порту #{settings.port}"
  puts "Доступные эндпоинты:"
  puts "  GET  /api/tree - получить текущее дерево"
  puts "  POST /api/tree/generate - сгенерировать новое дерево"
  puts "  POST /api/search - поиск элемента"
  puts "  GET  /api/tree/info - информация о дереве"
end
