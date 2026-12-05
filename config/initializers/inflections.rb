# Be sure to restart your server when you modify this file.

# Add new inflection rules using the following format. Inflections
# are locale specific, and you may define rules for as many different
# locales as you wish. All of these examples are active by default:
# ActiveSupport::Inflector.inflections(:en) do |inflect|
#   inflect.plural /^(ox)$/i, "\\1en"
#   inflect.singular /^(ox)en/i, "\\1"
#   inflect.irregular "person", "people"
#   inflect.uncountable %w( fish sheep )
# end

# These inflection rules are supported but not enabled by default:
# ActiveSupport::Inflector.inflections(:en) do |inflect|
#   inflect.acronym "RESTful"
# end

ActiveSupport::Inflector.inflections(:en) do |inflect|
  # ...existing inflections...

  # torna "status" igual no singular e no plural
  inflect.uncountable %w[ status ]

  inflect.irregular "andar", "andares"
  inflect.irregular "material", "materiais"
  inflect.irregular "valor_por_andar", "valores_por_andares"
  inflect.irregular "notificacao", "notificacoes"
  inflect.irregular "configuracao_sistema", "configuracoes_sistema"
  inflect.irregular "configuracao", "configuracoes"
  inflect.irregular "preferencia_notificacao", "preferencias_notificacao"
end
