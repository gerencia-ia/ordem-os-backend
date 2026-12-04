# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Api::V1::Notificacoes", type: :request do
  let!(:role_admin) { Role.create!(nome: "administrador") }
  let!(:role_secretaria) { Role.create!(nome: "secretaria") }
  let!(:role_tecnico) { Role.create!(nome: "tecnico") }

  let!(:admin) do
    User.create!(nome: "Admin User", cpf: "10101010101", password: "password123", role: role_admin)
  end
  let!(:secretaria) do
    User.create!(nome: "Secretaria User", cpf: "20202020202", password: "password123", role: role_secretaria)
  end
  let!(:tecnico) do
    User.create!(nome: "Tecnico User", cpf: "30303030303", password: "password123", role: role_tecnico)
  end

  let!(:admin_session) { Session.create!(user: admin, token: SecureRandom.hex(24)) }
  let!(:tecnico_session) { Session.create!(user: tecnico, token: SecureRandom.hex(24)) }

  let(:admin_headers) { { "Authorization" => "Bearer #{admin_session.token}" } }
  let(:tecnico_headers) { { "Authorization" => "Bearer #{tecnico_session.token}" } }

  after do
    Current.session = nil
  end

  describe "Endpoints REST /api/v1/notificacoes" do
    let!(:notif_tec_nao_lida) do
      Notificacao.create!(
        user: tecnico,
        ator: admin,
        tipo: "os_tecnico_atribuido",
        titulo: "OS atribuída",
        mensagem: "Você foi atribuído",
        dados: { ordem_servico_id: 1 }
      )
    end
    let!(:notif_tec_lida) do
      Notificacao.create!(
        user: tecnico,
        ator: admin,
        tipo: "os_tecnico_removido",
        titulo: "OS removida",
        mensagem: "Você foi removido",
        lida_em: Time.current
      )
    end
    let!(:notif_admin) do
      Notificacao.create!(
        user: admin,
        ator: tecnico,
        tipo: "os_concluida",
        titulo: "OS concluída",
        mensagem: "OS concluída"
      )
    end

    it "exige autenticação" do
      get "/api/v1/notificacoes"
      expect(response).to have_http_status(:unauthorized)
    end

    it "lista apenas as notificações do usuário autenticado e aplica filtros" do
      get "/api/v1/notificacoes", headers: tecnico_headers
      expect(response).to have_http_status(:ok)
      ids = JSON.parse(response.body).map { |n| n["id"] }
      expect(ids).to contain_exactly(notif_tec_nao_lida.id, notif_tec_lida.id)

      get "/api/v1/notificacoes?lida=false", headers: tecnico_headers
      expect(JSON.parse(response.body).map { |n| n["id"] }).to eq([ notif_tec_nao_lida.id ])

      get "/api/v1/notificacoes?lida=true", headers: tecnico_headers
      expect(JSON.parse(response.body).map { |n| n["id"] }).to eq([ notif_tec_lida.id ])

      get "/api/v1/notificacoes?tipo=os_tecnico_atribuido", headers: tecnico_headers
      expect(JSON.parse(response.body).map { |n| n["id"] }).to eq([ notif_tec_nao_lida.id ])
    end

    it "retorna contagem de não lidas" do
      get "/api/v1/notificacoes/nao_lidas_count", headers: tecnico_headers
      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body)).to eq({ "nao_lidas_count" => 1 })
    end

    it "retorna show apenas para o dono da notificação" do
      get "/api/v1/notificacoes/#{notif_tec_nao_lida.id}", headers: tecnico_headers
      expect(response).to have_http_status(:ok)

      get "/api/v1/notificacoes/#{notif_admin.id}", headers: tecnico_headers
      expect(response).to have_http_status(:forbidden)

      get "/api/v1/notificacoes/999999", headers: tecnico_headers
      expect(response).to have_http_status(:not_found)
    end

    it "marca uma notificação como lida e faz broadcast de sincronização" do
      expect do
        patch "/api/v1/notificacoes/#{notif_tec_nao_lida.id}/marcar_lida", headers: tecnico_headers
      end.to have_broadcasted_to(tecnico).from_channel(NotificacoesChannel).with(
        a_hash_including(evento: "notificacao_lida", notificacao_id: notif_tec_nao_lida.id, nao_lidas_count: 0)
      )

      expect(response).to have_http_status(:ok)
      expect(notif_tec_nao_lida.reload.lida?).to be(true)
    end

    it "marca todas as notificações como lidas" do
      expect do
        patch "/api/v1/notificacoes/marcar_todas_lidas", headers: tecnico_headers
      end.to have_broadcasted_to(tecnico).from_channel(NotificacoesChannel).with(
        a_hash_including(evento: "todas_lidas", nao_lidas_count: 0)
      )

      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body)).to eq({ "nao_lidas_count" => 0 })
      expect(tecnico.notificacoes.nao_lidas.count).to eq(0)
      expect(admin.notificacoes.nao_lidas.count).to eq(1)
    end

    it "remove uma notificação do próprio usuário" do
      expect do
        delete "/api/v1/notificacoes/#{notif_tec_nao_lida.id}", headers: tecnico_headers
      end.to change(Notificacao, :count).by(-1)

      expect(response).to have_http_status(:no_content)
    end
  end

  describe "Gatilhos automáticos de OS e Orçamento" do
    let!(:cliente) do
      Cliente.create!(
        nome: "Cliente Gatilho",
        enderecos_attributes: [
          { rua: "Rua A", numero: "10", bairro: "Centro", cidade: "Curitiba", cep: "80010000" }
        ],
        telefones_attributes: [ { numero: "41999998888" } ]
      )
    end
    let!(:andar) { Andar.create!(descricao: "1º Andar") }
    let!(:categoria) { CategoriasServico.create!(descricao: "Manutenção") }
    let!(:servico) { Servico.create!(nome: "Limpeza", tempo_servico: 60, categorias_servico: categoria) }
    let!(:valor_por_andar) { ValorPorAndar.create!(servico: servico, andar: andar, valor: 200.0) }
    let!(:equipamento) do
      Equipamento.create!(cliente: cliente, andar: andar, marca: "LG", btus: "12000", local_instalacao: "Sala")
    end
    let!(:prioridade) { Prioridade.create!(descricao: "Média") }
    let!(:status_aberta) { Status.create!(nome: "Não iniciada") }
    let!(:status_andamento) { Status.create!(nome: "Em andamento") }
    let!(:status_concluida) { Status.create!(nome: "Concluída") }

    let!(:ordem_servico) do
      OrdemServico.create!(
        cliente: cliente,
        endereco: cliente.enderecos.first,
        prioridade: prioridade,
        status: status_aberta
      )
    end

    it "notifica técnico ao ser atribuído e removido da OS, mas não ao excluir a OS" do
      expect do
        post "/api/v1/ordem_servicos/#{ordem_servico.id}/tecnicos",
             params: { user_id: tecnico.id },
             headers: admin_headers
      end.to change { tecnico.notificacoes.where(tipo: "os_tecnico_atribuido").count }.by(1)
      expect(response).to have_http_status(:created)

      expect do
        delete "/api/v1/ordem_servicos/#{ordem_servico.id}/tecnicos/#{tecnico.id}",
               headers: admin_headers
      end.to change { tecnico.notificacoes.where(tipo: "os_tecnico_removido").count }.by(1)
      expect(response).to have_http_status(:no_content)

      # Reatribui e depois exclui a OS inteira: não deve disparar os_tecnico_removido
      OsTecnico.create!(ordem_servico: ordem_servico, user: tecnico)
      expect do
        delete "/api/v1/ordem_servicos/#{ordem_servico.id}", headers: admin_headers
      end.not_to change { tecnico.notificacoes.where(tipo: "os_tecnico_removido").count }
      expect(response).to have_http_status(:no_content)
    end

    it "notifica gestores apenas quando a OS muda para status Concluída" do
      OsTecnico.create!(ordem_servico: ordem_servico, user: tecnico)
      Notificacao.delete_all

      expect do
        patch "/api/v1/ordem_servicos/#{ordem_servico.id}/update_status",
              params: { status_id: status_andamento.id },
              headers: tecnico_headers
      end.not_to change(Notificacao, :count)
      expect(response).to have_http_status(:ok)

      expect do
        patch "/api/v1/ordem_servicos/#{ordem_servico.id}/update_status",
              params: { status_id: status_concluida.id },
              headers: tecnico_headers
      end.to change { Notificacao.where(tipo: "os_concluida").count }.by(2)
      expect(response).to have_http_status(:ok)

      destinatario_ids = Notificacao.where(tipo: "os_concluida").pluck(:user_id)
      expect(destinatario_ids).to contain_exactly(admin.id, secretaria.id)
    end

    it "notifica gestores quando orçamento é aprovado, recusado ou convertido em OS" do
      orcamento = Orcamento.create!(
        cliente: cliente,
        endereco: cliente.enderecos.first,
        orcamento_servicos_attributes: [
          { equipamento_id: equipamento.id, valor_por_andar_id: valor_por_andar.id, quantidade: 1 }
        ]
      )

      expect do
        patch "/api/v1/orcamentos/#{orcamento.id}/update_status",
              params: { status: "recusado" },
              headers: admin_headers
      end.to change { secretaria.notificacoes.where(tipo: "orcamento_recusado").count }.by(1)
      expect(response).to have_http_status(:ok)
      expect(admin.notificacoes.where(tipo: "orcamento_recusado")).to be_empty

      expect do
        patch "/api/v1/orcamentos/#{orcamento.id}/update_status",
              params: { status: "aprovado" },
              headers: admin_headers
      end.to change { secretaria.notificacoes.where(tipo: "orcamento_aprovado").count }.by(1)
      expect(response).to have_http_status(:ok)

      expect do
        post "/api/v1/orcamentos/#{orcamento.id}/converter_em_os",
             params: { tecnico_ids: [ tecnico.id ] },
             headers: admin_headers
      end.to change { secretaria.notificacoes.where(tipo: "orcamento_convertido").count }.by(1)
        .and change { tecnico.notificacoes.where(tipo: "os_tecnico_atribuido").count }.by(1)
      expect(response).to have_http_status(:created)
    end
  end
end
