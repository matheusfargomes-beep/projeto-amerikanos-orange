-- Projeto Amerikanos | Grupo Orange
-- Tabelas do e-commerce: clientes, endereços e pedidos.
-- Trabalho do grupo na disciplina de Programação e Desenvolvimento em Banco de Dados (2026.02).

CREATE DATABASE IF NOT EXISTS orange DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE orange;

CREATE TABLE clientes (
  id_cliente            INT NOT NULL AUTO_INCREMENT,
  nome_completo_cliente VARCHAR(200) NOT NULL,
  email_cliente         VARCHAR(100) NOT NULL,
  telefone_cliente      VARCHAR(20)  NOT NULL,
  rg_cliente            VARCHAR(20)  NOT NULL,
  cpf_cliente           VARCHAR(14)  NOT NULL,
  genero_cliente        ENUM('Masculino','Feminino','Outro','Prefiro não informar') DEFAULT NULL,
  dt_nasc_cliente       DATE NOT NULL,
  PRIMARY KEY (id_cliente),
  UNIQUE KEY cpf_cliente (cpf_cliente),
  KEY idx_email (email_cliente),
  KEY idx_cpf (cpf_cliente),
  KEY idx_nome (nome_completo_cliente),
  CONSTRAINT check_cpf_valido   CHECK (LENGTH(REPLACE(REPLACE(cpf_cliente, '.', ''), '-', '')) = 11),
  CONSTRAINT check_email_valido CHECK (email_cliente LIKE '%_@__%.__%')
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE enderecos (
  id_endereco            INT NOT NULL AUTO_INCREMENT,
  id_cliente             INT NOT NULL,
  cep                    VARCHAR(9)   NOT NULL,
  tipo_logradouro        VARCHAR(50)  NOT NULL COMMENT 'Ex: Rua, Avenida, Praça, Travessa',
  tipo_endereco          VARCHAR(30)  NOT NULL COMMENT 'Ex: Residencial, Comercial, Cobrança, Entrega',
  nome_logradouro        VARCHAR(200) NOT NULL,
  numero_logradouro      VARCHAR(20)  NOT NULL,
  complemento_logradouro VARCHAR(100) DEFAULT NULL,
  ponto_referencia       VARCHAR(200) DEFAULT NULL,
  bairro                 VARCHAR(100) NOT NULL,
  cidade                 VARCHAR(100) NOT NULL,
  estado                 VARCHAR(50)  NOT NULL,
  uf                     CHAR(2)      NOT NULL,
  created_at             TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at             TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_endereco),
  KEY idx_cliente (id_cliente),
  KEY idx_cep (cep),
  KEY idx_cidade (cidade),
  KEY idx_uf (uf),
  CONSTRAINT fk_enderecos_clientes FOREIGN KEY (id_cliente) REFERENCES clientes (id_cliente)
    ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT check_cep_valido CHECK (LENGTH(REPLACE(cep, '-', '')) = 8),
  CONSTRAINT check_uf_valida  CHECK (uf IN ('AC','AL','AP','AM','BA','CE','DF','ES','GO','MA','MT','MS','MG','PA',
                                            'PB','PR','PE','PI','RJ','RN','RS','RO','RR','SC','SP','SE','TO'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE itens_status_pedido (
  id_status_pedido INT NOT NULL AUTO_INCREMENT,
  nome_status      VARCHAR(50) NOT NULL,
  PRIMARY KEY (id_status_pedido),
  UNIQUE KEY nome_status (nome_status)
) ENGINE=InnoDB;

CREATE TABLE pedidos (
  id_pedido        INT NOT NULL AUTO_INCREMENT,
  id_cliente       INT NOT NULL,
  id_status_pedido INT NOT NULL,
  data_pedido      DATETIME DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id_pedido),
  KEY fk_pedidos_cliente (id_cliente),
  KEY fk_pedidos_status (id_status_pedido),
  CONSTRAINT fk_pedidos_cliente FOREIGN KEY (id_cliente) REFERENCES clientes (id_cliente) ON DELETE CASCADE,
  CONSTRAINT fk_pedidos_status  FOREIGN KEY (id_status_pedido) REFERENCES itens_status_pedido (id_status_pedido)
) ENGINE=InnoDB;

CREATE TABLE itens_pedido (
  id_item_pedido INT NOT NULL AUTO_INCREMENT,
  id_pedido      INT NOT NULL,
  descricao_item VARCHAR(255) NOT NULL,
  quantidade     INT NOT NULL DEFAULT 1,
  preco_unitario DECIMAL(10,2) NOT NULL,
  preco_total    DECIMAL(10,2) NOT NULL,
  PRIMARY KEY (id_item_pedido),
  KEY fk_itens_pedido (id_pedido),
  CONSTRAINT fk_itens_pedido FOREIGN KEY (id_pedido) REFERENCES pedidos (id_pedido) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE tipos_endereco (
  id_tipo_endereco        INT NOT NULL AUTO_INCREMENT,
  descricao_tipo_endereco VARCHAR(50) NOT NULL,
  PRIMARY KEY (id_tipo_endereco),
  UNIQUE KEY uk_tipo_endereco (descricao_tipo_endereco)
) ENGINE=InnoDB;

CREATE TABLE tipos_generos (
  id_genero        INT NOT NULL AUTO_INCREMENT,
  descricao_genero VARCHAR(50) NOT NULL,
  PRIMARY KEY (id_genero),
  UNIQUE KEY uk_genero (descricao_genero)
) ENGINE=InnoDB;
