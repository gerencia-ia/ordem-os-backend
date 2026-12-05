# frozen_string_literal: true

class ConfiguracaoSistema < ApplicationRecord
  self.table_name = "configuracoes_sistema"

  TEMAS_VALIDOS = %w[light dark system].freeze

  CORES_PRIMARIAS_VALIDAS = %w[
    azul_petroleo
    azul_royal
    esmeralda
    indigo
    terracota
    grafite
  ].freeze

  LOGO_CONTENT_TYPES = %w[
    image/png
    image/jpeg
    image/webp
    image/svg+xml
  ].freeze

  LOGO_MAX_SIZE = 2.megabytes

  belongs_to :os_prioridade_padrao, class_name: "Prioridade", optional: true
  has_one_attached :logo

  validates :empresa_nome, presence: true, length: { minimum: 2, maximum: 150 }
  validates :aparencia_tema, inclusion: { in: TEMAS_VALIDOS }
  validates :aparencia_cor_primaria, inclusion: { in: CORES_PRIMARIAS_VALIDAS }
  validates :orcamento_validade_padrao_dias,
            numericality: { only_integer: true, greater_than_or_equal_to: 1, less_than_or_equal_to: 365 }
  validates :os_prazo_vencimento_padrao_dias,
            numericality: { only_integer: true, greater_than_or_equal_to: 1, less_than_or_equal_to: 365 },
            allow_nil: true
  validates :orcamento_exibir_assinatura_pdf, inclusion: { in: [ true, false ] }
  validates :os_exigir_laudo_conclusao, inclusion: { in: [ true, false ] }
  validate :validar_logo, if: -> { logo.attached? }

  def self.instancia
    first_or_create!
  end

  private

  def validar_logo
    unless LOGO_CONTENT_TYPES.include?(logo.blob.content_type)
      errors.add(:logo, "deve ser uma imagem PNG, JPEG, WEBP ou SVG")
    end

    if logo.blob.byte_size > LOGO_MAX_SIZE
      errors.add(:logo, "deve ter no máximo 2MB")
    end
  end
end
