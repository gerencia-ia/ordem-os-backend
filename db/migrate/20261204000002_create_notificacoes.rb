# frozen_string_literal: true

class CreateNotificacoes < ActiveRecord::Migration[8.0]
  def change
    create_table :notificacoes do |t|
      t.references :user, null: false, foreign_key: { on_delete: :cascade }
      t.references :ator, null: true, foreign_key: { to_table: :users, on_delete: :nullify }
      t.string :tipo, null: false
      t.string :titulo, null: false
      t.text :mensagem, null: false
      t.references :notificavel, polymorphic: true, null: true
      t.jsonb :dados, null: false, default: {}
      t.datetime :lida_em, null: true

      t.timestamps
    end

    add_index :notificacoes, [ :user_id, :lida_em, :created_at ], name: "idx_notificacoes_user_leitura_criacao"
  end
end
