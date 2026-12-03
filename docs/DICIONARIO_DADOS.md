# Dicionário de Dados – PartsLink

Banco: `partslink` (MySQL 8). Gerado a partir dos `COMMENT` do script SQL.

**Legenda:** PK = chave primária · FK = chave estrangeira · UNI = valor único · Nulo? = aceita vazio.

| # | Tabela | Descrição |
|---|--------|-----------|
| 1 | [`perfil`](#perfil) | Perfis de acesso do sistema |
| 2 | [`usuario`](#usuario) | Usuários do sistema (compradores, vendedores e administradores) |
| 3 | [`endereco`](#endereco) | Endereços dos usuários |
| 4 | [`veiculo_modelo`](#veiculo_modelo) | Catálogo de modelos de veículos |
| 5 | [`veiculo_usuario`](#veiculo_usuario) | Veículos cadastrados pelos usuários |
| 6 | [`categoria_peca`](#categoria_peca) | Categorias de peças |
| 7 | [`peca`](#peca) | Catálogo de peças |
| 8 | [`compatibilidade_peca_veiculo`](#compatibilidade_peca_veiculo) | Compatibilidade entre peças e modelos de veículos |
| 9 | [`vendedor`](#vendedor) | Vendedores (lojas) cadastrados |
| 10 | [`oferta`](#oferta) | Ofertas de peças por vendedor (preço e estoque) |
| 11 | [`cotacao`](#cotacao) | Solicitações de cotação dos compradores |
| 12 | [`cotacao_resposta`](#cotacao_resposta) | Respostas dos vendedores às cotações |
| 13 | [`pedido`](#pedido) | Pedidos de compra |
| 14 | [`pedido_item`](#pedido_item) | Itens dos pedidos |
| 15 | [`pagamento`](#pagamento) | Pagamentos simulados dos pedidos |
| 16 | [`avaliacao`](#avaliacao) | Avaliações de vendedores pelos compradores |
| 17 | [`audit_log`](#audit_log) | Trilha de auditoria de alterações |
| 18 | [`log_acesso`](#log_acesso) | Registro de acessos ao sistema |
| 19 | [`termo_versao`](#termo_versao) | Versões dos termos de uso e políticas de privacidade |
| 20 | [`consentimento`](#consentimento) | Consentimentos dos titulares (LGPD art. 8) |
| 21 | [`solicitacao_titular`](#solicitacao_titular) | Solicitações de direitos dos titulares (LGPD art. 18) |
| 22 | [`base_legal_tratamento`](#base_legal_tratamento) | Mapa de dados pessoais, finalidades e bases legais |

## perfil

Perfis de acesso do sistema

| Coluna | Tipo | Nulo? | Chave | Padrão | Descrição |
|---|---|---|---|---|---|
| `id_perfil` | tinyint unsigned | Não | PK, AUTO |  | Identificador do perfil |
| `nome` | varchar(30) | Não | UNI |  | Nome do perfil: COMPRADOR, VENDEDOR ou ADMIN |
| `descricao` | varchar(150) | Sim |  |  | Descrição das permissões do perfil |

## usuario

Usuários do sistema (compradores, vendedores e administradores)

| Coluna | Tipo | Nulo? | Chave | Padrão | Descrição |
|---|---|---|---|---|---|
| `id_usuario` | int unsigned | Não | PK, AUTO |  | Identificador do usuário |
| `id_perfil` | tinyint unsigned | Não | FK → perfil.id_perfil |  | FK: perfil do usuário |
| `nome` | varchar(120) | Não |  |  | Nome completo (dado pessoal) |
| `email` | varchar(150) | Não | UNI |  | E-mail de login (dado pessoal, único) |
| `senha_hash` | varchar(255) | Não |  |  | Hash da senha (nunca a senha em texto) |
| `cpf_criptografado` | varbinary(255) | Sim |  |  | CPF criptografado com AES (dado pessoal sensível) |
| `telefone` | varchar(20) | Sim |  |  | Telefone de contato (dado pessoal) |
| `data_nascimento` | date | Sim |  |  | Data de nascimento (dado pessoal) |
| `ativo` | tinyint(1) | Não |  | 1 | Conta ativa (1) ou inativa (0) |
| `anonimizado_em` | datetime | Sim |  |  | Data em que os dados foram anonimizados (LGPD) |
| `criado_em` | datetime | Não |  | CURRENT_TIMESTAMP | Data de criação do registro |
| `atualizado_em` | datetime | Não |  | CURRENT_TIMESTAMP | Data da última alteração |
| `deletado_em` | datetime | Sim |  |  | Exclusão lógica: data da exclusão (NULL = registro ativo) |

## endereco

Endereços dos usuários

| Coluna | Tipo | Nulo? | Chave | Padrão | Descrição |
|---|---|---|---|---|---|
| `id_endereco` | int unsigned | Não | PK, AUTO |  | Identificador do endereço |
| `id_usuario` | int unsigned | Não | FK → usuario.id_usuario |  | FK: dono do endereço |
| `cep` | char(8) | Não |  |  | CEP somente números |
| `logradouro` | varchar(150) | Não |  |  | Rua, avenida etc. |
| `numero` | varchar(10) | Não |  |  | Número (ou S/N) |
| `complemento` | varchar(60) | Sim |  |  | Complemento |
| `bairro` | varchar(80) | Não |  |  | Bairro |
| `cidade` | varchar(80) | Não |  |  | Cidade |
| `uf` | char(2) | Não |  |  | Sigla do estado |
| `principal` | tinyint(1) | Não |  | 0 | Endereço principal do usuário |
| `criado_em` | datetime | Não |  | CURRENT_TIMESTAMP | Data de criação do registro |
| `deletado_em` | datetime | Sim |  |  | Exclusão lógica |

## veiculo_modelo

Catálogo de modelos de veículos

| Coluna | Tipo | Nulo? | Chave | Padrão | Descrição |
|---|---|---|---|---|---|
| `id_modelo` | int unsigned | Não | PK, AUTO |  | Identificador do modelo |
| `marca` | varchar(50) | Não |  |  | Marca do veículo |
| `modelo` | varchar(80) | Não |  |  | Modelo do veículo |
| `ano` | smallint | Não |  |  | Ano do modelo |

## veiculo_usuario

Veículos cadastrados pelos usuários

| Coluna | Tipo | Nulo? | Chave | Padrão | Descrição |
|---|---|---|---|---|---|
| `id_veiculo_usuario` | int unsigned | Não | PK, AUTO |  | Identificador do veículo do usuário |
| `id_usuario` | int unsigned | Não | FK → usuario.id_usuario |  | FK: dono do veículo |
| `id_modelo` | int unsigned | Não | FK → veiculo_modelo.id_modelo |  | FK: modelo do veículo |
| `apelido` | varchar(40) | Sim |  |  | Apelido dado pelo usuário (ex.: Carro da família) |
| `placa` | varchar(8) | Sim |  |  | Placa (dado pessoal, opcional) |
| `criado_em` | datetime | Não |  | CURRENT_TIMESTAMP | Data de criação do registro |
| `deletado_em` | datetime | Sim |  |  | Exclusão lógica |

## categoria_peca

Categorias de peças

| Coluna | Tipo | Nulo? | Chave | Padrão | Descrição |
|---|---|---|---|---|---|
| `id_categoria` | int unsigned | Não | PK, AUTO |  | Identificador da categoria |
| `id_categoria_pai` | int unsigned | Sim | FK → categoria_peca.id_categoria |  | FK: categoria pai (NULL = categoria raiz) |
| `nome` | varchar(80) | Não | UNI |  | Nome da categoria |

## peca

Catálogo de peças

| Coluna | Tipo | Nulo? | Chave | Padrão | Descrição |
|---|---|---|---|---|---|
| `id_peca` | int unsigned | Não | PK, AUTO |  | Identificador da peça |
| `id_categoria` | int unsigned | Não | FK → categoria_peca.id_categoria |  | FK: categoria da peça |
| `nome` | varchar(120) | Não |  |  | Nome da peça |
| `fabricante` | varchar(80) | Não |  |  | Fabricante da peça |
| `codigo_fabricante` | varchar(50) | Não |  |  | Código da peça no fabricante |
| `descricao` | text | Sim |  |  | Descrição detalhada |
| `ativo` | tinyint(1) | Não |  | 1 | Peça ativa no catálogo |
| `criado_em` | datetime | Não |  | CURRENT_TIMESTAMP | Data de criação do registro |

## compatibilidade_peca_veiculo

Compatibilidade entre peças e modelos de veículos

| Coluna | Tipo | Nulo? | Chave | Padrão | Descrição |
|---|---|---|---|---|---|
| `id_peca` | int unsigned | Não | PK, FK → peca.id_peca |  | FK: peça |
| `id_modelo` | int unsigned | Não | PK, FK → veiculo_modelo.id_modelo |  | FK: modelo de veículo compatível |

## vendedor

Vendedores (lojas) cadastrados

| Coluna | Tipo | Nulo? | Chave | Padrão | Descrição |
|---|---|---|---|---|---|
| `id_vendedor` | int unsigned | Não | PK, AUTO |  | Identificador do vendedor |
| `id_usuario` | int unsigned | Não | FK → usuario.id_usuario, UNI |  | FK: usuário responsável pela loja |
| `razao_social` | varchar(150) | Não |  |  | Razão social |
| `nome_fantasia` | varchar(100) | Não |  |  | Nome fantasia exibido aos compradores |
| `cnpj` | char(14) | Não | UNI |  | CNPJ somente números |
| `nota_media` | decimal(3,2) | Não |  | 0.00 | Média das avaliações (0 a 5) |
| `aprovado` | tinyint(1) | Não |  | 0 | Cadastro aprovado pelo administrador |
| `criado_em` | datetime | Não |  | CURRENT_TIMESTAMP | Data de criação do registro |

## oferta

Ofertas de peças por vendedor (preço e estoque)

| Coluna | Tipo | Nulo? | Chave | Padrão | Descrição |
|---|---|---|---|---|---|
| `id_oferta` | int unsigned | Não | PK, AUTO |  | Identificador da oferta |
| `id_vendedor` | int unsigned | Não | FK → vendedor.id_vendedor |  | FK: vendedor que anuncia |
| `id_peca` | int unsigned | Não | FK → peca.id_peca |  | FK: peça anunciada |
| `preco` | decimal(10,2) | Não |  |  | Preço unitário em reais |
| `quantidade_estoque` | int unsigned | Não |  | 0 | Quantidade disponível em estoque |
| `condicao` | enum('NOVA','USADA','REMANUFATURADA') | Não |  | NOVA | Condição da peça |
| `ativo` | tinyint(1) | Não |  | 1 | Oferta ativa |
| `criado_em` | datetime | Não |  | CURRENT_TIMESTAMP | Data de criação do registro |
| `atualizado_em` | datetime | Não |  | CURRENT_TIMESTAMP | Data da última alteração |

## cotacao

Solicitações de cotação dos compradores

| Coluna | Tipo | Nulo? | Chave | Padrão | Descrição |
|---|---|---|---|---|---|
| `id_cotacao` | int unsigned | Não | PK, AUTO |  | Identificador da cotação |
| `id_usuario` | int unsigned | Não | FK → usuario.id_usuario |  | FK: comprador que solicitou |
| `id_peca` | int unsigned | Não | FK → peca.id_peca |  | FK: peça cotada |
| `id_veiculo_usuario` | int unsigned | Sim | FK → veiculo_usuario.id_veiculo_usuario |  | FK: veículo para o qual a peça é necessária |
| `quantidade` | int unsigned | Não |  | 1 | Quantidade desejada |
| `observacao` | varchar(255) | Sim |  |  | Observações do comprador |
| `status` | enum('ABERTA','RESPONDIDA','ENCERRADA','CANCELADA') | Não |  | ABERTA | Situação da cotação |
| `criado_em` | datetime | Não |  | CURRENT_TIMESTAMP | Data de criação do registro |

## cotacao_resposta

Respostas dos vendedores às cotações

| Coluna | Tipo | Nulo? | Chave | Padrão | Descrição |
|---|---|---|---|---|---|
| `id_resposta` | int unsigned | Não | PK, AUTO |  | Identificador da resposta |
| `id_cotacao` | int unsigned | Não | FK → cotacao.id_cotacao |  | FK: cotação respondida |
| `id_vendedor` | int unsigned | Não | FK → vendedor.id_vendedor |  | FK: vendedor que respondeu |
| `preco_ofertado` | decimal(10,2) | Não |  |  | Preço unitário proposto |
| `prazo_entrega_dias` | smallint unsigned | Não |  |  | Prazo de entrega em dias |
| `mensagem` | varchar(255) | Sim |  |  | Mensagem ao comprador |
| `aceita` | tinyint(1) | Não |  | 0 | Resposta aceita pelo comprador |
| `criado_em` | datetime | Não |  | CURRENT_TIMESTAMP | Data de criação do registro |

## pedido

Pedidos de compra

| Coluna | Tipo | Nulo? | Chave | Padrão | Descrição |
|---|---|---|---|---|---|
| `id_pedido` | int unsigned | Não | PK, AUTO |  | Identificador do pedido |
| `id_usuario` | int unsigned | Não | FK → usuario.id_usuario |  | FK: comprador |
| `id_endereco_entrega` | int unsigned | Não | FK → endereco.id_endereco |  | FK: endereço de entrega |
| `status` | enum('PENDENTE','PAGO','ENVIADO','ENTREGUE','CANCELADO') | Não |  | PENDENTE | Situação do pedido |
| `valor_total` | decimal(12,2) | Não |  | 0.00 | Soma dos itens em reais |
| `criado_em` | datetime | Não |  | CURRENT_TIMESTAMP | Data de criação do pedido |
| `atualizado_em` | datetime | Não |  | CURRENT_TIMESTAMP | Data da última alteração |

## pedido_item

Itens dos pedidos

| Coluna | Tipo | Nulo? | Chave | Padrão | Descrição |
|---|---|---|---|---|---|
| `id_item` | int unsigned | Não | PK, AUTO |  | Identificador do item |
| `id_pedido` | int unsigned | Não | FK → pedido.id_pedido |  | FK: pedido |
| `id_oferta` | int unsigned | Não | FK → oferta.id_oferta |  | FK: oferta comprada |
| `quantidade` | int unsigned | Não |  |  | Quantidade comprada |
| `preco_unitario` | decimal(10,2) | Não |  |  | Preço unitário no momento da compra |

## pagamento

Pagamentos simulados dos pedidos

| Coluna | Tipo | Nulo? | Chave | Padrão | Descrição |
|---|---|---|---|---|---|
| `id_pagamento` | int unsigned | Não | PK, AUTO |  | Identificador do pagamento |
| `id_pedido` | int unsigned | Não | FK → pedido.id_pedido |  | FK: pedido pago |
| `metodo` | enum('PIX','CARTAO','BOLETO') | Não |  |  | Forma de pagamento (simulada) |
| `status` | enum('PENDENTE','APROVADO','RECUSADO','ESTORNADO') | Não |  | PENDENTE | Situação do pagamento |
| `valor` | decimal(12,2) | Não |  |  | Valor pago em reais |
| `pago_em` | datetime | Sim |  |  | Data da aprovação |
| `criado_em` | datetime | Não |  | CURRENT_TIMESTAMP | Data de criação do registro |

## avaliacao

Avaliações de vendedores pelos compradores

| Coluna | Tipo | Nulo? | Chave | Padrão | Descrição |
|---|---|---|---|---|---|
| `id_avaliacao` | int unsigned | Não | PK, AUTO |  | Identificador da avaliação |
| `id_item` | int unsigned | Não | FK → pedido_item.id_item, UNI |  | FK: item do pedido avaliado (uma avaliação por item) |
| `id_usuario` | int unsigned | Não | FK → usuario.id_usuario |  | FK: comprador que avaliou |
| `id_vendedor` | int unsigned | Não | FK → vendedor.id_vendedor |  | FK: vendedor avaliado |
| `nota` | tinyint unsigned | Não |  |  | Nota de 1 a 5 |
| `comentario` | varchar(300) | Sim |  |  | Comentário opcional |
| `criado_em` | datetime | Não |  | CURRENT_TIMESTAMP | Data de criação do registro |

## audit_log

Trilha de auditoria de alterações

| Coluna | Tipo | Nulo? | Chave | Padrão | Descrição |
|---|---|---|---|---|---|
| `id_log` | bigint unsigned | Não | PK, AUTO |  | Identificador do log |
| `tabela` | varchar(64) | Não |  |  | Tabela alterada |
| `operacao` | enum('INSERT','UPDATE','DELETE') | Não |  |  | Tipo da operação |
| `id_registro` | varchar(50) | Não |  |  | Chave primária do registro alterado |
| `dados_antigos` | json | Sim |  |  | Valores antes da alteração (sem senha) |
| `dados_novos` | json | Sim |  |  | Valores depois da alteração (sem senha) |
| `id_usuario_app` | int unsigned | Sim |  |  | Usuário do app que fez a alteração (variável @usuario_app) |
| `usuario_banco` | varchar(100) | Não |  |  | Usuário do MySQL que executou o comando |
| `data_hora` | datetime | Não |  | CURRENT_TIMESTAMP | Momento da alteração |

## log_acesso

Registro de acessos ao sistema

| Coluna | Tipo | Nulo? | Chave | Padrão | Descrição |
|---|---|---|---|---|---|
| `id_acesso` | bigint unsigned | Não | PK, AUTO |  | Identificador do evento |
| `id_usuario` | int unsigned | Sim | FK → usuario.id_usuario |  | FK: usuário (NULL se o e-mail não existe) |
| `evento` | enum('LOGIN_OK','LOGIN_FALHA','LOGOUT','CONSULTA_DADOS_PESSOAIS','EXPORTACAO_DADOS') | Não |  |  | Tipo do evento |
| `ip` | varchar(45) | Sim |  |  | Endereço IP de origem |
| `detalhes` | varchar(255) | Sim |  |  | Informações adicionais |
| `data_hora` | datetime | Não |  | CURRENT_TIMESTAMP | Momento do evento |

## termo_versao

Versões dos termos de uso e políticas de privacidade

| Coluna | Tipo | Nulo? | Chave | Padrão | Descrição |
|---|---|---|---|---|---|
| `id_termo` | int unsigned | Não | PK, AUTO |  | Identificador da versão do termo |
| `tipo` | enum('TERMOS_USO','POLITICA_PRIVACIDADE','MARKETING') | Não |  |  | Tipo do documento |
| `versao` | varchar(10) | Não |  |  | Número da versão (ex.: 1.0) |
| `texto` | text | Não |  |  | Texto completo da versão |
| `vigente_desde` | date | Não |  |  | Data de início da vigência |

## consentimento

Consentimentos dos titulares (LGPD art. 8)

| Coluna | Tipo | Nulo? | Chave | Padrão | Descrição |
|---|---|---|---|---|---|
| `id_consentimento` | int unsigned | Não | PK, AUTO |  | Identificador do consentimento |
| `id_usuario` | int unsigned | Não | FK → usuario.id_usuario |  | FK: titular dos dados |
| `id_termo` | int unsigned | Não | FK → termo_versao.id_termo |  | FK: versão do termo aceita |
| `finalidade` | varchar(150) | Não |  |  | Finalidade do tratamento consentido |
| `aceito` | tinyint(1) | Não |  |  | Aceitou (1) ou recusou (0) |
| `data_aceite` | datetime | Não |  | CURRENT_TIMESTAMP | Data da decisão |
| `data_revogacao` | datetime | Sim |  |  | Data em que o titular revogou o consentimento |
| `ip` | varchar(45) | Sim |  |  | IP de origem do aceite (prova do consentimento) |

## solicitacao_titular

Solicitações de direitos dos titulares (LGPD art. 18)

| Coluna | Tipo | Nulo? | Chave | Padrão | Descrição |
|---|---|---|---|---|---|
| `id_solicitacao` | int unsigned | Não | PK, AUTO |  | Identificador da solicitação |
| `id_usuario` | int unsigned | Não | FK → usuario.id_usuario |  | FK: titular que solicitou |
| `tipo` | enum('ACESSO','CORRECAO','EXCLUSAO','PORTABILIDADE','REVOGACAO_CONSENTIMENTO') | Não |  |  | Direito exercido |
| `status` | enum('ABERTA','EM_ANALISE','CONCLUIDA','NEGADA') | Não |  | ABERTA | Situação da solicitação |
| `descricao` | varchar(300) | Sim |  |  | Detalhes informados pelo titular |
| `data_solicitacao` | datetime | Não |  | CURRENT_TIMESTAMP | Data do pedido |
| `prazo_resposta` | date | Não |  |  | Prazo limite para resposta |
| `data_conclusao` | datetime | Sim |  |  | Data em que foi atendida ou negada |
| `id_admin` | int unsigned | Sim | FK → usuario.id_usuario |  | FK: administrador responsável |
| `resposta` | varchar(300) | Sim |  |  | Resposta dada ao titular |

## base_legal_tratamento

Mapa de dados pessoais, finalidades e bases legais

| Coluna | Tipo | Nulo? | Chave | Padrão | Descrição |
|---|---|---|---|---|---|
| `id_base` | int unsigned | Não | PK, AUTO |  | Identificador do registro |
| `tabela_origem` | varchar(64) | Não |  |  | Tabela onde o dado fica armazenado |
| `dado_pessoal` | varchar(100) | Não |  |  | Dado pessoal tratado |
| `finalidade` | varchar(200) | Não |  |  | Para que o dado é usado |
| `base_legal` | enum('CONSENTIMENTO','CONTRATO','OBRIGACAO_LEGAL','LEGITIMO_INTERESSE') | Não |  |  | Base legal (LGPD art. 7) |
| `prazo_retencao_meses` | smallint unsigned | Não |  |  | Tempo de guarda em meses |
