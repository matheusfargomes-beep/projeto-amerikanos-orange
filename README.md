# Amerikanos: banco de dados de um e-commerce

Trabalho do grupo Orange na disciplina de Programação e Desenvolvimento em Banco de Dados (2º semestre de 2026). A Amerikanos é uma loja virtual fictícia. O grupo fez o banco em MySQL: clientes, endereços e pedidos. Depois da disciplina, o banco ganhou dados de teste e um painel em Power BI.

![Página de vendas do painel](imagens/1-vendas.png)

Todos os dados são fictícios. Os nomes foram sorteados e os CPFs têm um dígito errado de propósito.

## A regra dos 6 meses

Em loja virtual, endereço velho no cadastro é pedido que volta. A regra do projeto: passou de 6 meses sem atualizar o endereço, o cadastro é crítico.

Ela está em uma função, que responde sobre um cliente, e em uma procedure, que lista todos:

```sql
SELECT fn_verificar_criticidade_cliente_1811(1);
CALL sp_verificar_atualizacao_cadastral();
```

No painel, a mesma regra mostra quantos cadastros estão críticos e por quem começar a ligar.

![Página de cadastro do painel](imagens/3-cadastro.png)

## Quem são os clientes

Idade, gênero e região, com cada pessoa contada uma vez só.

![Página de clientes do painel](imagens/2-clientes.png)

## O banco

![Tabelas e ligações](imagens/modelo-do-banco.png)

São 7 tabelas. O próprio banco recusa CPF que não tenha 11 dígitos, CPF repetido e e-mail, CEP ou UF fora do formato esperado.

As 6 views respondem perguntas sobre os clientes:

| Pergunta | View |
|---|---|
| Quantos clientes de cada gênero? | `vw_qtd_clientes_genero` |
| Quantos têm menos de 21 anos? | `vw_quantidade_cliente_menos21` |
| Quantos usam Gmail? | `vw_qntd_cliente_gmail` |
| Qual a idade média por gênero e região? | `vw_media_idade_por_genero_regiao` |
| Quantos clientes por gênero, idade e região? | `vw_volumetria_cliente_regiao` |
| Qual cidade tem mais clientes acima de 50 anos? | `vw_municipio_clientes_50` |

## Um erro que os dados de teste mostraram

Com 700 clientes cadastrados, a view `vw_volumetria_cliente_regiao` somava 1.250. Ela junta cliente com endereço, e quem tem dois endereços aparece duas vezes. A view de idade média tem o mesmo problema.

As views do grupo ficaram como foram entregues. O painel usa outras três, em `sql/04_views_power_bi.sql`, que escolhem um endereço por pessoa: o residencial ou, se não houver, o mais recente.

## O que mudaria no banco

- `tipos_endereco` e `tipos_generos` existem, mas nenhuma tabela aponta para elas. Faltou a chave estrangeira.
- `preco_total` está gravado em cada item, mas é só quantidade vezes preço unitário. Uma coluna calculada evitaria valor errado.
- O CPF só é conferido pelo tamanho. Falta calcular os dígitos verificadores.

## Como rodar

No MySQL 8.0, rode os arquivos da pasta `sql` em ordem, de `01` a `04`. O primeiro cria o banco `orange`.

Para ver o painel, abra `power-bi/Amerikanos-Orange.pbix` no Power BI Desktop. Os dados já estão dentro do arquivo. Para atualizar a partir dos CSVs, copie a pasta `dados` para `C:\amerikanos\dados\` ou mude o parâmetro `PastaDados` para o caminho dela, com a barra no final. Quem não tem o Power BI pode abrir o PDF da mesma pasta.

## Quem fez o quê

Tabelas, views, função e procedure são do grupo Orange. Os dados fictícios, as três views de leitura e o painel vieram depois, com ajuda de IA.
