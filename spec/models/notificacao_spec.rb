# frozen_string_literal: true

require "rails_helper"

RSpec.describe Notificacao, type: :model do
  let!(:role) { Role.create!(nome: "tecnico") }
  let!(:user) do
    User.create!(
      nome: "Técnico Um",
      cpf: "12345678901",
      password: "password123",
      role: role
    )
  end

  describe "validações" do
    it "é válida com atributos obrigatórios e tipo permitido" do
      notificacao = described_class.new(
        user: user,
        tipo: "os_tecnico_atribuido",
        titulo: "Nova OS",
        mensagem: "Você foi atribuído"
      )

      expect(notificacao).to be_valid
    end

    it "rejeita tipo fora da lista permitida" do
      notificacao = described_class.new(
        user: user,
        tipo: "tipo_invalido",
        titulo: "Teste",
        mensagem: "Teste"
      )

      expect(notificacao).not_to be_valid
      expect(notificacao.errors[:tipo]).to be_present
    end

    it "exige titulo e mensagem" do
      notificacao = described_class.new(user: user, tipo: "os_concluida")

      expect(notificacao).not_to be_valid
      expect(notificacao.errors[:titulo]).to be_present
      expect(notificacao.errors[:mensagem]).to be_present
    end
  end

  describe "scopes e leitura" do
    let!(:nao_lida) do
      described_class.create!(
        user: user,
        tipo: "os_tecnico_atribuido",
        titulo: "Não lida",
        mensagem: "Msg 1"
      )
    end
    let!(:lida) do
      described_class.create!(
        user: user,
        tipo: "os_concluida",
        titulo: "Lida",
        mensagem: "Msg 2",
        lida_em: Time.current
      )
    end

    it "filtra corretamente nao_lidas, lidas, por_tipo e recentes" do
      expect(described_class.nao_lidas).to eq([ nao_lida ])
      expect(described_class.lidas).to eq([ lida ])
      expect(described_class.por_tipo("os_concluida")).to eq([ lida ])
      expect(described_class.recentes.first).to eq(lida)
    end

    it "marca como lida preservando lida_em existente" do
      expect(nao_lida.lida?).to be(false)

      nao_lida.marcar_como_lida!
      expect(nao_lida.reload.lida?).to be(true)

      original_lida_em = lida.lida_em
      lida.marcar_como_lida!
      expect(lida.reload.lida_em).to be_within(1.second).of(original_lida_em)
    end
  end
end
