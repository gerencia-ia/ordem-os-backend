# frozen_string_literal: true

class OsTecnico < ApplicationRecord
  belongs_to :ordem_servico, inverse_of: :os_tecnicos
  belongs_to :user, inverse_of: :os_tecnicos

  validates :ordem_servico, :user, presence: true
  validates :user_id, uniqueness: { scope: :ordem_servico_id, message: "já está atribuído a esta ordem de serviço" }

  after_create_commit :notificar_tecnico_atribuido
  after_destroy_commit :notificar_tecnico_removido

  private

  def notificar_tecnico_atribuido
    return if ordem_servico.nil? || user.nil?

    Notificacoes::Disparar.os_tecnico_atribuido(ordem_servico: ordem_servico, tecnico: user)
  end

  def notificar_tecnico_removido
    return if destroyed_by_association.present? || ordem_servico.nil? || user.nil?

    Notificacoes::Disparar.os_tecnico_removido(ordem_servico: ordem_servico, tecnico: user)
  end
end
