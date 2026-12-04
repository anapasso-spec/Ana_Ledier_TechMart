DROP DATABASE db_techmart;

CREATE DATABASE db_techmart;

USE db_techmart;

-- PARTE 1

CREATE TABLE regioes (
id_regiao INT PRIMARY KEY AUTO_INCREMENT,
nome VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE filiais(
id_filial INT AUTO_INCREMENT PRIMARY KEY,
nome VARCHAR(100) NOT NULL UNIQUE,
cidade VARCHAR(100) NOT NULL,
id_regiao INT NOT NULL,
FOREIGN KEY (id_regiao) REFERENCES regioes (id_regiao)
);

CREATE TABLE departamentos (
id_departamento INT PRIMARY KEY AUTO_INCREMENT,
nome VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE colaboradores (
matricula INT AUTO_INCREMENT PRIMARY KEY,
nome VARCHAR(150) NOT NULL,
email VARCHAR(150) NOT NULL UNIQUE,
cargo VARCHAR (100) NOT NULL,
salario DECIMAL(10,2) NOT NULL,
id_filial INT NOT NULL,
id_departamento INT,
id_supervisor INT,
FOREIGN KEY (id_filial) REFERENCES filiais(id_filial),
FOREIGN KEY (id_departamento) REFERENCES departamentos(id_departamento),
FOREIGN KEY (id_supervisor) references colaboradores(matricula)
);

CREATE TABLE clientes (
id_cliente INT AUTO_INCREMENT PRIMARY KEY,
nome VARCHAR(150) NOT NULL,
documento VARCHAR(20) NOT NULL UNIQUE,
tipo_pessoa ENUM('PF' , 'PJ') NOT NULL,
cidade VARCHAR(100) NOT NULL
);

CREATE TABLE categorias (
id_categoria INT AUTO_INCREMENT PRIMARY KEY,
nome VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE produtos (
id_produto INT AUTO_INCREMENT PRIMARY KEY,
nome VARCHAR(150) NOT NULL UNIQUE,
preco DECIMAL(10,2) NOT NULL,
estoque INT NOT NULL DEFAULT 0,
id_categoria INT NOT NULL,
FOREIGN KEY (id_categoria) REFERENCES categorias(id_categoria)
);

CREATE TABLE pedidos (
id_pedido INT AUTO_INCREMENT PRIMARY KEY,
data_compra DATETIME NOT NULL,
id_filial INT NOT NULL,
matricula INT NOT NULL,
id_cliente INT,
valor_total DECIMAL (10,2) NOT NULL DEFAULT 0,
FOREIGN KEY (id_filial) REFERENCES filiais(id_filial),
FOREIGN KEY (matricula) REFERENCES colaboradores(matricula),
FOREIGN KEY (id_cliente) REFERENCES clientes(id_cliente)
);

CREATE TABLE itens_pedido (
id_item INT AUTO_INCREMENT PRIMARY KEY,
id_pedido INT NOT NULL,
id_produto INT NOT NULL,
quantidade INT NOT NULL,
preco_unitario DECIMAL (10,2) NOT NULL,
FOREIGN KEY (id_pedido) REFERENCES pedidos (id_pedido),
FOREIGN KEY (id_produto) REFERENCES produtos (id_produto)
);

CREATE TABLE log_auditoria_operacoes (
id_log INT AUTO_INCREMENT PRIMARY KEY,
data_hora DATETIME NOT NULL,
tipo_operacao VARCHAR(50) NOT NULL,
descricao TEXT NOT NULL,
usuario_banco VARCHAR(100) NOT NULL
);











