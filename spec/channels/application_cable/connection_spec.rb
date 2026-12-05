# frozen_string_literal: true

require "rails_helper"

RSpec.describe ApplicationCable::Connection, type: :channel do
  let!(:role) { Role.create!(nome: "tecnico") }
  let!(:user) do
    User.create!(nome: "Técnico Cable", cpf: "33333333333", password: "password123", role: role)
  end
  let!(:session_record) do
    Session.create!(user: user, token: SecureRandom.hex(24))
  end

  it "conecta quando o token é informado via query param" do
    connect "/cable?token=#{session_record.token}"

    expect(connection.current_user).to eq(user)
  end

  it "conecta quando o token é informado via header Authorization" do
    connect "/cable", headers: { "Authorization" => "Bearer #{session_record.token}" }

    expect(connection.current_user).to eq(user)
  end

  it "rejeita a conexão sem token" do
    expect { connect "/cable" }.to have_rejected_connection
  end

  it "rejeita a conexão com token inválido" do
    expect { connect "/cable?token=invalido" }.to have_rejected_connection
  end

  it "rejeita a conexão quando a sessão está expirada" do
    sessao_expirada = Session.create!(user: user, token: SecureRandom.hex(24), expires_at: 1.minute.ago)
    expect { connect "/cable?token=#{sessao_expirada.token}" }.to have_rejected_connection
  end
end
