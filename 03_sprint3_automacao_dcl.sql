USE db_techmart;

-- ============================================================================
-- PARTE 3.1: AUTOMAÇÃO DE PROCESSOS COMERCIAIS
-- ============================================================================

DELIMITER $$

DROP PROCEDURE IF EXISTS sp_aplicar_desconto_categoria$$

CREATE PROCEDURE sp_aplicar_desconto_categoria(
    IN p_id_categoria INT,
    IN p_percentual_desconto DECIMAL(5,2)
)
BEGIN
    DECLARE v_qtd_afetados INT DEFAULT 0;

    -- Trava de segurança (bloqueia <= 0% ou > 50%)
    IF p_percentual_desconto <= 0 OR p_percentual_desconto > 50 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'ERRO DE SEGURANÇA: O percentual de desconto deve ser maior que 0% e no máximo 50%.';
    END IF;

    -- Aplica o desconto nos produtos da categoria informada
    UPDATE produtos
    SET preco = ROUND(preco * (1 - (p_percentual_desconto / 100)), 2)
    WHERE id_categoria = p_id_categoria;

    -- Captura quantos produtos foram atualizados
    SET v_qtd_afetados = ROW_COUNT();

    -- Registra no livro de auditoria (ajustado às suas colunas)
    INSERT INTO log_auditoria_operacoes (data_hora, tipo_operacao, descricao, usuario_banco)
    VALUES (
        NOW(),
        'PROMOCAO_CATEGORIA',
        CONCAT('Desconto de ', p_percentual_desconto, '% aplicado na categoria ID ', p_id_categoria, '. Produtos remarcados: ', v_qtd_afetados, '.'),
        USER()
    );
END$$

DROP FUNCTION IF EXISTS fn_classificar_fidelidade_cliente$$

CREATE FUNCTION fn_classificar_fidelidade_cliente(p_id_cliente INT)
RETURNS VARCHAR(30)
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_total_gasto DECIMAL(10,2) DEFAULT 0.00;
    DECLARE v_selo VARCHAR(30);

    SELECT COALESCE(SUM(valor_total), 0.00)
    INTO v_total_gasto
    FROM pedidos
    WHERE id_cliente = p_id_cliente;

    IF v_total_gasto > 10000.00 THEN
        SET v_selo = 'DIAMANTE';
    ELSEIF v_total_gasto >= 2000.00 THEN
        SET v_selo = 'OURO';
    ELSEIF v_total_gasto >= 1.00 THEN
        SET v_selo = 'PRATA';
    ELSE
        SET v_selo = 'PROSPECT (SEM COMPRAS)';
    END IF;

    RETURN v_selo;
END$$

-- ============================================================================
-- PARTE 3.2: BLINDAGEM REATIVA DE ESTOQUE E FATURAMENTO (TRIGGERS)
-- ============================================================================

DROP TRIGGER IF EXISTS trg_itens_pedido_before_insert$$

CREATE TRIGGER trg_itens_pedido_before_insert
BEFORE INSERT ON itens_pedido
FOR EACH ROW
BEGIN
    DECLARE v_estoque_atual INT;
    DECLARE v_preco_oficial DECIMAL(10,2);

    SELECT estoque, preco
    INTO v_estoque_atual, v_preco_oficial
    FROM produtos
    WHERE id_produto = NEW.id_produto;

    IF NEW.quantidade > v_estoque_atual THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'BLOQUEIO DE ESTOQUE: Quantidade solicitada excede o saldo disponível na prateleira.';
    END IF;

    IF NEW.preco_unitario IS NULL OR NEW.preco_unitario <= 0 THEN
        SET NEW.preco_unitario = v_preco_oficial;
    END IF;
END$$

DROP TRIGGER IF EXISTS trg_itens_pedido_after_insert$$

CREATE TRIGGER trg_itens_pedido_after_insert
AFTER INSERT ON itens_pedido
FOR EACH ROW
BEGIN
    DECLARE v_subtotal DECIMAL(10,2);
    SET v_subtotal = NEW.quantidade * NEW.preco_unitario;

    UPDATE produtos
    SET estoque = estoque - NEW.quantidade
    WHERE id_produto = NEW.id_produto;

    UPDATE pedidos
    SET valor_total = valor_total + v_subtotal
    WHERE id_pedido = NEW.id_pedido;

    INSERT INTO log_auditoria_operacoes (data_hora, tipo_operacao, descricao, usuario_banco)
    VALUES (
        NOW(),
        'VENDA_ITEM',
        CONCAT('Baixa de ', NEW.quantidade, ' un. do produto ID ', NEW.id_produto, ' no pedido ', NEW.id_pedido, '. Acréscimo de R$ ', v_subtotal, '.'),
        USER()
    );
END$$

DROP TRIGGER IF EXISTS trg_itens_pedido_after_delete$$

CREATE TRIGGER trg_itens_pedido_after_delete
AFTER DELETE ON itens_pedido
FOR EACH ROW
BEGIN
    DECLARE v_subtotal DECIMAL(10,2);
    SET v_subtotal = OLD.quantidade * OLD.preco_unitario;

    UPDATE produtos
    SET estoque = estoque + OLD.quantidade
    WHERE id_produto = OLD.id_produto;

    UPDATE pedidos
    SET valor_total = GREATEST(0.00, valor_total - v_subtotal)
    WHERE id_pedido = OLD.id_pedido;

    INSERT INTO log_auditoria_operacoes (data_hora, tipo_operacao, descricao, usuario_banco)
    VALUES (
        NOW(),
        'ESTORNO_ITEM',
        CONCAT('Devolução de ', OLD.quantidade, ' un. do produto ID ', OLD.id_produto, ' referente ao pedido ', OLD.id_pedido, '. Abatimento de R$ ', v_subtotal, '.'),
        USER()
    );
END$$

DELIMITER ;
