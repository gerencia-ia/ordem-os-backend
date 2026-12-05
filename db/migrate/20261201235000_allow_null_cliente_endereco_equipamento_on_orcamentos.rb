# frozen_string_literal: true

class AllowNullClienteEnderecoEquipamentoOnOrcamentos < ActiveRecord::Migration[8.0]
  def change
    change_column_null :orcamentos, :cliente_id, true
    change_column_null :orcamentos, :endereco_id, true
    change_column_null :orcamento_servicos, :equipamento_id, true

    remove_index :orcamento_servicos, name: "idx_orc_servicos_unique", column: [ :orcamento_id, :equipamento_id, :valor_por_andar_id ]

    add_index :orcamento_servicos,
              [ :orcamento_id, :equipamento_id, :valor_por_andar_id ],
              unique: true,
              where: "equipamento_id IS NOT NULL",
              name: "idx_orc_servicos_unique_com_equipamento"

    add_index :orcamento_servicos,
              [ :orcamento_id, :valor_por_andar_id ],
              unique: true,
              where: "equipamento_id IS NULL",
              name: "idx_orc_servicos_unique_avulso"
  end
end
