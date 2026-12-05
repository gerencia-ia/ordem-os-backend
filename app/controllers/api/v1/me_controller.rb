# frozen_string_literal: true

module Api
  module V1
    class MeController < BaseController
      def show
        render json: current_user, serializer: UserSerializer, status: :ok
      end

      def update
        if current_user.update(me_params)
          render json: current_user, serializer: UserSerializer, status: :ok
        else
          render_validation_errors(current_user)
        end
      end

      def senha
        unless current_user.authenticate(params[:senha_atual].to_s)
          return render json: { error: "Senha atual incorreta." }, status: :unprocessable_entity
        end

        nova_senha = params[:nova_senha].to_s
        if nova_senha.blank? || nova_senha.length < 6
          return render json: { error: "A nova senha deve ter pelo menos 6 caracteres." },
                        status: :unprocessable_entity
        end

        if nova_senha != params[:confirmacao_senha].to_s
          return render json: { error: "A confirmação da senha não confere." },
                        status: :unprocessable_entity
        end

        if current_user.update(password: nova_senha)
          render json: { message: "Senha alterada com sucesso." }, status: :ok
        else
          render_validation_errors(current_user)
        end
      end

      def preferencias
        raw = params[:preferencias_notificacao]
        unless raw.is_a?(ActionController::Parameters) || raw.is_a?(Hash)
          return render json: { error: "Parâmetro preferencias_notificacao inválido." },
                        status: :unprocessable_entity
        end

        attrs = raw.to_unsafe_h.slice("exibir_toast_tempo_real", "tipos_desativados")
        preferencia = current_user.preferencia_notificacao_atual

        if preferencia.update(attrs)
          render json: { preferencias_notificacao: preferencia.as_preferences_hash }, status: :ok
        else
          render_validation_errors(preferencia)
        end
      end

      private

      def me_params
        data = params[:user].present? ? params.require(:user) : params
        data.permit(:nome, :email, :telefone)
      end
    end
  end
end
