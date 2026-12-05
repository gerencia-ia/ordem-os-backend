# frozen_string_literal: true

class NotificacaoSerializer < ActiveModel::Serializer
  attributes :id, :tipo, :titulo, :mensagem, :lida, :lida_em,
             :notificavel_type, :notificavel_id, :dados, :ator,
             :created_at, :updated_at

  def lida
    object.lida?
  end

  def ator
    return nil unless object.ator

    {
      id: object.ator.id,
      nome: object.ator.nome
    }
  end
end
