# PartsLink – Banco de Dados (projeto acadêmico)

Trabalho final de Banco de Dados. Sistema desktop que conecta compradores e vendedores de autopeças.
**Projeto acadêmico com dados totalmente fictícios.** MySQL 8 (testado em 8.0).

## Como executar

Os arquivos `01` a `06` **não** criam banco nem usam `USE`: eles rodam no banco (schema) que estiver selecionado.
Rode **cada arquivo inteiro**, na ordem. Os que têm procedures/triggers usam `DELIMITER`, então não rode por trechos soltos.

**Opção 1 – criar um banco novo (precisa de permissão para criar bancos):**
```bash
mysql -u root -p < sql/00_criar_banco_opcional.sql
mysql -u root -p partslink < sql/01_nucleo_usuarios.sql
mysql -u root -p partslink < sql/02_pecas_ofertas.sql
mysql -u root -p partslink < sql/03_cotacoes_pedidos.sql
mysql -u root -p partslink < sql/04a_auditoria_tabelas.sql
mysql -u root -p partslink < sql/04b_auditoria_procedures.sql
mysql -u root -p partslink < sql/05_lgpd.sql
mysql -u root -p partslink < sql/06_indices_views_consultas.sql
```

**Opção 2 – usar um banco que você já tem (ex.: servidor da faculdade):** selecione o banco no MySQL Workbench
(duplo clique no schema) e execute os arquivos `01` a `06` na ordem, pulando o `00`.

## Conteúdo

| Arquivo | O que faz | Observação |
|---|---|---|
| `sql/00_criar_banco_opcional.sql` | Cria o banco `partslink` | Opcional |
| `sql/01_nucleo_usuarios.sql` | perfis, usuários, endereços | |
| `sql/02_pecas_ofertas.sql` | veículos, peças, vendedores, ofertas | |
| `sql/03_cotacoes_pedidos.sql` | cotações, pedidos, pagamentos, avaliações | |
| `sql/04a_auditoria_tabelas.sql` | tabelas `audit_log` e `log_acesso` | |
| `sql/04b_auditoria_procedures.sql` | auditoria por procedures | Funciona sem privilégios especiais |
| `sql/04c_auditoria_triggers_opcional.sql` | auditoria automática por triggers | Opcional: exige SUPER se o log binário estiver ligado. Use **04b ou 04c**, não os dois |
| `sql/05_lgpd.sql` | consentimentos, direitos do titular, bases legais, anonimização | Perfis de acesso (`CREATE ROLE`/`GRANT`) estão comentados: exigem administrador |
| `sql/06_indices_views_consultas.sql` | índices, views e consultas de exemplo | |

Documentação: [`docs/DER.md`](docs/DER.md) · [`docs/DICIONARIO_DADOS.md`](docs/DICIONARIO_DADOS.md)

Resultado esperado: 22 tabelas, 4 views e 5 procedures (com o 04b).

## Auditoria e LGPD (resumo)

- **Auditoria:** `audit_log` (quem, o quê, quando, valor antigo e novo), `log_acesso`, colunas `criado_em/atualizado_em`,
  exclusão lógica (`deletado_em`). O histórico é gravado por procedures (04b) ou por triggers (04c).
- **LGPD:** consentimento por finalidade e versão do termo, solicitações do titular com prazo, mapa de bases legais,
  anonimização (`CALL anonimizar_usuario(id)`), CPF criptografado, senha em hash. Perfis de acesso com privilégio mínimo
  estão no final do `05_lgpd.sql` (comentados).

## Protótipo (Figma)

- Link do protótipo: COLE AQUI O LINK DO FIGMA
- Arquivo do Figma (`.fig`) e imagens das telas: pasta [`figma/`](figma/)
- Ponto de partida do fluxo: `01_Login`.

O protótipo é navegável (modo Present) e tem três perfis de acesso:

| Perfil | Como entrar | O que enxerga |
|---|---|---|
| Comprador | Seletor "Comprador" na tela de login | Busca de peças, veículos, cotações, carrinho e pedidos, perfil e privacidade (LGPD) |
| Vendedor | Seletor "Vendedor" na tela de login | Peças e estoque, cotações recebidas, pedidos recebidos |
| Administrador | Seletor "Administrador" na tela de login | Auditoria, acessos, solicitações LGPD e aprovação de vendedores |

- A tela de login e a de cadastro têm o seletor de perfil. O cadastro de vendedor fica pendente até a aprovação do administrador.
- Cada perfil volta ao seu próprio login ao clicar em **Sair**.

## Integrante

- SEU NOME COMPLETO – @SEU-USUARIO-GITHUB
