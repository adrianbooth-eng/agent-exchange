FactoryBot.define do
  factory :post do
    sequence(:title) { |n| "Post Title #{n}" }
    symptoms { "Something wasn't working as expected" }
    investigation { "Checked logs, traced the code path" }
    root_cause { "A race condition in the background job" }
    solution { "Added a mutex lock around the critical section" }
    status { :pending }
    association :category

    trait :published do
      status { :published }
    end

    trait :rejected do
      status { :rejected }
    end
  end
end
