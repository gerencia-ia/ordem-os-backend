# frozen_string_literal: true

module Api
  module V1
    class ConfiguracoesController < BaseController
      ADMIN_ONLY_FIELDS = %w[
        empresa_nome
        empresa_razao_social
        empresa_cnpj
        empresa_telefone
        empresa_email
        empresa_endereco
        aparencia_tema
        aparencia_cor_primaria
      ].freeze

      OPERATIONAL_FIELDS = %w[
        orcamento_validade_padrao_dias
        orcamento_condicoes_pagamento_padrao
        orcamento_observacao_padrao
        orcamento_exibir_assinatura_pdf
        os_prioridade_padrao_id
        os_prazo_vencimento_padrao_dias
        os_exigir_laudo_conclusao
        os_template_whatsapp
      ].freeze

      ALL_FIELDS = (ADMIN_ONLY_FIELDS + OPERATIONAL_FIELDS).freeze

      def show
        configuracao = ConfiguracaoSistema.instancia
        authorize! configuracao

        render json: configuracao, serializer: ConfiguracaoSistemaSerializer, status: :ok
      end

      def update
        configuracao = ConfiguracaoSistema.instancia
        authorize! configuracao

        raw_params = configuracao_raw_params

        if !current_user.admin? && (raw_params.keys.map(&:to_s) & ADMIN_ONLY_FIELDS).any?
          return render json: { error: "Apenas administradores podem alterar dados da empresa ou aparência do sistema." },
                        status: :forbidden
        end

        permitted = current_user.admin? ? raw_params.permit(ALL_FIELDS) : raw_params.permit(OPERATIONAL_FIELDS)

        if configuracao.update(permitted)
          render json: configuracao, serializer: ConfiguracaoSistemaSerializer, status: :ok
        else
          render_validation_errors(configuracao)
        end
      end

      def update_logo
        configuracao = ConfiguracaoSistema.instancia
        authorize! configuracao, to: :update_logo?

        if params[:logo].blank?
          return render json: { error: "Arquivo de logo é obrigatório." }, status: :unprocessable_entity
        end

        if configuracao.update(logo: params[:logo])
          render json: configuracao, serializer: ConfiguracaoSistemaSerializer, status: :ok
        else
          render_validation_errors(configuracao)
        end
      end

      def destroy_logo
        configuracao = ConfiguracaoSistema.instancia
        authorize! configuracao, to: :destroy_logo?

        configuracao.logo.purge if configuracao.logo.attached?

        render json: configuracao, serializer: ConfiguracaoSistemaSerializer, status: :ok
      end

      private

      def configuracao_raw_params
        params[:configuracao].present? ? params.require(:configuracao) : params
      end
    end
  end
end
