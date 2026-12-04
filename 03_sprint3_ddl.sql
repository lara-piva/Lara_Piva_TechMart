USE db_techmart;


CREATE TABLE IF NOT EXISTS log_auditoria_operacoes (
    id_log INT PRIMARY KEY AUTO_INCREMENT,
    data_hora DATETIME DEFAULT CURRENT_TIMESTAMP,
    origem_rotina VARCHAR(60) NOT NULL,
    descricao VARCHAR(255) NOT NULL
);

-- PARTE 3.1: AUTOMAÇÃO DE PROCESSOS COMERCIAIS

-- 1. Campanha Promocional Automatizada
DROP PROCEDURE IF EXISTS sp_aplicar_desconto_categoria;
DELIMITER $$

CREATE PROCEDURE sp_aplicar_desconto_categoria(
    IN p_id_categoria INT,
    IN p_percentual DECIMAL(5,2)
)
BEGIN
    DECLARE v_qtd_afetados INT DEFAULT 0;

    IF p_percentual <= 0 OR p_percentual > 50 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'ERRO DE SEGURANÇA: O percentual de desconto deve ser maior que 0% e no máximo 50%.';
    ELSE
        UPDATE produtos
        SET preco_unitario = ROUND(preco_unitario * (1 - (p_percentual / 100)), 2)
        WHERE id_categoria = p_id_categoria;

        SET v_qtd_afetados = ROW_COUNT();

        INSERT INTO log_auditoria_operacoes (origem_rotina, descricao)
        VALUES (
            'sp_aplicar_desconto_categoria',
            CONCAT('Desconto de ', p_percentual, '% aplicado na categoria ID ', p_id_categoria, '. Produtos remarcados: ', v_qtd_afetados, '.')
        );
    END IF;
END$$

DELIMITER ;

-- 2. Classificador Automático de Clientes
DROP FUNCTION IF EXISTS fn_classificar_fidelidade_cliente;
DELIMITER $$

CREATE FUNCTION fn_classificar_fidelidade_cliente(p_id_cliente INT)
RETURNS VARCHAR(30)
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_total_gasto DECIMAL(10,2) DEFAULT 0.00;
    DECLARE v_classificacao VARCHAR(30);

    SELECT COALESCE(SUM(valor_total), 0.00)
    INTO v_total_gasto
    FROM pedidos
    WHERE id_cliente = p_id_cliente;

    IF v_total_gasto > 10000.00 THEN
        SET v_classificacao = 'DIAMANTE';
    ELSEIF v_total_gasto >= 2000.00 THEN
        SET v_classificacao = 'OURO';
    ELSEIF v_total_gasto >= 1.00 THEN
        SET v_classificacao = 'PRATA';
    ELSE
        SET v_classificacao = 'PROSPECT (SEM COMPRAS)';
    END IF;

    RETURN v_classificacao;
END$$

DELIMITER ;

-- ----------------------------------------------------------------------------
-- PARTE 3.2: BLINDAGEM REATIVA DE ESTOQUE E FATURAMENTO (TRIGGERS)
-- ----------------------------------------------------------------------------

-- 1. Barreira Contra Furo de Estoque e Preenchimento de Preço
DROP TRIGGER IF EXISTS trg_itens_pedido_before_insert;
DELIMITER $$

CREATE TRIGGER trg_itens_pedido_before_insert
BEFORE INSERT ON itens_pedido
FOR EACH ROW
BEGIN
    DECLARE v_estoque_atual INT;
    DECLARE v_preco_tabela DECIMAL(10,2);

    SELECT qtd_estoque, preco_unitario
    INTO v_estoque_atual, v_preco_tabela
    FROM produtos
    WHERE id_produto = NEW.id_produto;

    IF NEW.quantidade > v_estoque_atual THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'ESTOQUE INSUFICIENTE: A quantidade solicitada ultrapassa o saldo disponível na prateleira.';
    END IF;

    IF NEW.preco_praticado IS NULL OR NEW.preco_praticado <= 0 THEN
        SET NEW.preco_praticado = v_preco_tabela;
    END IF;
END$$

DELIMITER ;

-- 2. Baixa de Prateleira e Atualização da Conta
DROP TRIGGER IF EXISTS trg_itens_pedido_after_insert;
DELIMITER $$

CREATE TRIGGER trg_itens_pedido_after_insert
AFTER INSERT ON itens_pedido
FOR EACH ROW
BEGIN
    UPDATE produtos
    SET qtd_estoque = qtd_estoque - NEW.quantidade
    WHERE id_produto = NEW.id_produto;

    UPDATE pedidos
    SET valor_total = COALESCE(valor_total, 0.00) + (NEW.quantidade * NEW.preco_praticado)
    WHERE id_pedido = NEW.id_pedido;

    INSERT INTO log_auditoria_operacoes (origem_rotina, descricao)
    VALUES (
        'trg_itens_pedido_after_insert',
        CONCAT('Baixa de ', NEW.quantidade, ' un. do produto ID ', NEW.id_produto, ' no pedido ', NEW.id_pedido, '.')
    );
END$$

DELIMITER ;

-- 3. Devolução de Mercadoria
DROP TRIGGER IF EXISTS trg_itens_pedido_after_delete;
DELIMITER $$

CREATE TRIGGER trg_itens_pedido_after_delete
AFTER DELETE ON itens_pedido
FOR EACH ROW
BEGIN
    UPDATE produtos
    SET qtd_estoque = qtd_estoque + OLD.quantidade
    WHERE id_produto = OLD.id_produto;

    UPDATE pedidos
    SET valor_total = GREATEST(0.00, COALESCE(valor_total, 0.00) - (OLD.quantidade * OLD.preco_praticado))
    WHERE id_pedido = OLD.id_pedido;

    INSERT INTO log_auditoria_operacoes (origem_rotina, descricao)
    VALUES (
        'trg_itens_pedido_after_delete',
        CONCAT('Estorno de ', OLD.quantidade, ' un. do produto ID ', OLD.id_produto, ' removido do pedido ', OLD.id_pedido, '.')
    );
END$$

DELIMITER ;

-- ----------------------------------------------------------------------------
-- PARTE 3.3: PERFIS DE ACESSO E SEGURANÇA DA INFORMAÇÃO
-- ----------------------------------------------------------------------------

CREATE USER IF NOT EXISTS 'admin_dba'@'localhost' IDENTIFIED BY 'Dba@Tech2026';
CREATE USER IF NOT EXISTS 'gerente_comercial'@'localhost' IDENTIFIED BY 'Gerente@2026';
CREATE USER IF NOT EXISTS 'operador_pdv'@'localhost' IDENTIFIED BY 'Pdv@2026';

-- Administrador do Banco
GRANT ALL PRIVILEGES ON db_techmart.* TO 'admin_dba'@'localhost' WITH GRANT OPTION;

-- Gerente Comercial
GRANT SELECT ON db_techmart.* TO 'gerente_comercial'@'localhost';
GRANT UPDATE ON db_techmart.produtos TO 'gerente_comercial'@'localhost';
GRANT EXECUTE ON PROCEDURE db_techmart.sp_aplicar_desconto_categoria TO 'gerente_comercial'@'localhost';
GRANT EXECUTE ON FUNCTION db_techmart.fn_classificar_fidelidade_cliente TO 'gerente_comercial'@'localhost';

-- Operador de Caixa
GRANT SELECT ON db_techmart.produtos TO 'operador_pdv'@'localhost';
GRANT SELECT ON db_techmart.clientes TO 'operador_pdv'@'localhost';
GRANT SELECT, INSERT ON db_techmart.pedidos TO 'operador_pdv'@'localhost';
GRANT SELECT, INSERT ON db_techmart.itens_pedido TO 'operador_pdv'@'localhost';

FLUSH PRIVILEGES;

-- Ajuste de Auditoria (Revogação do UPDATE direto na tabela produtos)
REVOKE UPDATE ON db_techmart.produtos FROM 'gerente_comercial'@'localhost';

FLUSH PRIVILEGES;
