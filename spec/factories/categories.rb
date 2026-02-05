FactoryBot.define do
  factory :category do
    sequence(:name) { |n| "Category #{n}" }
    description { "A test category" }
    parent { nil }

    trait :with_parent do
      association :parent, factory: :category
    end
  end
end
