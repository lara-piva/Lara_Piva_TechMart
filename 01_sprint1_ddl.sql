CREATE DATABASE IF NOT EXISTS db_techmart;
USE db_techmart;

-- Regiões
CREATE TABLE IF NOT EXISTS regioes (
id_regiao INT PRIMARY KEY AUTO_INCREMENT,
nome_regiao VARCHAR(50) NOT NULL UNIQUE
);

INSERT INTO regioes (id_regiao, nome_regiao) VALUES
(1, 'Sudeste'),
(2, 'Sul'),
(3, 'Nordeste');

-- Filiais
CREATE TABLE IF NOT EXISTS filiais (
id_filial INT PRIMARY KEY AUTO_INCREMENT,
nome_filial VARCHAR (50) NOT NULL UNIQUE,
cidade VARCHAR(50),
id_regiao INT,
FOREIGN KEY (id_regiao) REFERENCES regioes (id_regiao)
);

INSERT INTO filiais (id_filial, nome_filial, cidade, id_regiao) VALUES
(10, 'TechMart SP Paulista', 'São Paulo', 1),
(20, 'TechMart RJ Copacabana', 'Rio de Janeiro', 1),
(30, 'TechMart PR Curitiba', 'Curitiba', 2),
(40, 'TechMart PE Recife', 'Recife', 3);

-- Departamento
CREATE TABLE IF NOT EXISTS departamentos (
id_departamento INT PRIMARY KEY AUTO_INCREMENT,
nome_departamento VARCHAR (100) NOT NULL UNIQUE
);

INSERT INTO departamentos (id_departamento, nome_departamento) VALUES
(1, 'TI & Inovação'),
(2, 'Comercial & Vendas'),
(3, 'Recursos Humanos'),
(4, 'Logística & Suprimentos');

-- Colaboradores
CREATE TABLE IF NOT EXISTS colaboradores (
id_colaborador INT PRIMARY KEY AUTO_INCREMENT,
nome VARCHAR(100) NOT NULL UNIQUE,
email VARCHAR(100) NOT NULL UNIQUE,
cargo VARCHAR(50),
salario DECIMAL(10, 2),
id_filial INT,
id_departamento INT,
id_supervisor INT,
FOREIGN KEY (id_filial) REFERENCES filiais (id_filial),
FOREIGN KEY (id_departamento) REFERENCES departamentos (id_departamento),
FOREIGN KEY (id_supervisor) REFERENCES colaboradores (id_colaborador)
);

INSERT INTO colaboradores (id_colaborador, nome, email, cargo, salario, id_filial, id_departamento, id_supervisor) VALUES
(1, 'Fernando Silva', 'fernando@techmart.com', 'Diretor Geral', 12000.00, 10, 2, NULL),
(2, 'Roberto Costa', 'roberto@techmart.com', 'Líder de TI', 8500.00, 10, 1, 1),
(3, 'Mariana Souza', 'mariana@techmart.com', 'Analista de Sistemas', 5800.00, 10, 1, 2),
(4, 'Lucas Oliveira', 'lucas@techmart.com', 'Executivo de Vendas', 4200.00, 10, 2, 1),
(5, 'Camilla Rocha', 'camilla@techmart.com', 'Gerente Regional', 9000.00, 20, 2, 1),
(6, 'Gabriel Santos', 'gabriel@techmart.com', 'Vendedor Pleno', 3400.00, 20, 2, 5),
(7, 'Patricia Melo', 'patricia@techmart.com', 'Analista de RH', 4600.00, 30, 3, 5),
(8, 'Diego Ferreira', 'diego@techmart.com', 'Trainee Corporativo', 2100.00, 40, NULL, 3);


CREATE TABLE IF NOT EXISTS clientes (
id_cliente INT PRIMARY KEY AUTO_INCREMENT,
nome VARCHAR (100) NOT NULL UNIQUE,
documento VARCHAR(20),
tipo_cliente VARCHAR(20),
cidade VARCHAR(50)
);

INSERT INTO clientes (id_cliente, nome, documento, tipo_cliente, cidade) VALUES
(101, 'Alpha Tech Solutions SA', '11.222.333/0001-01', 'PJ', 'São Paulo'),
(102, 'Ana Beatriz Nogueira', '123.456.789-00', 'PF', 'São Paulo'),
(103, 'Carlos Eduardo Lopes', '234.567.890-11', 'PF', 'Rio de Janeiro'),
(104, 'SulVarejo Comércio LTDA', '44.555.666/0001-99', 'PJ', 'Curitiba'),
(105, 'Fernanda Vasconcelos', '345.678.901-22', 'PF', 'Belo Horizonte'),
(106, 'Nordeste Digital ME', '77.888.999/0001-55', 'PJ', 'Recife');

CREATE TABLE IF NOT EXISTS categorias (
id_categoria INT PRIMARY KEY AUTO_INCREMENT,
nome_categoria VARCHAR (50) NOT NULL UNIQUE
);

INSERT INTO categorias (id_categoria, nome_categoria) VALUES
(1, 'Hardware & Notebooks'),
(2, 'Periféricos & Acessórios'),
(3, 'Redes & Servidores'),
(4, 'Mobiliário Corporativo');

CREATE TABLE IF NOT EXISTS produtos (
id_produto INT PRIMARY KEY AUTO_INCREMENT,
nome_produto VARCHAR (50) NOT NULL UNIQUE,
preco_unitario DECIMAL(10,2),
 qtd_estoque INT NOT NULL,
id_categoria INT,
FOREIGN KEY (id_categoria) REFERENCES categorias (id_categoria)
);

INSERT INTO produtos (id_produto, nome_produto, preco_unitario, qtd_estoque, id_categoria) VALUES
(1001, 'Notebook Pro Workstation', 6000.00, 20, 1),
(1002, 'SSD NVMe 1TB Ultra', 500.00, 40, 1),
(1003, 'Mouse Vertical Ergonômico', 200.00, 60, 2),
(1004, 'Teclado Mecânico RGB', 400.00, 35, 2),
(1005, 'Switch Gigabit 24 Portas', 1500.00, 12, 3),
(1006, 'Roteador Wi-Fi 6 Mesh', 800.00, 25, 3);

CREATE TABLE IF NOT EXISTS pedidos (
id_pedido INT PRIMARY KEY AUTO_INCREMENT,
data_pedido DATE,
id_filial INT,
FOREIGN KEY (id_filial) REFERENCES filiais (id_filial),
id_colaborador INT,
FOREIGN KEY (id_colaborador) REFERENCES colaboradores (id_colaborador),
id_cliente INT,
FOREIGN KEY (id_cliente) REFERENCES clientes (id_cliente),
valor_total DECIMAL (10, 2)
);

INSERT INTO pedidos (id_pedido, data_pedido, id_filial, id_colaborador, id_cliente, valor_total) VALUES
(5001, '2026-10-01', 10, 4, 101, 13000.00),
(5002, '2026-10-03', 10, 4, 102, 600.00),
(5003, '2026-10-05', 20, 6, 103, 3000.00),
(5004, '2026-10-10', 30, 7, 104, 1600.00),
(5005, '2026-10-12', 10, 4, 101, 1500.00),
(5006, '2026-10-15', 20, 6, NULL, 400.00);


CREATE TABLE IF NOT EXISTS itens_pedido (
id_pedido INT,
FOREIGN KEY (id_pedido) REFERENCES pedidos (id_pedido),
id_produto INT,
FOREIGN KEY (id_produto) REFERENCES produtos (id_produto),
quantidade INT,
preco_praticado DECIMAL(10,2)
);

INSERT INTO itens_pedido (id_pedido, id_produto, quantidade, preco_praticado) VALUES
(5001, 1001, 2, 6000.00),
(5001, 1002, 2, 500.00),
(5002, 1003, 1, 200.00),
(5002, 1004, 1, 400.00),
(5003, 1005, 2, 1500.00),
(5004, 1006, 2, 800.00),
(5005, 1002, 3, 500.00),
(5006, 1003, 2, 200.00);