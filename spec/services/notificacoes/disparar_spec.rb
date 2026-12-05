# frozen_string_literal: true

require "rails_helper"

RSpec.describe Notificacoes::Disparar do
  let!(:role_admin) { Role.create!(nome: "administrador") }
  let!(:role_tecnico) { Role.create!(nome: "tecnico") }
  let!(:admin) do
    User.create!(nome: "Admin", cpf: "11111111111", password: "password123", role: role_admin)
  end
  let!(:tecnico) do
    User.create!(nome: "Técnico", cpf: "22222222222", password: "password123", role: role_tecnico)
  end

  describe ".call" do
    it "cria notificações deduplicadas, exclui o ator e faz broadcast no NotificacoesChannel" do
      expect do
        described_class.call(
          destinatarios: [ tecnico, tecnico, admin, nil ],
          tipo: "os_tecnico_atribuido",
          titulo: "Título",
          mensagem: "Mensagem",
          ator: admin,
          dados: { ordem_servico_id: 10 }
        )
      end.to change(Notificacao, :count).by(1)
        .and have_broadcasted_to(tecnico).from_channel(NotificacoesChannel).with(
          a_hash_including(
            evento: "nova_notificacao",
            nao_lidas_count: 1,
            notificacao: a_hash_including(
              tipo: "os_tecnico_atribuido",
              titulo: "Título",
              mensagem: "Mensagem"
            )
          )
        )

      expect(admin.notificacoes.count).to eq(0)
      expect(tecnico.notificacoes.count).to eq(1)
    end

    it "não cria notificação nem envia broadcast para usuário que desativou o tipo nas preferências" do
      tecnico.create_preferencia_notificacao!(
        exibir_toast_tempo_real: true,
        tipos_desativados: [ "os_tecnico_atribuido" ]
      )

      outro_tecnico = User.create!(
        nome: "Outro Técnico",
        cpf: "33333333333",
        password: "password123",
        role: role_tecnico
      )

      expect do
        described_class.call(
          destinatarios: [ tecnico, outro_tecnico ],
          tipo: "os_tecnico_atribuido",
          titulo: "Título",
          mensagem: "Mensagem",
          ator: admin
        )
      end.to change(Notificacao, :count).by(1)
        .and have_broadcasted_to(outro_tecnico).from_channel(NotificacoesChannel)

      expect(tecnico.notificacoes.count).to eq(0)
      expect(outro_tecnico.notificacoes.count).to eq(1)
    end
  end
end
