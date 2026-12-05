# frozen_string_literal: true

class NotificacaoPolicy < ApplicationPolicy
  def index?
    user.present?
  end

  def nao_lidas_count?
    user.present?
  end

  def marcar_todas_lidas?
    user.present?
  end

  def show?
    user.present? && record.user_id == user.id
  end

  def marcar_lida?
    user.present? && record.user_id == user.id
  end

  def destroy?
    user.present? && record.user_id == user.id
  end

  relation_scope do |relation|
    relation.where(user_id: user.id)
  end
end
