-- Procedure transactionnelle de validation d'une vente.
-- Elle controle le stock, enregistre les sorties, fige le montant et cree la facture.
USE africa_business;
DELIMITER $$

DROP PROCEDURE IF EXISTS sp_valider_vente$$
CREATE PROCEDURE sp_valider_vente(IN p_id_vente BIGINT UNSIGNED)
SQL SECURITY DEFINER
BEGIN
    DECLARE v_fin INT DEFAULT 0;
    DECLARE v_id_produit BIGINT UNSIGNED;
    DECLARE v_quantite INT UNSIGNED;
    DECLARE v_stock INT UNSIGNED DEFAULT 0;
    DECLARE v_statut VARCHAR(20);
    DECLARE v_nombre_lignes INT DEFAULT 0;
    DECLARE v_montant DECIMAL(15,2) DEFAULT 0.00;
    DECLARE v_date_vente DATETIME;
    DECLARE v_numero_vente VARCHAR(40);
    DECLARE v_id_commercial BIGINT UNSIGNED;

    DECLARE cur_lignes CURSOR FOR
        SELECT id_produit, quantite
        FROM ligne_vente
        WHERE id_vente = p_id_vente
        ORDER BY id_produit;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_fin = 1;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT COUNT(*) INTO v_nombre_lignes
    FROM vente WHERE id_vente = p_id_vente;
    IF v_nombre_lignes = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Vente introuvable.';
    END IF;

    SELECT statut, date_vente, numero_vente, id_commercial
    INTO v_statut, v_date_vente, v_numero_vente, v_id_commercial
    FROM vente WHERE id_vente = p_id_vente
    FOR UPDATE;

    IF v_statut <> 'BROUILLON' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Seule une vente en brouillon peut etre validee.';
    END IF;

    SELECT COUNT(*) INTO v_nombre_lignes
    FROM ligne_vente WHERE id_vente = p_id_vente;
    IF v_nombre_lignes = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Une vente doit comporter au moins une ligne.';
    END IF;

    OPEN cur_lignes;
    boucle_lignes: LOOP
        FETCH cur_lignes INTO v_id_produit, v_quantite;
        IF v_fin = 1 THEN
            LEAVE boucle_lignes;
        END IF;

        SELECT quantite_disponible INTO v_stock
        FROM stock
        WHERE id_produit = v_id_produit
        FOR UPDATE;

        IF v_stock < v_quantite THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Stock insuffisant : validation de la vente annulee.';
        END IF;

        INSERT INTO mouvement_stock
            (id_produit, type_mouvement, quantite, date_mouvement,
             motif, type_reference, id_reference, id_employe)
        VALUES
            (v_id_produit, 'SORTIE', v_quantite, CURRENT_TIMESTAMP,
             CONCAT('Sortie pour la vente ', v_numero_vente), 'VENTE', p_id_vente, v_id_commercial);
    END LOOP;
    CLOSE cur_lignes;

    SELECT COALESCE(SUM(montant_ligne), 0.00) INTO v_montant
    FROM ligne_vente WHERE id_vente = p_id_vente;

    UPDATE vente
    SET statut = 'VALIDEE', montant_total = v_montant
    WHERE id_vente = p_id_vente;

    INSERT INTO facture (numero_facture, id_vente, date_emission, montant_total)
    VALUES (
        CONCAT('FAC-', DATE_FORMAT(v_date_vente, '%Y%m%d'), '-', LPAD(p_id_vente, 6, '0')),
        p_id_vente,
        v_date_vente,
        v_montant
    );

    COMMIT;
END$$


-- Enregistrement d'un paiement avec verrouillage de la facture pour eviter
-- qu'un paiement concurrent depasse le solde restant.
DROP PROCEDURE IF EXISTS sp_enregistrer_paiement$$
CREATE PROCEDURE sp_enregistrer_paiement(
    IN p_id_facture BIGINT UNSIGNED,
    IN p_date_paiement DATETIME,
    IN p_montant DECIMAL(15,2),
    IN p_mode_paiement VARCHAR(20),
    IN p_reference VARCHAR(100),
    IN p_id_comptable BIGINT UNSIGNED,
    IN p_observation VARCHAR(500)
)
SQL SECURITY DEFINER
BEGIN
    DECLARE v_facture DECIMAL(15,2) DEFAULT 0.00;
    DECLARE v_deja_paye DECIMAL(15,2) DEFAULT 0.00;
    DECLARE v_nb INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;
    SELECT COUNT(*) INTO v_nb FROM facture WHERE id_facture = p_id_facture;
    IF v_nb = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Facture introuvable.';
    END IF;

    SELECT montant_total INTO v_facture
    FROM facture WHERE id_facture = p_id_facture
    FOR UPDATE;

    SELECT COALESCE(SUM(montant), 0.00) INTO v_deja_paye
    FROM paiement WHERE id_facture = p_id_facture;

    IF p_montant IS NULL OR p_montant <= 0 OR v_deja_paye + p_montant > v_facture THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Paiement refuse : montant invalide ou superieur au solde.';
    END IF;

    INSERT INTO paiement
        (id_facture, date_paiement, montant, mode_paiement,
         reference_paiement, id_comptable, observation)
    VALUES
        (p_id_facture, COALESCE(p_date_paiement, CURRENT_TIMESTAMP), p_montant,
         p_mode_paiement, p_reference, p_id_comptable, p_observation);

    COMMIT;
END$$

-- Ajustement manuel du stock : seuls les deux types d'ajustement sont acceptes.
-- Les entrees et sorties ordinaires proviennent respectivement des receptions et ventes.
DROP PROCEDURE IF EXISTS sp_ajuster_stock$$
CREATE PROCEDURE sp_ajuster_stock(
    IN p_id_produit BIGINT UNSIGNED,
    IN p_type_mouvement VARCHAR(30),
    IN p_quantite INT UNSIGNED,
    IN p_motif VARCHAR(255),
    IN p_id_employe BIGINT UNSIGNED
)
SQL SECURITY DEFINER
BEGIN
    DECLARE v_nb INT DEFAULT 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF p_type_mouvement NOT IN ('AJUSTEMENT_POSITIF', 'AJUSTEMENT_NEGATIF') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Type de mouvement non autorise pour un ajustement manuel.';
    END IF;
    IF p_quantite IS NULL OR p_quantite = 0 OR p_motif IS NULL OR CHAR_LENGTH(TRIM(p_motif)) = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Quantite et motif sont obligatoires.';
    END IF;

    START TRANSACTION;
    SELECT COUNT(*) INTO v_nb FROM stock WHERE id_produit = p_id_produit;
    IF v_nb = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Produit sans enregistrement de stock.';
    END IF;
    INSERT INTO mouvement_stock
        (id_produit, type_mouvement, quantite, date_mouvement, motif, type_reference, id_employe)
    VALUES
        (p_id_produit, p_type_mouvement, p_quantite, CURRENT_TIMESTAMP,
         p_motif, 'AJUSTEMENT', p_id_employe);
    COMMIT;
END$$

DELIMITER ;
