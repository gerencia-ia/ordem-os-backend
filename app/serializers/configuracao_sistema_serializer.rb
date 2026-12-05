# frozen_string_literal: true

class ConfiguracaoSistemaSerializer < ActiveModel::Serializer
  attributes :id,
             :empresa_nome,
             :empresa_razao_social,
             :empresa_cnpj,
             :empresa_telefone,
             :empresa_email,
             :empresa_endereco,
             :aparencia_tema,
             :aparencia_cor_primaria,
             :logo_url,
             :orcamento_validade_padrao_dias,
             :orcamento_condicoes_pagamento_padrao,
             :orcamento_observacao_padrao,
             :orcamento_exibir_assinatura_pdf,
             :os_prioridade_padrao_id,
             :os_prazo_vencimento_padrao_dias,
             :os_exigir_laudo_conclusao,
             :os_template_whatsapp,
             :updated_at

  def logo_url
    return nil unless object.logo.attached?

    Rails.application.routes.url_helpers.rails_blob_url(
      object.logo,
      host: ENV.fetch("API_HOST", "http://localhost:4000")
    )
  end
end
