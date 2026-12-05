# frozen_string_literal: true

class Notificacao < ApplicationRecord
  TIPOS = %w[
    os_tecnico_atribuido
    os_tecnico_removido
    os_concluida
    orcamento_aprovado
    orcamento_recusado
    orcamento_convertido
  ].freeze

  belongs_to :user, inverse_of: :notificacoes
  belongs_to :ator, class_name: "User", optional: true
  belongs_to :notificavel, polymorphic: true, optional: true

  validates :tipo, presence: true, inclusion: { in: TIPOS }
  validates :titulo, :mensagem, presence: true

  scope :recentes, -> { order(created_at: :desc, id: :desc) }
  scope :nao_lidas, -> { where(lida_em: nil) }
  scope :lidas, -> { where.not(lida_em: nil) }
  scope :por_tipo, ->(tipo) { where(tipo: tipo) }

  def lida?
    lida_em.present?
  end

  def marcar_como_lida!
    update!(lida_em: Time.current) if lida_em.nil?
  end
end
