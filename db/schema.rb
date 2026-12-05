# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.0].define(version: 2026_12_05_130000) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "active_storage_attachments", force: :cascade do |t|
    t.string "name", null: false
    t.string "record_type", null: false
    t.bigint "record_id", null: false
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.string "key", null: false
    t.string "filename", null: false
    t.string "content_type"
    t.text "metadata"
    t.string "service_name", null: false
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.datetime "created_at", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "andares", force: :cascade do |t|
    t.string "descricao"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "categorias_servicos", force: :cascade do |t|
    t.string "descricao", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "clientes", force: :cascade do |t|
    t.string "nome"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "email"
    t.datetime "data_registro"
    t.date "data_ultima_visita"
  end

  create_table "configuracoes_sistema", force: :cascade do |t|
    t.string "empresa_nome", default: "OSControl Climatização", null: false
    t.string "empresa_razao_social"
    t.string "empresa_cnpj"
    t.string "empresa_telefone"
    t.string "empresa_email"
    t.string "empresa_endereco"
    t.string "aparencia_tema", default: "dark", null: false
    t.integer "orcamento_validade_padrao_dias", default: 15, null: false
    t.text "orcamento_condicoes_pagamento_padrao", default: "Pagamento a combinar na aprovação. Garantia de 90 dias sobre os serviços executados."
    t.text "orcamento_observacao_padrao"
    t.boolean "orcamento_exibir_assinatura_pdf", default: true, null: false
    t.bigint "os_prioridade_padrao_id"
    t.integer "os_prazo_vencimento_padrao_dias"
    t.boolean "os_exigir_laudo_conclusao", default: false, null: false
    t.text "os_template_whatsapp", default: "Olá {{cliente}}, tudo bem? Entramos em contato a respeito da sua Ordem de Serviço."
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "aparencia_cor_primaria", default: "azul_petroleo", null: false
    t.index ["os_prioridade_padrao_id"], name: "index_configuracoes_sistema_on_os_prioridade_padrao_id"
  end

  create_table "enderecos", force: :cascade do |t|
    t.string "cidade"
    t.bigint "cliente_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "rua"
    t.string "numero"
    t.string "bairro"
    t.string "complemento"
    t.string "cep"
    t.index ["cliente_id"], name: "index_enderecos_on_cliente_id"
  end

  create_table "equipamentos", force: :cascade do |t|
    t.string "marca"
    t.string "observacao"
    t.bigint "cliente_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "local_instalacao"
    t.string "btus"
    t.bigint "andar_id", null: false
    t.index ["andar_id"], name: "index_equipamentos_on_andar_id"
    t.index ["cliente_id"], name: "index_equipamentos_on_cliente_id"
  end

  create_table "materiais", force: :cascade do |t|
    t.string "nome", null: false
    t.text "descricao"
    t.decimal "valor_referencia", precision: 10, scale: 2
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "notificacoes", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "ator_id"
    t.string "tipo", null: false
    t.string "titulo", null: false
    t.text "mensagem", null: false
    t.string "notificavel_type"
    t.bigint "notificavel_id"
    t.jsonb "dados", default: {}, null: false
    t.datetime "lida_em"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["ator_id"], name: "index_notificacoes_on_ator_id"
    t.index ["notificavel_type", "notificavel_id"], name: "index_notificacoes_on_notificavel"
    t.index ["user_id", "lida_em", "created_at"], name: "idx_notificacoes_user_leitura_criacao"
    t.index ["user_id"], name: "index_notificacoes_on_user_id"
  end

  create_table "orcamento_equipamentos", force: :cascade do |t|
    t.bigint "orcamento_id", null: false
    t.bigint "equipamento_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["equipamento_id"], name: "index_orcamento_equipamentos_on_equipamento_id"
    t.index ["orcamento_id", "equipamento_id"], name: "idx_on_orcamento_id_equipamento_id_37a34327c0", unique: true
    t.index ["orcamento_id"], name: "index_orcamento_equipamentos_on_orcamento_id"
  end

  create_table "orcamento_materiais", force: :cascade do |t|
    t.bigint "orcamento_id", null: false
    t.bigint "material_id"
    t.string "nome_material", null: false
    t.decimal "valor", precision: 10, scale: 2, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["material_id"], name: "index_orcamento_materiais_on_material_id"
    t.index ["orcamento_id"], name: "index_orcamento_materiais_on_orcamento_id"
  end

  create_table "orcamento_servicos", force: :cascade do |t|
    t.bigint "orcamento_id", null: false
    t.bigint "equipamento_id"
    t.bigint "valor_por_andar_id", null: false
    t.integer "quantidade", default: 1, null: false
    t.string "nome_servico"
    t.decimal "valor_unitario", precision: 10, scale: 2
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["equipamento_id"], name: "index_orcamento_servicos_on_equipamento_id"
    t.index ["orcamento_id", "equipamento_id", "valor_por_andar_id"], name: "idx_orc_servicos_unique_com_equipamento", unique: true, where: "(equipamento_id IS NOT NULL)"
    t.index ["orcamento_id", "valor_por_andar_id"], name: "idx_orc_servicos_unique_avulso", unique: true, where: "(equipamento_id IS NULL)"
    t.index ["orcamento_id"], name: "index_orcamento_servicos_on_orcamento_id"
    t.index ["valor_por_andar_id"], name: "index_orcamento_servicos_on_valor_por_andar_id"
  end

  create_table "orcamentos", force: :cascade do |t|
    t.string "numero_orcamento", null: false
    t.bigint "cliente_id"
    t.bigint "endereco_id"
    t.bigint "ordem_servico_id"
    t.string "status", default: "rascunho", null: false
    t.date "data_validade"
    t.decimal "subtotal_servicos", precision: 10, scale: 2, default: "0.0", null: false
    t.decimal "subtotal_materiais", precision: 10, scale: 2, default: "0.0", null: false
    t.decimal "desconto", precision: 10, scale: 2, default: "0.0", null: false
    t.decimal "valor_total", precision: 10, scale: 2, default: "0.0", null: false
    t.text "condicoes_pagamento"
    t.text "observacao"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["cliente_id"], name: "index_orcamentos_on_cliente_id"
    t.index ["endereco_id"], name: "index_orcamentos_on_endereco_id"
    t.index ["numero_orcamento"], name: "index_orcamentos_on_numero_orcamento", unique: true
    t.index ["ordem_servico_id"], name: "index_orcamentos_on_ordem_servico_id", unique: true, where: "(ordem_servico_id IS NOT NULL)"
    t.index ["status"], name: "index_orcamentos_on_status"
  end

  create_table "ordem_servicos", force: :cascade do |t|
    t.bigint "status_id"
    t.datetime "data_agendamento"
    t.date "data_fechamento"
    t.string "observacao"
    t.bigint "prioridade_id"
    t.decimal "valor_total", precision: 10, scale: 2
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "numero_ordem"
    t.string "descricao"
    t.date "data_vencimento"
    t.decimal "custo_estimado", precision: 10, scale: 2
    t.bigint "cliente_id"
    t.datetime "data_inicio_atendimento"
    t.datetime "data_fim_atendimento"
    t.bigint "endereco_id"
    t.index ["cliente_id"], name: "index_ordem_servicos_on_cliente_id"
    t.index ["endereco_id"], name: "index_ordem_servicos_on_endereco_id"
    t.index ["prioridade_id"], name: "index_ordem_servicos_on_prioridade_id"
    t.index ["status_id"], name: "index_ordem_servicos_on_status_id"
  end

  create_table "os_equipamentos", force: :cascade do |t|
    t.bigint "equipamento_id"
    t.bigint "ordem_servico_id"
    t.string "laudo"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["equipamento_id"], name: "index_os_equipamentos_on_equipamento_id"
    t.index ["ordem_servico_id"], name: "index_os_equipamentos_on_ordem_servico_id"
  end

  create_table "os_materiais", force: :cascade do |t|
    t.bigint "ordem_servico_id", null: false
    t.bigint "material_id"
    t.string "nome_material", null: false
    t.decimal "valor", precision: 10, scale: 2, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["material_id"], name: "index_os_materiais_on_material_id"
    t.index ["ordem_servico_id"], name: "index_os_materiais_on_ordem_servico_id"
  end

  create_table "os_servicos", force: :cascade do |t|
    t.bigint "ordem_servico_id"
    t.integer "quantidade", default: 1
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "nome_servico"
    t.decimal "valor_unitario", precision: 10, scale: 2
    t.bigint "valor_por_andar_id", null: false
    t.bigint "equipamento_id", null: false
    t.index ["equipamento_id"], name: "index_os_servicos_on_equipamento_id"
    t.index ["ordem_servico_id"], name: "index_os_servicos_on_ordem_servico_id"
    t.index ["valor_por_andar_id"], name: "index_os_servicos_on_valor_por_andar_id"
  end

  create_table "os_tecnicos", force: :cascade do |t|
    t.bigint "ordem_servico_id"
    t.bigint "user_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["ordem_servico_id"], name: "index_os_tecnicos_on_ordem_servico_id"
  end

  create_table "preferencias_notificacao", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.boolean "exibir_toast_tempo_real", default: true, null: false
    t.string "tipos_desativados", default: [], null: false, array: true
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_preferencias_notificacao_on_user_id", unique: true
  end

  create_table "prioridades", force: :cascade do |t|
    t.string "descricao"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "roles", force: :cascade do |t|
    t.string "nome"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "servicos", force: :cascade do |t|
    t.string "nome"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "tempo_servico"
    t.bigint "categorias_servico_id"
    t.index ["categorias_servico_id"], name: "index_servicos_on_categorias_servico_id"
  end

  create_table "sessions", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "token", null: false
    t.string "ip_address"
    t.string "user_agent"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.boolean "remember_me", default: false, null: false
    t.datetime "expires_at"
    t.index ["expires_at"], name: "index_sessions_on_expires_at"
    t.index ["token"], name: "index_sessions_on_token", unique: true
    t.index ["user_id"], name: "index_sessions_on_user_id"
  end

  create_table "solid_cable_messages", force: :cascade do |t|
    t.binary "channel", null: false
    t.binary "payload", null: false
    t.datetime "created_at", null: false
    t.bigint "channel_hash", null: false
    t.index ["channel_hash"], name: "index_solid_cable_messages_on_channel_hash"
    t.index ["created_at"], name: "index_solid_cable_messages_on_created_at"
  end

  create_table "status", force: :cascade do |t|
    t.string "nome"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "tarefas", force: :cascade do |t|
    t.bigint "ordem_servico_id", null: false
    t.string "descricao"
    t.bigint "status_id", null: false
    t.bigint "user_id"
    t.datetime "data_inicio"
    t.datetime "data_fim"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["ordem_servico_id"], name: "index_tarefas_on_ordem_servico_id"
    t.index ["status_id"], name: "index_tarefas_on_status_id"
  end

  create_table "telefones", force: :cascade do |t|
    t.string "numero"
    t.bigint "cliente_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["cliente_id"], name: "index_telefones_on_cliente_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "nome"
    t.string "cpf", null: false
    t.string "email"
    t.string "telefone"
    t.bigint "role_id"
    t.string "password_digest", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["cpf"], name: "index_users_on_cpf", unique: true
    t.index ["role_id"], name: "index_users_on_role_id"
  end

  create_table "valores_por_andares", force: :cascade do |t|
    t.bigint "servico_id", null: false
    t.bigint "andar_id", null: false
    t.decimal "valor", precision: 10, scale: 2
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["andar_id"], name: "index_valores_por_andares_on_andar_id"
    t.index ["servico_id"], name: "index_valores_por_andares_on_servico_id"
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "configuracoes_sistema", "prioridades", column: "os_prioridade_padrao_id", on_delete: :nullify
  add_foreign_key "enderecos", "clientes"
  add_foreign_key "equipamentos", "andares"
  add_foreign_key "equipamentos", "clientes"
  add_foreign_key "notificacoes", "users", column: "ator_id", on_delete: :nullify
  add_foreign_key "notificacoes", "users", on_delete: :cascade
  add_foreign_key "orcamento_equipamentos", "equipamentos"
  add_foreign_key "orcamento_equipamentos", "orcamentos"
  add_foreign_key "orcamento_materiais", "materiais", on_delete: :nullify
  add_foreign_key "orcamento_materiais", "orcamentos"
  add_foreign_key "orcamento_servicos", "equipamentos"
  add_foreign_key "orcamento_servicos", "orcamentos"
  add_foreign_key "orcamento_servicos", "valores_por_andares"
  add_foreign_key "orcamentos", "clientes"
  add_foreign_key "orcamentos", "enderecos"
  add_foreign_key "orcamentos", "ordem_servicos", on_delete: :nullify
  add_foreign_key "ordem_servicos", "clientes"
  add_foreign_key "ordem_servicos", "enderecos"
  add_foreign_key "ordem_servicos", "prioridades"
  add_foreign_key "ordem_servicos", "status"
  add_foreign_key "os_equipamentos", "equipamentos"
  add_foreign_key "os_equipamentos", "ordem_servicos"
  add_foreign_key "os_materiais", "materiais", on_delete: :nullify
  add_foreign_key "os_materiais", "ordem_servicos"
  add_foreign_key "os_servicos", "equipamentos"
  add_foreign_key "os_servicos", "ordem_servicos"
  add_foreign_key "os_servicos", "valores_por_andares"
  add_foreign_key "os_tecnicos", "ordem_servicos"
  add_foreign_key "os_tecnicos", "users"
  add_foreign_key "preferencias_notificacao", "users", on_delete: :cascade
  add_foreign_key "servicos", "categorias_servicos"
  add_foreign_key "sessions", "users"
  add_foreign_key "tarefas", "ordem_servicos"
  add_foreign_key "tarefas", "status"
  add_foreign_key "tarefas", "users"
  add_foreign_key "telefones", "clientes"
  add_foreign_key "users", "roles"
  add_foreign_key "valores_por_andares", "andares"
  add_foreign_key "valores_por_andares", "servicos"
end
