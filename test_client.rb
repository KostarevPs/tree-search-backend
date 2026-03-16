# test_client.rb
require 'net/http'
require 'uri'
require 'json'

BASE_URL = 'http://localhost:4567'

def get_tree
  uri = URI("#{BASE_URL}/api/tree")
  response = Net::HTTP.get_response(uri)
  puts "Дерево: #{JSON.pretty_generate(JSON.parse(response.body))}"
end

def search_value(value)
  uri = URI("#{BASE_URL}/api/search")
  http = Net::HTTP.new(uri.host, uri.port)
  request = Net::HTTP::Post.new(uri, 'Content-Type' => 'application/json')
  request.body = { value: value }.to_json
  
  response = http.request(request)
  result = JSON.parse(response.body)
  
  puts "Поиск значения #{value}:"
  puts "Найдено: #{result['search_result']['found']}"
  puts "Пройденный путь:"
  result['search_result']['path'].each_with_index do |node, index|
    puts "  #{index + 1}. Узел #{node['value']} (id: #{node['id']})"
  end
  puts "Последний узел: #{result['search_result']['last_node']&.dig('value')}"
end

def generate_new_tree
  uri = URI("#{BASE_URL}/api/tree/generate")
  http = Net::HTTP.new(uri.host, uri.port)
  request = Net::HTTP::Post.new(uri)
  
  response = http.request(request)
  puts "Сгенерировано новое дерево: #{JSON.pretty_generate(JSON.parse(response.body))}"
end

puts "=== Тестирование API ===\n\n"
get_tree
puts "\n"
search_value(42)
puts "\n"
generate_new_tree
