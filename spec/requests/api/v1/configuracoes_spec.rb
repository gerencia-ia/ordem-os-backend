# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Api::V1::Configuracoes", type: :request do
  let!(:role_admin) { Role.find_or_create_by!(nome: "Administrador") }
  let!(:role_secretaria) { Role.find_or_create_by!(nome: "Secretaria") }
  let!(:role_tecnico) { Role.find_or_create_by!(nome: "Tecnico") }

  let!(:admin) do
    User.create!(nome: "Admin", cpf: "11111111111", password: "password123", role: role_admin)
  end
  let!(:secretaria) do
    User.create!(nome: "Secretaria", cpf: "22222222222", password: "password123", role: role_secretaria)
  end
  let!(:tecnico) do
    User.create!(nome: "Tecnico", cpf: "33333333333", password: "password123", role: role_tecnico)
  end

  def auth_header(user)
    session = user.sessions.create!
    { "Authorization" => "Bearer #{session.token}" }
  end

  describe "GET /api/v1/configuracoes" do
    it "retorna 401 sem autenticação" do
      get "/api/v1/configuracoes"
      expect(response).to have_http_status(:unauthorized)
    end

    it "retorna 200 para Admin, Secretaria e Técnico e cria o singleton automaticamente" do
      ConfiguracaoSistema.delete_all

      get "/api/v1/configuracoes", headers: auth_header(tecnico)
      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)

      expect(ConfiguracaoSistema.count).to eq(1)
      expect(body["empresa_nome"]).to eq("OSControl Climatização")
      expect(body["aparencia_tema"]).to eq("dark")
      expect(body["aparencia_cor_primaria"]).to eq("azul_petroleo")
      expect(body["logo_url"]).to be_nil
      expect(body["orcamento_validade_padrao_dias"]).to eq(15)
      expect(body["os_exigir_laudo_conclusao"]).to be(false)
      expect(body).to have_key("updated_at")

      get "/api/v1/configuracoes", headers: auth_header(secretaria)
      expect(response).to have_http_status(:ok)

      get "/api/v1/configuracoes", headers: auth_header(admin)
      expect(response).to have_http_status(:ok)
    end
  end

  describe "PATCH /api/v1/configuracoes" do
    let!(:prioridade) { Prioridade.create!(descricao: "Alta") }

    it "permite que Admin atualize todos os campos" do
      patch "/api/v1/configuracoes",
            params: {
              configuracao: {
                empresa_nome: "ClimaTech LTDA",
                empresa_cnpj: "12.345.678/0001-99",
                aparencia_tema: "light",
                orcamento_validade_padrao_dias: 30,
                orcamento_exibir_assinatura_pdf: false,
                os_prioridade_padrao_id: prioridade.id,
                os_prazo_vencimento_padrao_dias: 7,
                os_exigir_laudo_conclusao: true
              }
            },
            headers: auth_header(admin)

      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)
      expect(body["empresa_nome"]).to eq("ClimaTech LTDA")
      expect(body["empresa_cnpj"]).to eq("12.345.678/0001-99")
      expect(body["aparencia_tema"]).to eq("light")
      expect(body["orcamento_validade_padrao_dias"]).to eq(30)
      expect(body["orcamento_exibir_assinatura_pdf"]).to be(false)
      expect(body["os_prioridade_padrao_id"]).to eq(prioridade.id)
      expect(body["os_prazo_vencimento_padrao_dias"]).to eq(7)
      expect(body["os_exigir_laudo_conclusao"]).to be(true)
    end

    it "permite que Secretaria atualize campos de orçamentos e OS" do
      patch "/api/v1/configuracoes",
            params: {
              configuracao: {
                orcamento_validade_padrao_dias: 20,
                os_exigir_laudo_conclusao: true
              }
            },
            headers: auth_header(secretaria)

      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)
      expect(body["orcamento_validade_padrao_dias"]).to eq(20)
      expect(body["os_exigir_laudo_conclusao"]).to be(true)
    end

    it "retorna 403 quando Secretaria tenta alterar empresa_* ou aparencia_tema" do
      original_nome = ConfiguracaoSistema.instancia.empresa_nome

      patch "/api/v1/configuracoes",
            params: {
              configuracao: {
                empresa_nome: "Outro Nome",
                orcamento_validade_padrao_dias: 25
              }
            },
            headers: auth_header(secretaria)

      expect(response).to have_http_status(:forbidden)
      expect(JSON.parse(response.body)["error"]).to include("administradores")
      expect(ConfiguracaoSistema.instancia.empresa_nome).to eq(original_nome)

      patch "/api/v1/configuracoes",
            params: { configuracao: { aparencia_tema: "light" } },
            headers: auth_header(secretaria)

      expect(response).to have_http_status(:forbidden)
    end

    it "retorna 403 para Técnico" do
      patch "/api/v1/configuracoes",
            params: { configuracao: { orcamento_validade_padrao_dias: 10 } },
            headers: auth_header(tecnico)

      expect(response).to have_http_status(:forbidden)
    end

    it "retorna 422 em caso de erro de validação" do
      patch "/api/v1/configuracoes",
            params: { configuracao: { aparencia_tema: "azul" } },
            headers: auth_header(admin)

      expect(response).to have_http_status(:unprocessable_entity)

      patch "/api/v1/configuracoes",
            params: { configuracao: { aparencia_cor_primaria: "rosa" } },
            headers: auth_header(admin)

      expect(response).to have_http_status(:unprocessable_entity)
    end

    it "permite que Admin altere aparencia_cor_primaria e bloqueia Secretaria/Técnico com 403" do
      patch "/api/v1/configuracoes",
            params: { configuracao: { aparencia_cor_primaria: "esmeralda" } },
            headers: auth_header(admin)

      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body)["aparencia_cor_primaria"]).to eq("esmeralda")

      patch "/api/v1/configuracoes",
            params: { configuracao: { aparencia_cor_primaria: "indigo" } },
            headers: auth_header(secretaria)

      expect(response).to have_http_status(:forbidden)

      patch "/api/v1/configuracoes",
            params: { configuracao: { aparencia_cor_primaria: "indigo" } },
            headers: auth_header(tecnico)

      expect(response).to have_http_status(:forbidden)
    end
  end

  describe "PATCH /api/v1/configuracoes/logo e DELETE /api/v1/configuracoes/logo" do
    let(:png_bytes) do
      Base64.decode64("iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==")
    end

    def upload_tempfile(content, ext, content_type)
      file = Tempfile.new([ "logo_test", ext ])
      file.binmode
      file.write(content)
      file.rewind
      Rack::Test::UploadedFile.new(file.path, content_type, true)
    end

    it "permite que Admin envie uma logo válida e depois a remova" do
      upload = upload_tempfile(png_bytes, ".png", "image/png")

      patch "/api/v1/configuracoes/logo",
            params: { logo: upload },
            headers: auth_header(admin)

      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)
      expect(body["logo_url"]).to include("/rails/active_storage/blobs/")
      expect(ConfiguracaoSistema.instancia.logo).to be_attached

      delete "/api/v1/configuracoes/logo", headers: auth_header(admin)

      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)
      expect(body["logo_url"]).to be_nil
      expect(ConfiguracaoSistema.instancia.reload.logo).not_to be_attached
    end

    it "retorna 422 para Admin com arquivo inválido, maior que 2MB ou ausente" do
      txt_upload = upload_tempfile("nao e imagem", ".txt", "text/plain")
      patch "/api/v1/configuracoes/logo", params: { logo: txt_upload }, headers: auth_header(admin)
      expect(response).to have_http_status(:unprocessable_entity)

      large_upload = upload_tempfile(png_bytes + ("\x00" * 2.megabytes), ".png", "image/png")
      patch "/api/v1/configuracoes/logo", params: { logo: large_upload }, headers: auth_header(admin)
      expect(response).to have_http_status(:unprocessable_entity)

      patch "/api/v1/configuracoes/logo", headers: auth_header(admin)
      expect(response).to have_http_status(:unprocessable_entity)
    end

    it "retorna 403 para Secretaria e Técnico ao tentar atualizar ou remover a logo" do
      upload = upload_tempfile(png_bytes, ".png", "image/png")

      patch "/api/v1/configuracoes/logo", params: { logo: upload }, headers: auth_header(secretaria)
      expect(response).to have_http_status(:forbidden)

      patch "/api/v1/configuracoes/logo", params: { logo: upload }, headers: auth_header(tecnico)
      expect(response).to have_http_status(:forbidden)

      delete "/api/v1/configuracoes/logo", headers: auth_header(secretaria)
      expect(response).to have_http_status(:forbidden)

      delete "/api/v1/configuracoes/logo", headers: auth_header(tecnico)
      expect(response).to have_http_status(:forbidden)
    end
  end

  describe "Regra de negócio: os_exigir_laudo_conclusao" do
    let!(:cliente) do
      Cliente.create!(
        nome: "Cliente OS",
        enderecos_attributes: [
          { rua: "Rua A", numero: "10", bairro: "Centro", cidade: "Curitiba", cep: "80010000" }
        ],
        telefones_attributes: [ { numero: "41999998888" } ]
      )
    end
    let!(:andar) { Andar.create!(descricao: "1º Andar") }
    let!(:equipamento) do
      Equipamento.create!(cliente: cliente, andar: andar, marca: "LG", btus: "12000", local_instalacao: "Sala")
    end
    let!(:prioridade) { Prioridade.create!(descricao: "Média") }
    let!(:status_aberta) { Status.create!(nome: "Não iniciada") }
    let!(:status_concluida) { Status.create!(nome: "Concluída") }

    let!(:ordem_servico) do
      os = OrdemServico.create!(
        cliente: cliente,
        endereco: cliente.enderecos.first,
        prioridade: prioridade,
        status: status_aberta
      )
      os.os_equipamentos.create!(equipamento: equipamento, laudo: nil)
      os
    end

    it "bloqueia conclusão quando os_exigir_laudo_conclusao é true e há equipamento sem laudo" do
      ConfiguracaoSistema.instancia.update!(os_exigir_laudo_conclusao: true)

      patch "/api/v1/ordem_servicos/#{ordem_servico.id}/update_status",
            params: { status_id: status_concluida.id },
            headers: auth_header(admin)

      expect(response).to have_http_status(:unprocessable_entity)
      expect(JSON.parse(response.body)).to eq({
        "error" => "É obrigatório preencher o laudo técnico de todos os equipamentos antes de concluir a Ordem de Serviço."
      })

      patch "/api/v1/ordem_servicos/#{ordem_servico.id}",
            params: { ordem_servico: { status_id: status_concluida.id } },
            headers: auth_header(admin)

      expect(response).to have_http_status(:unprocessable_entity)
      expect(JSON.parse(response.body)).to eq({
        "error" => "É obrigatório preencher o laudo técnico de todos os equipamentos antes de concluir a Ordem de Serviço."
      })
    end

    it "permite concluir quando todos os equipamentos possuem laudo" do
      ConfiguracaoSistema.instancia.update!(os_exigir_laudo_conclusao: true)
      ordem_servico.os_equipamentos.first.update!(laudo: "Equipamento revisado e funcionando.")

      patch "/api/v1/ordem_servicos/#{ordem_servico.id}/update_status",
            params: { status_id: status_concluida.id },
            headers: auth_header(admin)

      expect(response).to have_http_status(:ok)
      expect(ordem_servico.reload.status_id).to eq(status_concluida.id)
    end

    it "permite concluir sem laudo quando os_exigir_laudo_conclusao é false" do
      ConfiguracaoSistema.instancia.update!(os_exigir_laudo_conclusao: false)

      patch "/api/v1/ordem_servicos/#{ordem_servico.id}/update_status",
            params: { status_id: status_concluida.id },
            headers: auth_header(admin)

      expect(response).to have_http_status(:ok)
      expect(ordem_servico.reload.status_id).to eq(status_concluida.id)
    end
  end

  describe "Regra de negócio: os_prioridade_padrao_id ao converter orçamento em OS" do
    let!(:cliente) do
      Cliente.create!(
        nome: "Cliente Orc",
        enderecos_attributes: [
          { rua: "Rua B", numero: "20", bairro: "Centro", cidade: "Curitiba", cep: "80010000" }
        ],
        telefones_attributes: [ { numero: "41999997777" } ]
      )
    end
    let!(:andar) { Andar.create!(descricao: "Térreo") }
    let!(:categoria) { CategoriasServico.create!(descricao: "Limpeza") }
    let!(:servico) { Servico.create!(nome: "Limpeza Split", tempo_servico: 60, categorias_servico: categoria) }
    let!(:valor_por_andar) { ValorPorAndar.create!(servico: servico, andar: andar, valor: 150.0) }
    let!(:equipamento) do
      Equipamento.create!(cliente: cliente, andar: andar, marca: "Daikin", btus: "18000", local_instalacao: "Sala")
    end
    let!(:status_inicial) { Status.find_or_create_by!(nome: "Não iniciada") }
    let!(:prioridade_media) { Prioridade.find_or_create_by!(descricao: "Média") }
    let!(:prioridade_urgente) { Prioridade.find_or_create_by!(descricao: "Urgente") }

    it "usa os_prioridade_padrao_id quando prioridade_id não é informado no payload" do
      ConfiguracaoSistema.instancia.update!(os_prioridade_padrao: prioridade_urgente)

      orcamento = Orcamento.create!(
        cliente: cliente,
        endereco: cliente.enderecos.first,
        status: "aprovado",
        orcamento_servicos_attributes: [
          { equipamento_id: equipamento.id, valor_por_andar_id: valor_por_andar.id, quantidade: 1 }
        ]
      )

      post "/api/v1/orcamentos/#{orcamento.id}/converter_em_os", headers: auth_header(admin)

      expect(response).to have_http_status(:created)
      body = JSON.parse(response.body)
      expect(body.dig("prioridade", "id")).to eq(prioridade_urgente.id)
      expect(orcamento.reload.ordem_servico.prioridade_id).to eq(prioridade_urgente.id)
    end
  end
end
