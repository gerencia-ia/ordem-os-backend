# frozen_string_literal: true

class PreferenciaNotificacao < ApplicationRecord
  self.table_name = "preferencias_notificacao"

  TIPOS_VALIDOS = Notificacao::TIPOS

  belongs_to :user, inverse_of: :preferencia_notificacao

  validates :user_id, uniqueness: true
  validate :validar_exibir_toast_tempo_real
  validate :validar_tipos_desativados

  def exibir_toast_tempo_real=(value)
    @exibir_toast_invalido = ![ true, false, "true", "false" ].include?(value)
    converted = case value
                when "true" then true
                when "false" then false
                else value
                end
    super(converted)
  end

  def tipos_desativados=(value)
    if value.is_a?(Array)
      @tipos_desativados_invalido = false
      super(value.map(&:to_s).uniq)
    else
      @tipos_desativados_invalido = true
      super([])
    end
  end

  def desativado?(tipo)
    Array(tipos_desativados).include?(tipo.to_s)
  end

  def as_preferences_hash
    {
      "exibir_toast_tempo_real" => exibir_toast_tempo_real,
      "tipos_desativados" => Array(tipos_desativados)
    }
  end

  private

  def validar_exibir_toast_tempo_real
    if @exibir_toast_invalido || ![ true, false ].include?(exibir_toast_tempo_real)
      errors.add(:exibir_toast_tempo_real, "deve ser booleano")
    end
  end

  def validar_tipos_desativados
    if @tipos_desativados_invalido || !tipos_desativados.is_a?(Array)
      errors.add(:tipos_desativados, "deve ser uma lista")
      return
    end

    invalidos = tipos_desativados - TIPOS_VALIDOS
    if invalidos.any?
      errors.add(:tipos_desativados, "contém tipos de notificação inválidos: #{invalidos.join(', ')}")
    end
  end
end
