USE db_techmart;

INSERT INTO regioes (id_regiao, nome) VALUES 
(1, 'Sudeste'),
(2, 'Sul'), 
(3, 'Nordeste');

INSERT INTO filiais (id_filial, nome, cidade, id_regiao) VALUES 
(10, 'TechMart SP Paulista', 'São Paulo', 1),
(20, 'TechMart RJ Copacabana', 'Rio de Janeiro', 1),
(30, 'TechMart PR Curitiba', 'Curitiba', 2),
(40, 'TechMart PE Recife', 'Recife', 3);

INSERT INTO departamentos (id_departamento, nome) VALUES 
(1, 'TI & Inovação'),
(2, 'Comercial & Vendas'),
(3, 'Recursos Humanos'),
(4, 'Logística & Suprimentos');

INSERT INTO colaboradores (matricula, nome, email, cargo, salario, id_filial, id_departamento, id_supervisor) VALUES 
(1, 'Fernando Silva', 'fernando@techmart.com', 'Diretor Geral', 12000.00, 10, 2, NULL),
(2, 'Roberto Costa', 'roberto@techmart.com', 'Líder de TI', 8500.00, 10, 1, 1),
(3, 'Mariana Souza', 'mariana@techmart.com', 'Analista de Sistemas', 5800.00, 10, 1, 2),
(4, 'Lucas Oliveira', 'lucas@techmart.com', 'Executivo de Vendas', 4200.00, 10, 2, 1),
(5, 'Camilla Rocha', 'camilla@techmart.com', 'Gerente Regional', 9000.00, 20, 2, 1),
(6, 'Gabriel Santos', 'gabriel@techmart.com', 'Vendedor Pleno', 3400.00, 20, 2, 5),
(7, 'Patricia Melo', 'patricia@techmart.com', 'Analista de RH', 4600.00, 30, 3, 5),
(8, 'Diego Ferreira', 'diego@techmart.com', 'Trainee Corporativo', 2100.00, 40, NULL, 3);

INSERT INTO clientes (id_cliente, nome, documento, tipo_pessoa, cidade) VALUES 
(101, 'Alpha Tech Solutions SA', '11.222.333/0001-01', 'PJ', 'São Paulo'),
(102, 'Ana Beatriz Nogueira', '123.456.789-00', 'PF', 'São Paulo'),
(103, 'Carlos Eduardo Lopes', '234.567.890-11', 'PF', 'Rio de Janeiro'),
(104, 'SulVarejo Comércio LTDA', '44.555.666/0001-99', 'PJ', 'Curitiba'),
(105, 'Fernanda Vasconcelos', '345.678.901-22', 'PF', 'Belo Horizonte'),
(106, 'Nordeste Digital ME', '77.888.999/0001-55', 'PJ', 'Recife');

INSERT INTO categorias (id_categoria, nome) VALUES
(1, 'Hardware & Notebooks'),
(2, 'Periféricos & Acessórios'),
(3, 'Redes & Servidores'),
(4, 'Mobiliário Corporativo');

SELECT * FROM categorias;

INSERT INTO produtos (id_categoria, id_produto, nome, preco, estoque) VALUES 
(1, 1001, 'Notebook Pro Workstation', 6000.00, 20),
(1, 1002, 'SSD NVMe 1TB Ultra', 500.00, 40),
(2, 1003, 'Mouse Vertical Ergonômico', 200.00, 60),
(2, 1004, 'Teclado Mecânico RGB', 400.00, 30),
(3, 1005, 'Switch Gigabit 24 Portas', 1500.00, 12),
(3, 1006, 'Roteador Wi-Fi 6 Mesh', 800.00, 25);

INSERT INTO pedidos (id_pedido, data_compra, id_filial, matricula, id_cliente, valor_total) VALUES
(5001, '2026-10-01 00:00:00', 10, 4, 101, 13000.00),
(5002, '2026-10-03 00:00:00', 10, 4, 102, 600.00),
(5003, '2026-10-05 00:00:00', 20, 6, 103, 3000.00),
(5004, '2026-10-10 00:00:00', 30, 7, 104, 1600.00),
(5005, '2026-10-12 00:00:00', 10, 4, 101, 1500.00),
(5006, '2026-10-15 00:00:00', 20, 6, NULL, 400.00);

INSERT INTO itens_pedido (id_pedido, id_produto, quantidade, preco_unitario) VALUES
(5001, 1001, 2, 6000.00),
(5001, 1002, 2, 500.00),
(5002, 1003, 1, 200.00),
(5002, 1004, 1, 400.00),
(5003, 1005, 2, 1500.00),
(5004, 1006, 2, 800.00),
(5005, 1002, 3, 500.00);

SELECT 
    f.nome AS Filial,
    COUNT(p.id_pedido) AS Total_Pedidos,
    SUM(p.valor_total) AS Faturamento_Total,
    ROUND(AVG(p.valor_total), 2) AS Ticket_Medio
FROM filiais f
INNER JOIN pedidos p ON f.id_filial = p.id_filial
GROUP BY f.id_filial, f.nome
ORDER BY Faturamento_Total DESC;

SELECT 
    c.nome AS Categoria,
    COUNT(pr.id_produto) AS Qtd_Produtos_Diferentes,
    SUM(pr.preco * pr.estoque) AS Valor_Total_Estoque
FROM categorias c
INNER JOIN produtos pr ON c.id_categoria = pr.id_categoria
GROUP BY c.id_categoria, c.nome
HAVING SUM(pr.preco * pr.estoque) > 25000.00;

SELECT 
    p.id_pedido AS Numero_Pedido,
    p.data_compra AS Data_Pedido,
    cl.nome AS Cliente,
    cl.tipo_pessoa AS Tipo,
    f.nome AS Filial,
    co.nome AS Vendedor,
    p.valor_total AS Valor_Total
FROM pedidos p
INNER JOIN clientes cl ON p.id_cliente = cl.id_cliente
INNER JOIN filiais f ON p.id_filial = f.id_filial
INNER JOIN colaboradores co ON p.matricula = co.matricula;

-- 4. Custo de Folha por Departamento
SELECT 
    d.nome AS Departamento,
    COUNT(co.matricula) AS Qtd_Funcionarios,
    COALESCE(SUM(co.salario), 0.00) AS Custo_Total_Folha
FROM departamentos d
LEFT JOIN colaboradores co ON d.id_departamento = co.id_departamento
GROUP BY d.id_departamento, d.nome;

SELECT 
    c.nome AS Categoria,
    pr.nome AS Produto,
    pr.preco AS Preco
FROM produtos pr
RIGHT JOIN categorias c ON pr.id_categoria = c.id_categoria
ORDER BY c.id_categoria, pr.nome;

SELECT
    c.nome AS colaborador,
    c.cargo,
    c.salario,
    s.nome AS supervisor,
    s.cargo AS cargo_supervisor
FROM colaboradores c
LEFT JOIN colaboradores s ON c.id_supervisor = s.matricula
ORDER BY c.matricula;

SELECT 
    c.nome AS colaborador,
    c.cargo,
    c.salario,
    f.nome AS filial
FROM colaboradores c
INNER JOIN filiais f ON c.id_filial = f.id_filial
WHERE c.salario > (SELECT AVG(salario) FROM colaboradores)
ORDER BY c.salario DESC;

SELECT 
    c.id_cliente,
    c.nome, 
    c.cidade
FROM clientes c
WHERE EXISTS (
    SELECT 1
    FROM pedidos p
    WHERE p.id_cliente = c.id_cliente
)
ORDER BY c.id_cliente;

SELECT 
    c.id_cliente,
    c.nome,
    c.cidade
FROM clientes c 
WHERE NOT EXISTS (
    SELECT 1
    FROM pedidos p
    WHERE p.id_cliente = c.id_cliente
)
ORDER BY c.id_cliente;

SELECT 
    nome,
    cidade,
    tipo_registro
FROM (
    SELECT 
        c.nome AS nome,
        c.cidade AS cidade,
        'Cliente' AS tipo_registro
    FROM clientes c

    UNION ALL

    SELECT 
        f.nome AS nome, 
        f.cidade AS cidade,
        'Filial' AS tipo_registro
    FROM filiais f 
) AS mapa_geografico
ORDER BY tipo_registro, nome;

-- 11. Tabela Temporária: Vendedores acima da média do departamento Comercial
DROP TEMPORARY TABLE IF EXISTS tmp_vendas_colaboradores;

CREATE TEMPORARY TABLE tmp_vendas_colaboradores AS
SELECT 
    c.matricula,
    c.nome,
    c.cargo,
    c.id_departamento,
    COALESCE(SUM(p.valor_total), 0.00) AS total_vendido
FROM colaboradores c
LEFT JOIN pedidos p ON c.matricula = p.matricula
GROUP BY c.matricula, c.nome, c.cargo, c.id_departamento;

SELECT 
    nome AS colaborador,
    cargo,
    total_vendido
FROM tmp_vendas_colaboradores
WHERE id_departamento = 2
  AND total_vendido > (
      SELECT AVG(total_vendido)
      FROM tmp_vendas_colaboradores
      WHERE id_departamento = 2
  )
ORDER BY total_vendido DESC;

DROP TEMPORARY TABLE tmp_vendas_colaboradores;
