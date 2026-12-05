# frozen_string_literal: true

class UserSerializer < ActiveModel::Serializer
  attributes :id, :nome, :email, :cpf, :telefone, :role_id, :preferencias_notificacao

  belongs_to :role

  def preferencias_notificacao
    object.preferencias_notificacao_hash
  end
end
