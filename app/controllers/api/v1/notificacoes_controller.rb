# frozen_string_literal: true

module Api
  module V1
    class NotificacoesController < BaseController
      before_action :set_notificacao, only: [ :show, :marcar_lida, :destroy ]

      def index
        authorize! Notificacao

        @notificacoes = authorized_scope(Notificacao.includes(:ator).recentes)

        if params[:lida] == "true"
          @notificacoes = @notificacoes.lidas
        elsif params[:lida] == "false"
          @notificacoes = @notificacoes.nao_lidas
        end

        @notificacoes = @notificacoes.por_tipo(params[:tipo]) if params[:tipo].present?

        limit = params[:limit].present? ? params[:limit].to_i.clamp(1, 100) : 50
        @notificacoes = @notificacoes.limit(limit)

        render json: @notificacoes
      end

      def show
        authorize! @notificacao
        render json: @notificacao
      end

      def nao_lidas_count
        authorize! Notificacao, to: :nao_lidas_count?

        render json: { nao_lidas_count: authorized_scope(Notificacao.nao_lidas).count }
      end

      def marcar_lida
        authorize! @notificacao, to: :marcar_lida?

        @notificacao.marcar_como_lida!
        Notificacoes::Disparar.broadcast_leitura(user: current_user, notificacao_id: @notificacao.id)

        render json: @notificacao
      end

      def marcar_todas_lidas
        authorize! Notificacao, to: :marcar_todas_lidas?

        agora = Time.current
        authorized_scope(Notificacao.nao_lidas).update_all(lida_em: agora, updated_at: agora)
        Notificacoes::Disparar.broadcast_todas_lidas(user: current_user)

        render json: { nao_lidas_count: 0 }
      end

      def destroy
        authorize! @notificacao

        era_nao_lida = !@notificacao.lida?
        @notificacao.destroy
        Notificacoes::Disparar.broadcast_contador(user: current_user) if era_nao_lida

        head :no_content
      end

      private

      def set_notificacao
        @notificacao = Notificacao.includes(:ator).find(params[:id])
      rescue ActiveRecord::RecordNotFound
        render json: { error: "Not found" }, status: :not_found
      end
    end
  end
end
