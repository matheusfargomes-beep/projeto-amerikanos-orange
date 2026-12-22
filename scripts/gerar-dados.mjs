// Gera sql/03_dados_ficticios.sql. Ninguém aqui existe: nomes sorteados, CPF com dígito errado de propósito.
// Uso: node scripts/gerar-dados.mjs
import { writeFileSync } from 'node:fs';

const HOJE = Date.UTC(2026, 11, 21);
const DIA = 86400000;

// sorteio com semente fixa: rodar de novo dá exatamente os mesmos dados
let s = 20261222;
const r = () => { s = (s + 0x6d2b79f5) | 0; let t = Math.imul(s ^ (s >>> 15), 1 | s); t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t; return ((t ^ (t >>> 14)) >>> 0) / 4294967296; };
const int = (a, b) => a + Math.floor(r() * (b - a + 1));
const um = (l) => l[int(0, l.length - 1)];
const peso = (l) => { let x = r() * l.reduce((t, i) => t + i[1], 0); for (const i of l) if ((x -= i[1]) < 0) return i[0]; return l[l.length - 1][0]; };
const normal = () => (r() + r() + r() + r() - 2) / 0.577;
const data = (ms) => new Date(ms).toISOString().slice(0, 10);
const hora = (ms) => `${data(ms)} ${String(int(8, 22)).padStart(2, '0')}:${String(int(0, 59)).padStart(2, '0')}:00`;
const q = (v) => (v === null ? 'NULL' : typeof v === 'number' ? String(v) : `'${v.replace(/'/g, "''")}'`);

const F = 'Adriana Alessandra Aline Amanda Ana Andreia Bárbara Beatriz Bianca Bruna Camila Carla Carolina Cíntia Cláudia Cristiane Daniela Débora Eliane Elisângela Fabiana Fernanda Flávia Gabriela Gisele Helena Isabela Jéssica Joana Juliana Karina Larissa Letícia Lívia Luana Luciana Márcia Mariana Marta Michele Natália Patrícia Priscila Raquel Regina Renata Rosana Sandra Simone Solange Sônia Tatiane Vanessa Vera Viviane'.split(' ');
const M = 'Adriano Alan Alexandre Anderson André Antônio Bruno Caio Carlos César Cláudio Cristiano Daniel Davi Diego Douglas Edson Eduardo Fábio Felipe Fernando Francisco Gabriel Gilberto Guilherme Gustavo Henrique Hugo Igor João Jorge José Júlio Leandro Leonardo Lucas Luiz Marcelo Márcio Marcos Mateus Maurício Murilo Nelson Otávio Paulo Pedro Rafael Renato Ricardo Roberto Rodrigo Rogério Sérgio Thiago Vinícius Wagner Wesley'.split(' ');
const S = 'Almeida Alves Andrade Araújo Azevedo Barbosa Barros Batista Borges Braga Campos Cardoso Carvalho Castro Correia Costa Cunha Dias Duarte Farias Fernandes Ferreira Fonseca Freitas Gomes Gonçalves Lima Lopes Machado Magalhães Marques Martins Medeiros Melo Mendes Miranda Monteiro Moraes Moreira Moura Nascimento Neves Nogueira Nunes Oliveira Pereira Pinto Queiroz Ramos Rezende Ribeiro Rocha Rodrigues Santana Santos Silva Siqueira Soares Souza Teixeira Vasconcelos Vieira Xavier'.split(' ');

// cidade, uf, estado, começo do CEP, peso
const CIDADES = [
  ['São Paulo', 'SP', 'São Paulo', '01', 118], ['Santo André', 'SP', 'São Paulo', '090', 41], ['São Bernardo do Campo', 'SP', 'São Paulo', '097', 36],
  ['Campinas', 'SP', 'São Paulo', '130', 27], ['Osasco', 'SP', 'São Paulo', '060', 19], ['Santos', 'SP', 'São Paulo', '110', 14], ['Ribeirão Preto', 'SP', 'São Paulo', '140', 12],
  ['Rio de Janeiro', 'RJ', 'Rio de Janeiro', '20', 58], ['Niterói', 'RJ', 'Rio de Janeiro', '240', 13], ['Belo Horizonte', 'MG', 'Minas Gerais', '30', 39],
  ['Uberlândia', 'MG', 'Minas Gerais', '384', 13], ['Vitória', 'ES', 'Espírito Santo', '290', 11], ['Curitiba', 'PR', 'Paraná', '80', 34], ['Londrina', 'PR', 'Paraná', '860', 11],
  ['Porto Alegre', 'RS', 'Rio Grande do Sul', '90', 29], ['Caxias do Sul', 'RS', 'Rio Grande do Sul', '950', 8], ['Florianópolis', 'SC', 'Santa Catarina', '880', 14], ['Joinville', 'SC', 'Santa Catarina', '892', 12],
  ['Salvador', 'BA', 'Bahia', '40', 33], ['Feira de Santana', 'BA', 'Bahia', '440', 8], ['Recife', 'PE', 'Pernambuco', '50', 27], ['Fortaleza', 'CE', 'Ceará', '60', 28],
  ['São Luís', 'MA', 'Maranhão', '650', 9], ['Natal', 'RN', 'Rio Grande do Norte', '590', 9], ['João Pessoa', 'PB', 'Paraíba', '580', 8], ['Maceió', 'AL', 'Alagoas', '570', 7],
  ['Brasília', 'DF', 'Distrito Federal', '70', 26], ['Goiânia', 'GO', 'Goiás', '74', 19], ['Cuiabá', 'MT', 'Mato Grosso', '780', 7], ['Campo Grande', 'MS', 'Mato Grosso do Sul', '790', 8],
  ['Manaus', 'AM', 'Amazonas', '690', 15], ['Belém', 'PA', 'Pará', '660', 16], ['Porto Velho', 'RO', 'Rondônia', '768', 4], ['Palmas', 'TO', 'Tocantins', '770', 4],
].map((c) => [c, c[4]]);
const RUAS = ['das Acácias', 'das Palmeiras', 'dos Ipês', 'XV de Novembro', 'Sete de Setembro', 'Tiradentes', 'Santos Dumont', 'Dom Pedro II', 'Rui Barbosa', 'Marechal Deodoro', 'José Bonifácio', 'Castro Alves', 'São João', 'Santa Luzia', 'Boa Vista', 'do Comércio', 'Primeiro de Maio', 'Machado de Assis', 'das Flores', 'Bela Vista'];
const BAIRROS = ['Centro', 'Jardim América', 'Vila Nova', 'Boa Vista', 'Santa Cruz', 'São José', 'Jardim das Flores', 'Vila Rica', 'Bela Vista', 'Santo Antônio', 'Parque Industrial', 'Alto da Colina'];

// produto, preço, procura
const PRODUTOS = [
  ['Fone Bluetooth', 129.9, 88], ['Carregador USB-C 30W', 79.9, 81], ['Air fryer 4 L', 379.9, 52], ['Garrafa térmica 1 L', 89.9, 60], ['Smartphone 128 GB', 1399, 27],
  ['Mochila para notebook', 159.9, 43], ['Smart TV 43"', 1799, 15], ['Notebook 15,6"', 2899, 11], ['Cafeteira de cápsula', 449.9, 24], ['Liquidificador', 169.9, 34],
  ['Jogo de panelas 5 peças', 329.9, 21], ['Tênis de corrida', 279.9, 37], ['Caixa de som portátil', 219.9, 33], ['Ventilador de mesa', 149.9, 38], ['Jogo de cama queen', 189.9, 29],
  ['Aspirador vertical', 299.9, 18], ['Cadeira de escritório', 649.9, 14], ['Teclado sem fio', 119.9, 31], ['Micro-ondas 20 L', 599.9, 13], ['Kit ferramentas 46 peças', 139.9, 19],
].map((p) => [p, p[2]]);

const clientes = [], enderecos = [], pedidos = [], itens = [];
const cpfs = new Set();
const regiaoN = new Set(['AM', 'PA', 'RO', 'TO']);

for (let id = 1; id <= 700; id++) {
  const genero = peso([['Feminino', 52], ['Masculino', 43], ['Outro', 2], ['Prefiro não informar', 3]]);
  const nome = `${genero === 'Feminino' ? um(F) : genero === 'Masculino' ? um(M) : um(r() < .5 ? F : M)} ${um(S)} ${um(S)}`;
  const idade = Math.min(84, Math.max(18, Math.round(39 + normal() * 14 + (r() < .12 ? 14 : 0))));
  let base; do base = String(int(100000000, 999999999)); while (cpfs.has(base)); cpfs.add(base);
  const dv = (d) => { const t = [...d].reduce((a, n, i) => a + n * (d.length + 1 - i), 0) * 10 % 11; return t === 10 ? 0 : t; };
  const d1 = (dv(base) + 1) % 10; // dígito verificador errado: o CPF passa no tamanho, mas não pertence a ninguém
  const c = base + d1 + int(0, 9);
  const dominio = peso([['gmail.com', 61], ['exemplo.com.br', 27], ['exemplo.com', 12]]);
  clientes.push([id, nome, `cliente${String(id).padStart(4, '0')}.ficticio@${dominio}`, `(00) 90000-${String(id).padStart(4, '0')}`, `00.${String(id).padStart(6, '0').replace(/(...)(...)/, '$1.$2')}-X`,
    `${c.slice(0, 3)}.${c.slice(3, 6)}.${c.slice(6, 9)}-${c.slice(9)}`, genero, data(HOJE - (idade * 365.25 + int(5, 355)) * DIA)]);
}

const extras = new Map();
for (let i = 0; i < 550; i++) { const id = int(1, 700); extras.set(id, (extras.get(id) || 0) + 1); }
const casa = [];
for (const [id] of clientes) {
  const cid = peso(CIDADES); casa[id] = cid;
  // no Norte o cadastro fica mais tempo parado
  const parado = Math.round((r() ** (regiaoN.has(cid[1]) ? 1.1 : 1.9)) * 640);
  for (let k = 0; k <= (extras.get(id) || 0); k++) {
    const c = k && r() < .3 ? peso(CIDADES) : cid;
    const upd = HOJE - (parado + (k ? int(0, 200) : 0)) * DIA;
    const cri = upd - int(0, 500) * DIA;
    const cep = (c[3] + String(int(0, 99999999)).padStart(8, '0')).slice(0, 8);
    enderecos.push([enderecos.length + 1, id, `${cep.slice(0, 5)}-${cep.slice(5)}`, peso([['Rua', 70], ['Avenida', 20], ['Travessa', 6], ['Praça', 4]]),
      k ? um(['Comercial', 'Entrega', 'Cobrança']) : 'Residencial', um(RUAS), String(int(8, 2400)), r() < .3 ? `Apto ${int(1, 18)}${int(1, 4)}` : null, null, um(BAIRROS), c[0], c[2], c[1], hora(cri), hora(upd)]);
  }
}

// procura por mês: Black Friday e Natal puxam; janeiro e fevereiro caem
const MES = [.72, .7, .86, .84, 1.12, .93, .9, 1.04, .91, 1, 1.78, 1.52];
const ativo = clientes.map(([id]) => [id, r() ** 2.2 + .03]);
for (let d = Date.UTC(2025, 0, 1); d <= HOJE; d += DIA) {
  const x = new Date(d), ano = x.getUTCFullYear() === 2026 ? 1.19 : 1;
  const sexta = x.getUTCMonth() === 10 && x.getUTCDay() === 5 && x.getUTCDate() > 22 ? 4 : 1;
  const n = Math.max(0, Math.round(3.4 * MES[x.getUTCMonth()] * ano * sexta * (.55 + r() * .9)));
  for (let i = 0; i < n; i++) {
    const idade = (HOJE - d) / DIA, id = pedidos.length + 1;
    const status = r() < .068 ? 5 : idade < 2 ? peso([[1, 45], [2, 55]]) : idade < 5 ? peso([[1, 12], [2, 48], [3, 40]]) : idade < 14 ? peso([[2, 6], [3, 44], [4, 50]]) : 4;
    pedidos.push([id, peso(ativo), status, hora(d)]);
    const vistos = new Set();
    for (let k = peso([[1, 61], [2, 26], [3, 13]]); k > 0; k--) {
      const p = peso(PRODUTOS); if (vistos.has(p)) continue; vistos.add(p);
      const qtd = p[1] < 200 ? peso([[1, 80], [2, 16], [3, 4]]) : 1;
      const preco = Math.round(p[1] * (x.getUTCFullYear() === 2025 ? .95 : 1) * (sexta > 1 ? .8 : 1) * 100) / 100;
      itens.push([itens.length + 1, id, p[0], qtd, preco, Math.round(preco * qtd * 100) / 100]);
    }
  }
}

const insert = (t, col, linhas) => { let o = ''; for (let i = 0; i < linhas.length; i += 250) o += `INSERT INTO ${t} (${col}) VALUES\n${linhas.slice(i, i + 250).map((l) => `(${l.map(q).join(',')})`).join(',\n')};\n\n`; return o; };
const sql = `-- DADOS FICTÍCIOS, gerados por scripts/gerar-dados.mjs. Nenhuma pessoa, CPF, e-mail ou telefone é real.
-- Quantidades iguais às do banco do grupo na disciplina: 700 clientes e 1.250 endereços. Pedidos foram ampliados para o painel.
USE orange;
SET NAMES utf8mb4;

INSERT INTO itens_status_pedido VALUES (1,'Aguardando pagamento'),(2,'Pago'),(3,'Enviado'),(4,'Entregue'),(5,'Cancelado');
INSERT INTO tipos_endereco (descricao_tipo_endereco) VALUES ('Residencial'),('Comercial'),('Cobrança'),('Entrega');
INSERT INTO tipos_generos (descricao_genero) VALUES ('Feminino'),('Masculino'),('Outro'),('Prefiro não informar');

` + insert('clientes', 'id_cliente,nome_completo_cliente,email_cliente,telefone_cliente,rg_cliente,cpf_cliente,genero_cliente,dt_nasc_cliente', clientes)
  + insert('enderecos', 'id_endereco,id_cliente,cep,tipo_logradouro,tipo_endereco,nome_logradouro,numero_logradouro,complemento_logradouro,ponto_referencia,bairro,cidade,estado,uf,created_at,updated_at', enderecos)
  + insert('pedidos', 'id_pedido,id_cliente,id_status_pedido,data_pedido', pedidos)
  + insert('itens_pedido', 'id_item_pedido,id_pedido,descricao_item,quantidade,preco_unitario,preco_total', itens);
writeFileSync(new URL('../sql/03_dados_ficticios.sql', import.meta.url), sql);
console.log({ clientes: clientes.length, enderecos: enderecos.length, pedidos: pedidos.length, itens: itens.length });
