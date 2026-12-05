# frozen_string_literal: true

module Notificacoes
  class Disparar
    class << self
      def call(destinatarios:, tipo:, titulo:, mensagem:, notificavel: nil, ator: Current.user, dados: {})
        elegiveis = destinatarios_elegiveis(destinatarios, tipo: tipo, ator: ator)
        return [] if elegiveis.empty?

        elegiveis.map do |user|
          notificacao = Notificacao.create!(
            user: user,
            ator: ator,
            tipo: tipo,
            titulo: titulo,
            mensagem: mensagem,
            notificavel: notificavel,
            dados: dados
          )

          broadcast_nova_notificacao(user: user, notificacao: notificacao)
          notificacao
        end
      end

      def os_tecnico_atribuido(ordem_servico:, tecnico:, ator: Current.user)
        call(
          destinatarios: [ tecnico ],
          tipo: "os_tecnico_atribuido",
          titulo: "Você foi atribuído a uma Ordem de Serviço",
          mensagem: "A OS #{ordem_servico.numero_ordem} foi atribuída a você.",
          notificavel: ordem_servico,
          ator: ator,
          dados: {
            ordem_servico_id: ordem_servico.id,
            numero_ordem: ordem_servico.numero_ordem
          }
        )
      end

      def os_tecnico_removido(ordem_servico:, tecnico:, ator: Current.user)
        call(
          destinatarios: [ tecnico ],
          tipo: "os_tecnico_removido",
          titulo: "Você foi removido de uma Ordem de Serviço",
          mensagem: "Você foi removido da OS #{ordem_servico.numero_ordem}.",
          notificavel: ordem_servico,
          ator: ator,
          dados: {
            ordem_servico_id: ordem_servico.id,
            numero_ordem: ordem_servico.numero_ordem
          }
        )
      end

      def os_concluida(ordem_servico:, ator: Current.user)
        call(
          destinatarios: gestores,
          tipo: "os_concluida",
          titulo: "Ordem de Serviço concluída",
          mensagem: "A OS #{ordem_servico.numero_ordem} foi marcada como concluída.",
          notificavel: ordem_servico,
          ator: ator,
          dados: {
            ordem_servico_id: ordem_servico.id,
            numero_ordem: ordem_servico.numero_ordem
          }
        )
      end

      def orcamento_aprovado(orcamento:, ator: Current.user)
        call(
          destinatarios: gestores,
          tipo: "orcamento_aprovado",
          titulo: "Orçamento aprovado",
          mensagem: "O orçamento #{orcamento.numero_orcamento} foi aprovado.",
          notificavel: orcamento,
          ator: ator,
          dados: {
            orcamento_id: orcamento.id,
            numero_orcamento: orcamento.numero_orcamento
          }
        )
      end

      def orcamento_recusado(orcamento:, ator: Current.user)
        call(
          destinatarios: gestores,
          tipo: "orcamento_recusado",
          titulo: "Orçamento recusado",
          mensagem: "O orçamento #{orcamento.numero_orcamento} foi recusado.",
          notificavel: orcamento,
          ator: ator,
          dados: {
            orcamento_id: orcamento.id,
            numero_orcamento: orcamento.numero_orcamento
          }
        )
      end

      def orcamento_convertido(orcamento:, ordem_servico:, ator: Current.user)
        call(
          destinatarios: gestores,
          tipo: "orcamento_convertido",
          titulo: "Orçamento convertido em OS",
          mensagem: "O orçamento #{orcamento.numero_orcamento} foi convertido na OS #{ordem_servico.numero_ordem}.",
          notificavel: ordem_servico,
          ator: ator,
          dados: {
            orcamento_id: orcamento.id,
            numero_orcamento: orcamento.numero_orcamento,
            ordem_servico_id: ordem_servico.id,
            numero_ordem: ordem_servico.numero_ordem
          }
        )
      end

      def broadcast_leitura(user:, notificacao_id:)
        broadcast(
          user,
          {
            evento: "notificacao_lida",
            notificacao_id: notificacao_id,
            nao_lidas_count: user.notificacoes.nao_lidas.count
          }
        )
      end

      def broadcast_todas_lidas(user:)
        broadcast(
          user,
          {
            evento: "todas_lidas",
            nao_lidas_count: 0
          }
        )
      end

      def broadcast_contador(user:)
        broadcast(
          user,
          {
            evento: "contador_atualizado",
            nao_lidas_count: user.notificacoes.nao_lidas.count
          }
        )
      end

      private

      def gestores
        User.includes(:preferencia_notificacao)
            .joins(:role)
            .where("LOWER(roles.nome) IN (?)", %w[administrador secretaria])
      end

      # Ponto único de filtragem de destinatários:
      # futuras preferências por usuário/tipo (opt-out) devem ser aplicadas aqui.
      def destinatarios_elegiveis(destinatarios, tipo:, ator:)
        Array(destinatarios)
          .compact
          .uniq(&:id)
          .reject { |user| ator.present? && user.id == ator.id }
          .reject { |user| user.notificacao_desativada?(tipo) }
      end

      def broadcast_nova_notificacao(user:, notificacao:)
        serialized = ActiveModelSerializers::SerializableResource.new(
          notificacao,
          serializer: NotificacaoSerializer
        ).as_json

        broadcast(
          user,
          {
            evento: "nova_notificacao",
            notificacao: serialized,
            nao_lidas_count: user.notificacoes.nao_lidas.count
          }
        )
      end

      def broadcast(user, payload)
        NotificacoesChannel.broadcast_to(user, payload)
      rescue StandardError => e
        Rails.logger.error("[Notificacoes] Falha ao publicar no Action Cable (user=#{user.id}): #{e.class} - #{e.message}")
      end
    end
  end
end
