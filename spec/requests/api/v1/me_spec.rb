# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Api::V1::Me", type: :request do
  let!(:role_tecnico) { Role.find_or_create_by!(nome: "Tecnico") }
  let!(:role_admin) { Role.find_or_create_by!(nome: "Administrador") }

  let!(:user) do
    User.create!(
      nome: "João Silva",
      cpf: "12345678900",
      email: "joao@empresa.com.br",
      telefone: "11999999999",
      password: "senhaAntiga123",
      role: role_tecnico
    )
  end

  let(:headers) do
    session = user.sessions.create!
    { "Authorization" => "Bearer #{session.token}" }
  end

  describe "autenticação" do
    it "retorna 401 sem token em todos os endpoints de /api/v1/me" do
      get "/api/v1/me"
      expect(response).to have_http_status(:unauthorized)

      patch "/api/v1/me", params: { user: { nome: "Outro" } }
      expect(response).to have_http_status(:unauthorized)

      patch "/api/v1/me/senha", params: { senha_atual: "a", nova_senha: "bbbbbb", confirmacao_senha: "bbbbbb" }
      expect(response).to have_http_status(:unauthorized)

      patch "/api/v1/me/preferencias", params: { preferencias_notificacao: { exibir_toast_tempo_real: false } }
      expect(response).to have_http_status(:unauthorized)
    end
  end

  describe "GET /api/v1/me" do
    it "retorna os dados do usuário autenticado com role e preferencias_notificacao" do
      get "/api/v1/me", headers: headers

      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)
      expect(body["id"]).to eq(user.id)
      expect(body["nome"]).to eq("João Silva")
      expect(body["email"]).to eq("joao@empresa.com.br")
      expect(body["cpf"]).to eq("12345678900")
      expect(body["telefone"]).to eq("11999999999")
      expect(body["role_id"]).to eq(role_tecnico.id)
      expect(body["role"]).to eq({ "id" => role_tecnico.id, "nome" => role_tecnico.nome })
      expect(body["preferencias_notificacao"]).to eq({
        "exibir_toast_tempo_real" => true,
        "tipos_desativados" => []
      })
    end
  end

  describe "PATCH /api/v1/me" do
    it "atualiza nome, email e telefone e ignora role_id, cpf e password" do
      patch "/api/v1/me",
            params: {
              user: {
                nome: "João Atualizado",
                email: "novo@empresa.com.br",
                telefone: "(11) 98888-7777",
                role_id: role_admin.id,
                cpf: "99999999999",
                password: "hacked123"
              }
            },
            headers: headers

      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)
      expect(body["nome"]).to eq("João Atualizado")
      expect(body["email"]).to eq("novo@empresa.com.br")
      expect(body["telefone"]).to eq("11988887777")
      expect(body["role_id"]).to eq(role_tecnico.id)
      expect(body["cpf"]).to eq("12345678900")

      user.reload
      expect(user.authenticate("senhaAntiga123")).to be_truthy
      expect(user.authenticate("hacked123")).to be_falsey
    end
  end

  describe "PATCH /api/v1/me/senha" do
    it "altera a senha quando senha_atual, nova_senha e confirmacao_senha são válidas" do
      patch "/api/v1/me/senha",
            params: {
              senha_atual: "senhaAntiga123",
              nova_senha: "novaSenha456",
              confirmacao_senha: "novaSenha456"
            },
            headers: headers

      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body)).to eq({ "message" => "Senha alterada com sucesso." })
      expect(user.reload.authenticate("novaSenha456")).to be_truthy
    end

    it "retorna 422 quando a senha atual está incorreta" do
      patch "/api/v1/me/senha",
            params: {
              senha_atual: "errada123",
              nova_senha: "novaSenha456",
              confirmacao_senha: "novaSenha456"
            },
            headers: headers

      expect(response).to have_http_status(:unprocessable_entity)
      expect(JSON.parse(response.body)).to eq({ "error" => "Senha atual incorreta." })
    end

    it "retorna 422 quando a confirmação diverge" do
      patch "/api/v1/me/senha",
            params: {
              senha_atual: "senhaAntiga123",
              nova_senha: "novaSenha456",
              confirmacao_senha: "outraSenha789"
            },
            headers: headers

      expect(response).to have_http_status(:unprocessable_entity)
    end

    it "retorna 422 quando nova_senha tem menos de 6 caracteres" do
      patch "/api/v1/me/senha",
            params: {
              senha_atual: "senhaAntiga123",
              nova_senha: "123",
              confirmacao_senha: "123"
            },
            headers: headers

      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe "PATCH /api/v1/me/preferencias" do
    it "atualiza as preferências de notificação do usuário na tabela dedicada" do
      expect do
        patch "/api/v1/me/preferencias",
              params: {
                preferencias_notificacao: {
                  exibir_toast_tempo_real: false,
                  tipos_desativados: [ "orcamento_recusado" ]
                }
              },
              as: :json,
              headers: headers
      end.to change(PreferenciaNotificacao, :count).by(1)

      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body)).to eq({
        "preferencias_notificacao" => {
          "exibir_toast_tempo_real" => false,
          "tipos_desativados" => [ "orcamento_recusado" ]
        }
      })
      expect(user.reload.notificacao_desativada?("orcamento_recusado")).to be(true)
    end

    it "retorna 422 quando envia tipo inválido ou exibir_toast_tempo_real inválido" do
      patch "/api/v1/me/preferencias",
            params: {
              preferencias_notificacao: {
                exibir_toast_tempo_real: true,
                tipos_desativados: [ "tipo_inexistente" ]
              }
            },
            as: :json,
            headers: headers

      expect(response).to have_http_status(:unprocessable_entity)

      patch "/api/v1/me/preferencias",
            params: {
              preferencias_notificacao: {
                exibir_toast_tempo_real: "invalido",
                tipos_desativados: []
              }
            },
            as: :json,
            headers: headers

      expect(response).to have_http_status(:unprocessable_entity)
    end
  end
end
