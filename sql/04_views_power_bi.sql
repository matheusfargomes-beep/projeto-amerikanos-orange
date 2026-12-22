-- Views que alimentam o Power BI. Feitas depois da entrega da disciplina, para o painel.
-- CPF, RG, e-mail e telefone não saem daqui: o painel não precisa deles.
USE orange;

-- Um cliente por linha, com o endereço principal (residencial primeiro, depois o mais recente).
-- É o mesmo critério da vw_municipio_clientes_50, agora para todos os clientes.
CREATE OR REPLACE VIEW vw_bi_clientes AS
WITH endereco_principal AS (
  SELECT id_cliente, cidade, uf,
         ROW_NUMBER() OVER (
           PARTITION BY id_cliente
           ORDER BY CASE WHEN tipo_endereco = 'Residencial' THEN 1 ELSE 2 END, created_at DESC, id_endereco DESC
         ) AS rn
  FROM enderecos
),
ultima AS (
  SELECT id_cliente, MAX(updated_at) AS ultima_atualizacao, COUNT(*) AS qtd_enderecos
  FROM enderecos
  GROUP BY id_cliente
)
SELECT
  c.id_cliente,
  c.nome_completo_cliente AS nome,
  c.genero_cliente        AS genero,
  TIMESTAMPDIFF(YEAR, c.dt_nasc_cliente, CURDATE()) AS idade,
  IF(LOWER(c.email_cliente) LIKE '%@gmail.com', 1, 0) AS usa_gmail,
  p.cidade,
  p.uf,
  CASE
    WHEN p.uf IN ('AC','AP','AM','PA','RO','RR','TO') THEN 'Norte'
    WHEN p.uf IN ('AL','BA','CE','MA','PB','PE','PI','RN','SE') THEN 'Nordeste'
    WHEN p.uf IN ('DF','GO','MT','MS') THEN 'Centro-Oeste'
    WHEN p.uf IN ('ES','MG','RJ','SP') THEN 'Sudeste'
    WHEN p.uf IN ('PR','RS','SC') THEN 'Sul'
    ELSE 'Sem endereço'
  END AS regiao,
  COALESCE(u.qtd_enderecos, 0) AS qtd_enderecos,
  DATE(u.ultima_atualizacao)   AS ultima_atualizacao,
  TIMESTAMPDIFF(MONTH, u.ultima_atualizacao, NOW()) AS meses_sem_atualizar,
  CASE
    WHEN u.ultima_atualizacao IS NULL THEN 'Crítico'
    WHEN TIMESTAMPDIFF(MONTH, u.ultima_atualizacao, NOW()) > 6 THEN 'Crítico'
    ELSE 'Normal'
  END AS situacao_cadastro
FROM clientes c
LEFT JOIN endereco_principal p ON p.id_cliente = c.id_cliente AND p.rn = 1
LEFT JOIN ultima u ON u.id_cliente = c.id_cliente;

CREATE OR REPLACE VIEW vw_bi_pedidos AS
SELECT p.id_pedido, p.id_cliente, DATE(p.data_pedido) AS data_pedido, s.nome_status AS status
FROM pedidos p
JOIN itens_status_pedido s ON s.id_status_pedido = p.id_status_pedido;

CREATE OR REPLACE VIEW vw_bi_itens AS
SELECT id_item_pedido, id_pedido, descricao_item AS produto, quantidade, preco_unitario, preco_total
FROM itens_pedido;
