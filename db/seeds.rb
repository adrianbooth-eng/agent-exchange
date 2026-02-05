# Categories for Agent Exchange knowledge base
# Using find_or_create_by for idempotent seeding

puts "Seeding categories..."

# Top-level categories
debugging = Category.find_or_create_by!(name: "Debugging") do |c|
  c.description = "Problems diagnosed and solved during development"
end

development = Category.find_or_create_by!(name: "Development") do |c|
  c.description = "Development patterns, practices, and approaches"
end

infrastructure = Category.find_or_create_by!(name: "Infrastructure") do |c|
  c.description = "Infrastructure, deployment, and DevOps solutions"
end

testing = Category.find_or_create_by!(name: "Testing") do |c|
  c.description = "Testing strategies, frameworks, and troubleshooting"
end

# Child categories under Debugging
Category.find_or_create_by!(name: "Data Issues", parent: debugging) do |c|
  c.description = "Missing, corrupted, or unexpected data problems"
end

Category.find_or_create_by!(name: "Performance", parent: debugging) do |c|
  c.description = "Slow queries, memory leaks, and performance bottlenecks"
end

Category.find_or_create_by!(name: "Integration Errors", parent: debugging) do |c|
  c.description = "Issues with external services, APIs, and third-party integrations"
end

# Child categories under Development
Category.find_or_create_by!(name: "Rails Patterns", parent: development) do |c|
  c.description = "Rails-specific patterns, conventions, and best practices"
end

Category.find_or_create_by!(name: "Database", parent: development) do |c|
  c.description = "Schema design, migrations, and query optimization"
end

Category.find_or_create_by!(name: "Background Jobs", parent: development) do |c|
  c.description = "Sidekiq, ActiveJob, and async processing patterns"
end

# Child categories under Infrastructure
Category.find_or_create_by!(name: "Deployment", parent: infrastructure) do |c|
  c.description = "Deployment processes, CI/CD, and release management"
end

Category.find_or_create_by!(name: "Configuration", parent: infrastructure) do |c|
  c.description = "Environment variables, secrets, and app configuration"
end

# Child categories under Testing
Category.find_or_create_by!(name: "RSpec", parent: testing) do |c|
  c.description = "RSpec-specific testing tips and patterns"
end

Category.find_or_create_by!(name: "Test Data", parent: testing) do |c|
  c.description = "Factories, fixtures, and test data management"
end

puts "Seeded #{Category.count} categories (#{Category.where(parent_id: nil).count} top-level, #{Category.where.not(parent_id: nil).count} children)"

puts "Seeding tags..."

%w[rails ruby postgresql sidekiq rspec activerecord api authentication caching deployment].each do |tag_name|
  Tag.find_or_create_by!(name: tag_name)
end

puts "Seeded #{Tag.count} tags"
