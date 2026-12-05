# frozen_string_literal: true

class CreateConfiguracoesSistema < ActiveRecord::Migration[8.0]
  def change
    create_table :configuracoes_sistema do |t|
      # Dados da Empresa (usados em PDF de Orçamento e cabeçalhos)
      t.string  :empresa_nome, null: false, default: "OSControl Climatização"
      t.string  :empresa_razao_social
      t.string  :empresa_cnpj
      t.string  :empresa_telefone
      t.string  :empresa_email
      t.string  :empresa_endereco

      # Aparência Global do Sistema (apenas Administrador edita)
      # Valores permitidos: "light", "dark", "system"
      t.string  :aparencia_tema, null: false, default: "dark"

      # Módulo de Orçamentos
      t.integer :orcamento_validade_padrao_dias, null: false, default: 15
      t.text    :orcamento_condicoes_pagamento_padrao,
                default: "Pagamento a combinar na aprovação. Garantia de 90 dias sobre os serviços executados."
      t.text    :orcamento_observacao_padrao
      t.boolean :orcamento_exibir_assinatura_pdf, null: false, default: true

      # Módulo de Ordens de Serviço
      t.references :os_prioridade_padrao, foreign_key: { to_table: :prioridades, on_delete: :nullify }, null: true
      t.integer :os_prazo_vencimento_padrao_dias, null: true
      t.boolean :os_exigir_laudo_conclusao, null: false, default: false
      t.text    :os_template_whatsapp,
                default: "Olá {{cliente}}, tudo bem? Entramos em contato a respeito da sua Ordem de Serviço."

      t.timestamps
    end
  end
end
