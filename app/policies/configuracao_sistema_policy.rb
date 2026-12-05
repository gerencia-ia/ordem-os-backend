# frozen_string_literal: true

class ConfiguracaoSistemaPolicy < ApplicationPolicy
  def show?
    user.present?
  end

  def update?
    user&.admin? || user&.secretaria?
  end

  def update_logo?
    user&.admin?
  end

  def destroy_logo?
    user&.admin?
  end
end
