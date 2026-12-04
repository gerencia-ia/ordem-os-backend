# frozen_string_literal: true

require "rails_helper"

RSpec.describe NotificacoesChannel, type: :channel do
  let!(:role) { Role.create!(nome: "tecnico") }
  let!(:user) do
    User.create!(nome: "Técnico Stream", cpf: "44444444444", password: "password123", role: role)
  end

  before do
    stub_connection current_user: user
  end

  it "inscreve no stream do current_user" do
    subscribe

    expect(subscription).to be_confirmed
    expect(subscription).to have_stream_for(user)
  end
end
