-- Projeto Amerikanos | Grupo Orange
-- 6 views, 1 função e 1 procedure feitas pelo grupo.
USE orange;

-- Quantos clientes de cada gênero?
CREATE VIEW vw_qtd_clientes_genero AS
SELECT genero_cliente, COUNT(*) AS qtd_clientes
FROM clientes
GROUP BY genero_cliente;

-- Quantos clientes têm menos de 21 anos?
CREATE VIEW vw_quantidade_cliente_menos21 AS
SELECT COUNT(*) AS qtd_clientes_menos_21
FROM clientes
WHERE TIMESTAMPDIFF(YEAR, dt_nasc_cliente, CURDATE()) < 21;

-- Quantos clientes usam Gmail?
CREATE VIEW vw_qntd_cliente_gmail AS
SELECT COUNT(*) AS qtd_clientes_gmail
FROM clientes
WHERE LOWER(email_cliente) LIKE '%@gmail.com';

-- Média de idade por gênero e região
CREATE VIEW vw_media_idade_por_genero_regiao AS
SELECT
  C.genero_cliente,
  CONCAT(ROUND(AVG(TIMESTAMPDIFF(YEAR, C.dt_nasc_cliente, CURDATE())), 1), ' anos') AS media_idade,
  CASE
    WHEN E.uf IN ('AC','AP','AM','PA','RO','RR','TO') THEN 'Norte'
    WHEN E.uf IN ('AL','BA','CE','MA','PB','PE','PI','RN','SE') THEN 'Nordeste'
    WHEN E.uf IN ('DF','GO','MT','MS') THEN 'Centro-Oeste'
    WHEN E.uf IN ('ES','MG','RJ','SP') THEN 'Sudeste'
    WHEN E.uf IN ('PR','RS','SC') THEN 'Sul'
    ELSE 'Outras / Desconhecido'
  END AS Regiao_Geografica
FROM clientes C
JOIN enderecos E ON E.id_cliente = C.id_cliente
GROUP BY C.genero_cliente, Regiao_Geografica
ORDER BY Regiao_Geografica, C.genero_cliente;

-- Volume de clientes por gênero, idade e região
CREATE VIEW vw_volumetria_cliente_regiao AS
SELECT
  C.genero_cliente,
  TIMESTAMPDIFF(YEAR, C.dt_nasc_cliente, CURDATE()) AS idade,
  CASE
    WHEN E.uf IN ('AC','AP','AM','PA','RO','RR','TO') THEN 'Norte'
    WHEN E.uf IN ('AL','BA','CE','MA','PB','PE','PI','RN','SE') THEN 'Nordeste'
    WHEN E.uf IN ('DF','GO','MT','MS') THEN 'Centro-Oeste'
    WHEN E.uf IN ('ES','MG','RJ','SP') THEN 'Sudeste'
    WHEN E.uf IN ('PR','RS','SC') THEN 'Sul'
    ELSE 'Outras / Desconhecido'
  END AS Regiao_Geografica,
  COUNT(*) AS qtd_clientes
FROM clientes C
JOIN enderecos E ON E.id_cliente = C.id_cliente
GROUP BY C.genero_cliente, idade, Regiao_Geografica
ORDER BY Regiao_Geografica, C.genero_cliente, idade;

-- Qual município tem mais clientes acima de 50 anos?
-- Cada cliente conta uma vez só: vale o endereço residencial (ou o mais recente).
CREATE VIEW vw_municipio_clientes_50 AS
WITH cliente_idade AS (
  SELECT id_cliente, TIMESTAMPDIFF(YEAR, dt_nasc_cliente, CURDATE()) AS idade
  FROM clientes
  WHERE TIMESTAMPDIFF(YEAR, dt_nasc_cliente, CURDATE()) > 50
),
endereco_prioritario AS (
  SELECT ci.id_cliente, e.cidade, e.uf,
         ROW_NUMBER() OVER (
           PARTITION BY ci.id_cliente
           ORDER BY CASE WHEN e.tipo_endereco = 'Residencial' THEN 1 ELSE 2 END, e.created_at DESC
         ) AS rn
  FROM cliente_idade ci
  JOIN enderecos e ON ci.id_cliente = e.id_cliente
)
SELECT ep.cidade AS Municipio, ep.uf AS UF, COUNT(ep.id_cliente) AS Qtd_Clientes_Acima_50_Anos
FROM endereco_prioritario ep
WHERE ep.rn = 1
GROUP BY ep.cidade, ep.uf
ORDER BY Qtd_Clientes_Acima_50_Anos DESC
LIMIT 1;

DELIMITER ;;

-- Situação do cadastro de UM cliente. Mais de 6 meses sem atualizar o endereço = CRÍTICO.
CREATE FUNCTION fn_verificar_criticidade_cliente_1811(p_id_cliente INT)
RETURNS VARCHAR(50) CHARSET utf8mb4
READS SQL DATA
DETERMINISTIC
BEGIN
  DECLARE v_ultima_atualizacao TIMESTAMP;
  DECLARE v_meses INT;
  DECLARE v_resultado VARCHAR(50);

  SELECT MAX(updated_at) INTO v_ultima_atualizacao
  FROM enderecos
  WHERE id_cliente = p_id_cliente;

  IF v_ultima_atualizacao IS NULL THEN
    SET v_resultado = 'CRÍTICO (Sem Endereço)';
  ELSE
    SET v_meses = TIMESTAMPDIFF(MONTH, v_ultima_atualizacao, NOW());
    IF v_meses > 6 THEN
      SET v_resultado = CONCAT('CRÍTICO (', v_meses, ' meses)');
    ELSE
      SET v_resultado = CONCAT('NORMAL (', v_meses, ' meses)');
    END IF;
  END IF;

  RETURN v_resultado;
END ;;

-- A mesma regra, para a base inteira: uma linha por cliente.
CREATE PROCEDURE sp_verificar_atualizacao_cadastral()
BEGIN
  SELECT
    c.id_cliente,
    c.nome_completo_cliente,
    c.email_cliente,
    MAX(e.updated_at) AS ultima_atualizacao_endereco,
    COALESCE(TIMESTAMPDIFF(MONTH, MAX(e.updated_at), NOW()), 0) AS meses_sem_atualizar,
    CASE
      WHEN MAX(e.updated_at) IS NULL THEN 'CRÍTICO (Sem Endereço)'
      WHEN TIMESTAMPDIFF(MONTH, MAX(e.updated_at), NOW()) > 6 THEN 'CRÍTICO'
      ELSE 'NORMAL'
    END AS flag_criticidade
  FROM clientes c
  LEFT JOIN enderecos e ON c.id_cliente = e.id_cliente
  GROUP BY c.id_cliente, c.nome_completo_cliente, c.email_cliente;
END ;;

DELIMITER ;
