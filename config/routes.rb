Rails.application.routes.draw do
  root to: redirect("/api-docs")
  get "up" => "rails/health#show", as: :rails_health_check

  mount Rswag::Api::Engine => "/api-docs"
  mount Rswag::Ui::Engine => "/api-docs"
  mount ActionCable.server => "/cable"

  namespace :api do
    namespace :v1 do
      resources :valores_por_andares
      resources :andares
      resources :clientes
      resources :equipamentos do
        member do
          get :historico_laudos
        end
      end
      resources :servicos
      resources :materiais
      resources :users
      resources :categorias_servico
      resources :status
      resources :ordem_servicos do
        member do
          patch :update_status
          post "equipamentos", to: "ordem_servicos#add_equipamento"
          delete "equipamentos/:equipamento_id", to: "ordem_servicos#remove_equipamento"
          patch "equipamentos/:equipamento_id/laudo", to: "ordem_servicos#update_laudo"
          post "servicos", to: "ordem_servicos#add_servico"
          delete "servicos/:servico_id", to: "ordem_servicos#remove_servico"
          post "materiais", to: "ordem_servicos#add_material"
          delete "materiais/:material_id", to: "ordem_servicos#remove_material"
          post "tecnicos", to: "ordem_servicos#add_tecnico"
          delete "tecnicos/:user_id", to: "ordem_servicos#remove_tecnico"
        end
      end
      resources :prioridades
      resources :roles
      resources :orcamentos do
        member do
          patch :update_status
          post :converter_em_os
        end
      end
      post "login", to: "sessions#create"
      delete "logout", to: "sessions#destroy"

      resources :notificacoes, only: [ :index, :show, :destroy ] do
        collection do
          get :nao_lidas_count
          patch :marcar_todas_lidas
        end
        member do
          patch :marcar_lida
        end
      end

      resource :configuracoes, only: [ :show, :update ], controller: "configuracoes" do
        patch :logo, to: "configuracoes#update_logo"
        delete :logo, to: "configuracoes#destroy_logo"
      end

      resource :me, only: [ :show, :update ], controller: "me" do
        patch :senha
        patch :preferencias
      end

      # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

      # Defines the root path route ("/")
    end
  end
end
