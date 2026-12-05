# frozen_string_literal: true

class Session < ApplicationRecord
  DURACAO_CURTA = 12.hours
  DURACAO_LONGA = 30.days

  belongs_to :user

  has_secure_token

  validates :user, presence: true

  scope :ativas, -> { where("expires_at IS NULL OR expires_at > ?", Time.current) }
  scope :expiradas, -> { where("expires_at IS NOT NULL AND expires_at <= ?", Time.current) }

  before_create :definir_expiracao

  def expirada?
    expires_at.present? && expires_at <= Time.current
  end

  private

  def definir_expiracao
    self.expires_at ||= remember_me? ? DURACAO_LONGA.from_now : DURACAO_CURTA.from_now
  end
end
