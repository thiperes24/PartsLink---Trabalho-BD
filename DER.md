# DER – Diagrama Entidade-Relacionamento (PartsLink)

O DER mostra as tabelas (entidades) e como elas se ligam (relacionamentos). `1` = um, `N` = vários.
O GitHub desenha o diagrama abaixo automaticamente.

```mermaid
erDiagram
    pedido_item ||--o| avaliacao : "id_item"
    usuario ||--o{ avaliacao : "id_usuario"
    vendedor ||--o{ avaliacao : "id_vendedor"
    categoria_peca ||--o{ categoria_peca : "id_categoria_pai"
    veiculo_modelo ||--o{ compatibilidade_peca_veiculo : "id_modelo"
    peca ||--o{ compatibilidade_peca_veiculo : "id_peca"
    termo_versao ||--o{ consentimento : "id_termo"
    usuario ||--o{ consentimento : "id_usuario"
    peca ||--o{ cotacao : "id_peca"
    usuario ||--o{ cotacao : "id_usuario"
    veiculo_usuario ||--o{ cotacao : "id_veiculo_usuario"
    cotacao ||--o{ cotacao_resposta : "id_cotacao"
    vendedor ||--o{ cotacao_resposta : "id_vendedor"
    usuario ||--o{ endereco : "id_usuario"
    usuario ||--o{ log_acesso : "id_usuario"
    peca ||--o{ oferta : "id_peca"
    vendedor ||--o{ oferta : "id_vendedor"
    pedido ||--o{ pagamento : "id_pedido"
    categoria_peca ||--o{ peca : "id_categoria"
    endereco ||--o{ pedido : "id_endereco_entrega"
    usuario ||--o{ pedido : "id_usuario"
    oferta ||--o{ pedido_item : "id_oferta"
    pedido ||--o{ pedido_item : "id_pedido"
    usuario ||--o{ solicitacao_titular : "id_admin"
    usuario ||--o{ solicitacao_titular : "id_usuario"
    perfil ||--o{ usuario : "id_perfil"
    veiculo_modelo ||--o{ veiculo_usuario : "id_modelo"
    usuario ||--o{ veiculo_usuario : "id_usuario"
    usuario ||--o| vendedor : "id_usuario"
    perfil {
        tinyint id_perfil PK
        varchar nome
        varchar descricao
    }
    usuario {
        int id_usuario PK
        tinyint id_perfil FK
        varchar nome
        varchar email
        varchar senha_hash
        varbinary cpf_criptografado
        varchar telefone
        date data_nascimento
        tinyint ativo
        datetime anonimizado_em
        datetime criado_em
        datetime atualizado_em
        datetime deletado_em
    }
    endereco {
        int id_endereco PK
        int id_usuario FK
        char cep
        varchar logradouro
        varchar numero
        varchar complemento
        varchar bairro
        varchar cidade
        char uf
        tinyint principal
        datetime criado_em
        datetime deletado_em
    }
    veiculo_modelo {
        int id_modelo PK
        varchar marca
        varchar modelo
        smallint ano
    }
    veiculo_usuario {
        int id_veiculo_usuario PK
        int id_usuario FK
        int id_modelo FK
        varchar apelido
        varchar placa
        datetime criado_em
        datetime deletado_em
    }
    categoria_peca {
        int id_categoria PK
        int id_categoria_pai FK
        varchar nome
    }
    peca {
        int id_peca PK
        int id_categoria FK
        varchar nome
        varchar fabricante
        varchar codigo_fabricante
        text descricao
        tinyint ativo
        datetime criado_em
    }
    compatibilidade_peca_veiculo {
        int id_peca PK,FK
        int id_modelo PK,FK
    }
    vendedor {
        int id_vendedor PK
        int id_usuario FK
        varchar razao_social
        varchar nome_fantasia
        char cnpj
        decimal nota_media
        tinyint aprovado
        datetime criado_em
    }
    oferta {
        int id_oferta PK
        int id_vendedor FK
        int id_peca FK
        decimal preco
        int quantidade_estoque
        enum condicao
        tinyint ativo
        datetime criado_em
        datetime atualizado_em
    }
    cotacao {
        int id_cotacao PK
        int id_usuario FK
        int id_peca FK
        int id_veiculo_usuario FK
        int quantidade
        varchar observacao
        enum status
        datetime criado_em
    }
    cotacao_resposta {
        int id_resposta PK
        int id_cotacao FK
        int id_vendedor FK
        decimal preco_ofertado
        smallint prazo_entrega_dias
        varchar mensagem
        tinyint aceita
        datetime criado_em
    }
    pedido {
        int id_pedido PK
        int id_usuario FK
        int id_endereco_entrega FK
        enum status
        decimal valor_total
        datetime criado_em
        datetime atualizado_em
    }
    pedido_item {
        int id_item PK
        int id_pedido FK
        int id_oferta FK
        int quantidade
        decimal preco_unitario
    }
    pagamento {
        int id_pagamento PK
        int id_pedido FK
        enum metodo
        enum status
        decimal valor
        datetime pago_em
        datetime criado_em
    }
    avaliacao {
        int id_avaliacao PK
        int id_item FK
        int id_usuario FK
        int id_vendedor FK
        tinyint nota
        varchar comentario
        datetime criado_em
    }
    audit_log {
        bigint id_log PK
        varchar tabela
        enum operacao
        varchar id_registro
        json dados_antigos
        json dados_novos
        int id_usuario_app
        varchar usuario_banco
        datetime data_hora
    }
    log_acesso {
        bigint id_acesso PK
        int id_usuario FK
        enum evento
        varchar ip
        varchar detalhes
        datetime data_hora
    }
    termo_versao {
        int id_termo PK
        enum tipo
        varchar versao
        text texto
        date vigente_desde
    }
    consentimento {
        int id_consentimento PK
        int id_usuario FK
        int id_termo FK
        varchar finalidade
        tinyint aceito
        datetime data_aceite
        datetime data_revogacao
        varchar ip
    }
    solicitacao_titular {
        int id_solicitacao PK
        int id_usuario FK
        enum tipo
        enum status
        varchar descricao
        datetime data_solicitacao
        date prazo_resposta
        datetime data_conclusao
        int id_admin FK
        varchar resposta
    }
    base_legal_tratamento {
        int id_base PK
        varchar tabela_origem
        varchar dado_pessoal
        varchar finalidade
        enum base_legal
        smallint prazo_retencao_meses
    }
```

## Principais relacionamentos

- Um **perfil** tem vários **usuários**; um usuário tem vários **endereços** e **veículos**.
- Um **vendedor** é um usuário com perfil VENDEDOR e publica várias **ofertas** de **peças**.
- **Peça** e **veículo_modelo** se ligam por `compatibilidade_peca_veiculo` (N:N).
- Um **pedido** tem vários **itens**; cada item vem de uma **oferta**. O pedido tem **pagamentos**.
- Cada item pode receber uma **avaliação** (1:1).
- **Cotação** (comprador) recebe várias **respostas** (vendedores).
- LGPD: o usuário tem vários **consentimentos** (de uma versão de **termo**) e **solicitações do titular**.
- Auditoria: `audit_log` e `log_acesso` registram alterações e acessos (o `audit_log` guarda o id do usuário sem FK, para o histórico nunca ser bloqueado).
