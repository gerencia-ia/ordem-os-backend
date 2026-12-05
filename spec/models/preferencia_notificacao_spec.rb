# frozen_string_literal: true

require "rails_helper"

RSpec.describe PreferenciaNotificacao, type: :model do
  let!(:role_tecnico) { Role.find_or_create_by!(nome: "Tecnico") }
  let!(:user) do
    User.create!(nome: "Técnico", cpf: "55544433322", password: "password123", role: role_tecnico)
  end

  describe "valores padrão" do
    it "inicializa com exibir_toast_tempo_real true e tipos_desativados vazio" do
      pref = described_class.create!(user: user)
      expect(pref.exibir_toast_tempo_real).to be(true)
      expect(pref.tipos_desativados).to eq([])
      expect(pref.as_preferences_hash).to eq({
        "exibir_toast_tempo_real" => true,
        "tipos_desativados" => []
      })
    end
  end

  describe "validações" do
    it "rejeita exibir_toast_tempo_real não booleano" do
      pref = described_class.new(user: user, exibir_toast_tempo_real: "talvez")
      expect(pref).not_to be_valid
      expect(pref.errors[:exibir_toast_tempo_real]).to be_present
    end

    it "rejeita tipos_desativados não array ou com tipo inválido" do
      pref = described_class.new(user: user, tipos_desativados: "os_concluida")
      expect(pref).not_to be_valid
      expect(pref.errors[:tipos_desativados]).to be_present

      pref.tipos_desativados = [ "tipo_invalido" ]
      expect(pref).not_to be_valid
      expect(pref.errors[:tipos_desativados]).to be_present
    end

    it "deduplica tipos_desativados e valida unicidade de user_id" do
      pref = described_class.create!(
        user: user,
        exibir_toast_tempo_real: false,
        tipos_desativados: [ "os_concluida", "os_concluida" ]
      )
      expect(pref.tipos_desativados).to eq([ "os_concluida" ])
      expect(pref.desativado?("os_concluida")).to be(true)
      expect(pref.desativado?("orcamento_aprovado")).to be(false)

      duplicado = described_class.new(user: user)
      expect(duplicado).not_to be_valid
      expect(duplicado.errors[:user_id]).to be_present
    end
  end
end
