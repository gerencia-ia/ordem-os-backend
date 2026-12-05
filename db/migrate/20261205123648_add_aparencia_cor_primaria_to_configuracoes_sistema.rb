# frozen_string_literal: true

class AddAparenciaCorPrimariaToConfiguracoesSistema < ActiveRecord::Migration[8.0]
  def change
    add_column :configuracoes_sistema, :aparencia_cor_primaria, :string, null: false, default: "azul_petroleo"
  end
end
