Rails.application.routes.draw do
  # Health check
  get "up" => "rails/health#show", as: :rails_health_check

  namespace :api do
    namespace :v1 do
      # Good patterns (should pass SRE review)
      get "veterans/:id/claims_good", to: "veterans#claims_good"
      get "veterans/:id/file_number_good", to: "veterans#file_number_good"

      # Bad patterns (should fail SRE review)
      get "veterans/:id/claims_bad", to: "veterans#claims_bad"
      get "veterans/:id/file_number_bad", to: "veterans#file_number_bad"
    end
  end
end
