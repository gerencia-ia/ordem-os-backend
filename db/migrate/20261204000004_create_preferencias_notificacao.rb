# frozen_string_literal: true

class CreatePreferenciasNotificacao < ActiveRecord::Migration[8.0]
  def change
    create_table :preferencias_notificacao do |t|
      t.references :user, null: false, index: { unique: true }, foreign_key: { on_delete: :cascade }
      t.boolean :exibir_toast_tempo_real, null: false, default: true
      t.string :tipos_desativados, array: true, null: false, default: []

      t.timestamps
    end
  end
end
