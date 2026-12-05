# frozen_string_literal: true

require "rails_helper"

RSpec.describe Session, type: :model do
  let!(:role) { Role.find_or_create_by!(nome: "Administrador") }
  let!(:user) do
    User.create!(nome: "Admin", cpf: "11122233344", password: "password123", role: role)
  end

  describe "expiração automática ao criar" do
    it "define expires_at para 12 horas quando remember_me é false" do
      session = described_class.create!(user: user)
      expect(session.remember_me).to be(false)
      expect(session.expires_at).to be_within(1.minute).of(12.hours.from_now)
      expect(session.expirada?).to be(false)
    end

    it "define expires_at para 30 dias quando remember_me é true" do
      session = described_class.create!(user: user, remember_me: true)
      expect(session.remember_me).to be(true)
      expect(session.expires_at).to be_within(1.minute).of(30.days.from_now)
      expect(session.expirada?).to be(false)
    end
  end

  describe "scopes .ativas e .expiradas" do
    it "filtra corretamente sessões ativas e expiradas" do
      ativa = described_class.create!(user: user, expires_at: 2.hours.from_now)
      sem_expiracao = described_class.create!(user: user)
      sem_expiracao.update_column(:expires_at, nil)
      expirada = described_class.create!(user: user, expires_at: 1.minute.ago)

      expect(described_class.ativas).to include(ativa, sem_expiracao)
      expect(described_class.ativas).not_to include(expirada)

      expect(described_class.expiradas).to include(expirada)
      expect(described_class.expiradas).not_to include(ativa, sem_expiracao)
      expect(expirada.expirada?).to be(true)
    end
  end
end
