CREATE DATABASE IF NOT EXISTS db_techmart;
USE db_techmart;

CREATE TABLE IF NOT EXISTS regioes (
id_regiao INT PRIMARY KEY AUTO_INCREMENT,
nome_regiao VARCHAR(50) NOT NULL UNIQUE
);

INSERT INTO regioes (id_regiao, nome_regiao) VALUES
(1, 'Sudeste'),
(2, 'Sul'),
(3, 'Nordeste');

CREATE TABLE IF NOT EXISTS filiais (
id_filial INT PRIMARY KEY AUTO_INCREMENT,
nome_filial VARCHAR (50) NOT NULL UNIQUE,
cidade VARCHAR(50),
id_regiao INT,
FOREIGN KEY (id_regiao) REFERENCES regioes (id_regiao)
);

INSERT INTO filiais (id_filial, nome_filial, cidade, id_regiao) VALUES
(10, 'TechMart SP Centro', 'São Paulo', 1),
(20, 'TechMart RJ Beira Mar', 'Rio de Janeiro', 1),
(30, 'TechMart Curitiba Batel', 'Curitiba', 2),
(40, 'TechMart Recife Antigo', 'Recife', 3);

CREATE TABLE IF NOT EXISTS colaboradores (
id_colaborador INT PRIMARY KEY AUTO_INCREMENT,
nome VARCHAR (100) NOT NULL UNIQUE,
cargo VARCHAR(50),
salario DECIMAL (10, 2),
id_filial INT,
FOREIGN KEY (id_filial) REFERENCES filiais (id_filial),
id_supervisor INT,
FOREIGN KEY (id_supervisor) REFERENCES colaboradores (id_colaborador)
);

INSERT INTO colaboradores (id_colaboradores, nome, cargo, salario, id_filial, id_supervisor) VALUES
(1, 'Ricardo Alves', 'Gerente Regional', 9500.00, 10, NULL),
(2, 'Vanessa Lima', 'Supervisora de Loja', 6000.00, 10, 1),
(3, 'Bruno Castro', 'Vendedor Senior', 3800.00, 10, 2),
(4, 'Camila Souza', 'Vendedora', 3100.00, 20, 1),
(5, 'Diego Martins', 'Vendedor', 2900.00, 30, NULL),
(6, 'Helena Ramos', 'Trainee', 1800.00, 40, 4);

CREATE TABLE IF NOT EXISTS clientes (
id_cliente INT PRIMARY KEY AUTO_INCREMENT,
nome_cliente VARCHAR (100) NOT NULL UNIQUE,
tipo_cliente VARCHAR(20),
cidade VARCHAR(50)
);

INSERT INTO clientes (id_cliente, nome_cliente, tipo_cliente, cidade) VALUES
(501, 'Empresa Alfa LTDA', 'PJ', 'São Paulo'),
(502, 'Joana Prado', 'PF', 'São Paulo'),
(503, 'Marcos Vinicius', 'PF', 'Rio de Janeiro'),
(504, 'Tech Solution SA', 'PJ', 'Curitiba'),
(505, 'Luciana Mendes', 'PF', 'Belo Horizonte');

CREATE TABLE IF NOT EXISTS categorias (
id_categoria INT PRIMARY KEY AUTO_INCREMENT,
nome_categoria VARCHAR (50) NOT NULL UNIQUE
);

INSERT INTO categorias (id_categoria, nome_categoria) VALUES
(1, 'Informática'),
(2, 'Eletrodomésticos'),
(3, 'Alimentos'),
(4, 'Decoração');

CREATE TABLE IF NOT EXISTS produtos (
id_produto INT PRIMARY KEY AUTO_INCREMENT,
nome_produto VARCHAR (50) NOT NULL UNIQUE,
preco_unitario DECIMAL(10,2),
id_categoria INT,
FOREIGN KEY (id_categoria) REFERENCES categorias (id_categoria)
);

INSERT INTO produtos (id_produto, nome_produto, preco_unitario, id_categoria) VALUES
(1001, 'Notebook Gamer', 4500.00, 1),
(1002, 'Mouse Sem Fio', 120.00, 1),
(1003, 'Geladeira Frost Free', 3200.00, 2),
(1004, 'Cafeteira Elétrica', 250.00, 2),
(1005, 'Arroz 5kg', 28.00, 3);

CREATE TABLE IF NOT EXISTS vendas (
id_venda INT PRIMARY KEY AUTO_INCREMENT,
data_venda DATE,
id_cliente INT,
FOREIGN KEY (id_cliente) REFERENCES clientes (id_cliente),
id_filial INT,
FOREIGN KEY (id_filial) REFERENCES filiais (id_filial),
id_colaborador INT,
FOREIGN KEY (id_colaborador) REFERENCES colaboradores (id_colaborador),
valor_total DECIMAL (10, 2)
);

INSERT INTO vendas (id_venda, data_venda, id_cliente, id_filial, id_colaborador, valor_total) VALUES
(9001, '2024-08-01', 501, 10, 3, 4620.00),
(9002, '2024-08-03', 502, 10, 3, 120.00),
(9003, '2024-08-05', 503, 20, 4, 3200.00),
(9004, '2024-08-10', 504, 30, 5, 250.00),
(9005, '2024-08-12', 501, 10, 2, 4500.00),
(9006, '2024-08-15', NULL, 10, 3, 56.00);