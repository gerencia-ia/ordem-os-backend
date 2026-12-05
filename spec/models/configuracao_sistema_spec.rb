# frozen_string_literal: true

require "rails_helper"

RSpec.describe ConfiguracaoSistema, type: :model do
  describe ".instancia" do
    it "cria um registro singleton com valores padrão se a tabela estiver vazia e reutiliza o mesmo registro" do
      ConfiguracaoSistema.delete_all

      expect do
        @instancia1 = described_class.instancia
      end.to change(described_class, :count).by(1)

      expect(@instancia1.empresa_nome).to eq("OSControl Climatização")
      expect(@instancia1.aparencia_tema).to eq("dark")
      expect(@instancia1.aparencia_cor_primaria).to eq("azul_petroleo")
      expect(@instancia1.orcamento_validade_padrao_dias).to eq(15)
      expect(@instancia1.orcamento_exibir_assinatura_pdf).to be(true)
      expect(@instancia1.os_exigir_laudo_conclusao).to be(false)

      expect do
        @instancia2 = described_class.instancia
      end.not_to change(described_class, :count)

      expect(@instancia2.id).to eq(@instancia1.id)
    end
  end

  describe "validações" do
    subject(:config) { described_class.new }

    it "é válido com atributos padrão" do
      expect(config).to be_valid
    end

    it "exige empresa_nome entre 2 e 150 caracteres" do
      config.empresa_nome = ""
      expect(config).not_to be_valid

      config.empresa_nome = "A"
      expect(config).not_to be_valid

      config.empresa_nome = "A" * 151
      expect(config).not_to be_valid

      config.empresa_nome = "OSControl"
      expect(config).to be_valid
    end

    it "valida aparencia_tema entre light, dark e system" do
      %w[light dark system].each do |tema|
        config.aparencia_tema = tema
        expect(config).to be_valid
      end

      config.aparencia_tema = "azul"
      expect(config).not_to be_valid
    end

    it "valida orcamento_validade_padrao_dias inteiro entre 1 e 365" do
      config.orcamento_validade_padrao_dias = 0
      expect(config).not_to be_valid

      config.orcamento_validade_padrao_dias = 366
      expect(config).not_to be_valid

      config.orcamento_validade_padrao_dias = 10.5
      expect(config).not_to be_valid

      config.orcamento_validade_padrao_dias = 30
      expect(config).to be_valid
    end

    it "valida os_prazo_vencimento_padrao_dias nulo ou inteiro entre 1 e 365" do
      config.os_prazo_vencimento_padrao_dias = nil
      expect(config).to be_valid

      config.os_prazo_vencimento_padrao_dias = 0
      expect(config).not_to be_valid

      config.os_prazo_vencimento_padrao_dias = 366
      expect(config).not_to be_valid

      config.os_prazo_vencimento_padrao_dias = 7
      expect(config).to be_valid
    end

    it "aceita associação opcional com os_prioridade_padrao" do
      prioridade = Prioridade.create!(descricao: "Urgente")
      config.os_prioridade_padrao = prioridade
      expect(config).to be_valid
    end

    it "valida aparencia_cor_primaria dentro das cores predefinidas" do
      described_class::CORES_PRIMARIAS_VALIDAS.each do |cor|
        config.aparencia_cor_primaria = cor
        expect(config).to be_valid
      end

      config.aparencia_cor_primaria = "rosa_choque"
      expect(config).not_to be_valid
      expect(config.errors[:aparencia_cor_primaria]).to be_present
    end

    it "valida tipo e tamanho máximo da logo quando anexada" do
      config.save!

      png_bytes = Base64.decode64("iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==")
      config.logo.attach(io: StringIO.new(png_bytes), filename: "logo.png", content_type: "image/png")
      expect(config).to be_valid

      config.logo.attach(io: StringIO.new("texto invalido"), filename: "doc.txt", content_type: "text/plain")
      expect(config).not_to be_valid
      expect(config.errors[:logo]).to include("deve ser uma imagem PNG, JPEG, WEBP ou SVG")

      large_png = png_bytes + ("\x00" * 2.megabytes)
      config.logo.attach(io: StringIO.new(large_png), filename: "grande.png", content_type: "image/png")
      expect(config).not_to be_valid
      expect(config.errors[:logo]).to include("deve ter no máximo 2MB")
    end
  end
end
