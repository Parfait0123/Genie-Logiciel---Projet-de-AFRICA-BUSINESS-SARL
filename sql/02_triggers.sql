-- Triggers de coherence et de mise a jour du stock.
USE africa_business;
DELIMITER $$

CREATE TRIGGER trg_ai_produit_stock
AFTER INSERT ON produit
FOR EACH ROW
BEGIN
    INSERT INTO stock (id_produit, quantite_disponible)
    VALUES (NEW.id_produit, 0);
END$$

CREATE TRIGGER trg_bi_mouvement_stock
BEFORE INSERT ON mouvement_stock
FOR EACH ROW
BEGIN
    DECLARE v_disponible INT UNSIGNED DEFAULT 0;
    IF NEW.quantite = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La quantite du mouvement doit etre positive.';
    END IF;
    IF NEW.type_mouvement IN ('SORTIE', 'AJUSTEMENT_NEGATIF') THEN
        SELECT quantite_disponible INTO v_disponible
        FROM stock
        WHERE id_produit = NEW.id_produit
        FOR UPDATE;
        IF v_disponible < NEW.quantite THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Stock insuffisant pour ce mouvement.';
        END IF;
    END IF;
END$$

CREATE TRIGGER trg_ai_mouvement_stock
AFTER INSERT ON mouvement_stock
FOR EACH ROW
BEGIN
    UPDATE stock
    SET quantite_disponible = quantite_disponible +
        CASE
            WHEN NEW.type_mouvement IN ('INITIAL', 'ENTREE', 'AJUSTEMENT_POSITIF') THEN NEW.quantite
            ELSE -NEW.quantite
        END
    WHERE id_produit = NEW.id_produit;
END$$

CREATE TRIGGER trg_bi_ligne_vente
BEFORE INSERT ON ligne_vente
FOR EACH ROW
BEGIN
    DECLARE v_statut VARCHAR(20);
    SELECT statut INTO v_statut FROM vente WHERE id_vente = NEW.id_vente FOR UPDATE;
    IF v_statut <> 'BROUILLON' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Les lignes ne peuvent etre ajoutees qu a une vente en brouillon.';
    END IF;
END$$

CREATE TRIGGER trg_bu_ligne_vente
BEFORE UPDATE ON ligne_vente
FOR EACH ROW
BEGIN
    DECLARE v_statut VARCHAR(20);
    SELECT statut INTO v_statut FROM vente WHERE id_vente = OLD.id_vente FOR UPDATE;
    IF v_statut <> 'BROUILLON' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Une vente validee ne peut plus etre modifiee.';
    END IF;
END$$

CREATE TRIGGER trg_bd_ligne_vente
BEFORE DELETE ON ligne_vente
FOR EACH ROW
BEGIN
    DECLARE v_statut VARCHAR(20);
    SELECT statut INTO v_statut FROM vente WHERE id_vente = OLD.id_vente FOR UPDATE;
    IF v_statut <> 'BROUILLON' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Une vente validee ne peut plus etre modifiee.';
    END IF;
END$$

CREATE TRIGGER trg_bi_paiement
BEFORE INSERT ON paiement
FOR EACH ROW
BEGIN
    DECLARE v_facture DECIMAL(15,2);
    DECLARE v_deja_paye DECIMAL(15,2) DEFAULT 0.00;
    SELECT montant_total INTO v_facture
    FROM facture WHERE id_facture = NEW.id_facture;
    SELECT COALESCE(SUM(montant), 0.00) INTO v_deja_paye
    FROM paiement WHERE id_facture = NEW.id_facture;
    IF NEW.montant <= 0 OR v_deja_paye + NEW.montant > v_facture THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Paiement invalide : le montant cumule depasserait la facture.';
    END IF;
END$$

CREATE TRIGGER trg_bu_paiement
BEFORE UPDATE ON paiement
FOR EACH ROW
BEGIN
    DECLARE v_facture DECIMAL(15,2);
    DECLARE v_deja_paye DECIMAL(15,2) DEFAULT 0.00;
    SELECT montant_total INTO v_facture
    FROM facture WHERE id_facture = NEW.id_facture;
    SELECT COALESCE(SUM(montant), 0.00) INTO v_deja_paye
    FROM paiement
    WHERE id_facture = NEW.id_facture AND id_paiement <> OLD.id_paiement;
    IF NEW.montant <= 0 OR v_deja_paye + NEW.montant > v_facture THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Modification impossible : le cumul depasserait la facture.';
    END IF;
END$$

CREATE TRIGGER trg_bi_ligne_reception
BEFORE INSERT ON ligne_reception
FOR EACH ROW
BEGIN
    DECLARE v_nb INT DEFAULT 0;
    DECLARE v_commandee INT DEFAULT 0;
    DECLARE v_deja_recue INT DEFAULT 0;
    DECLARE v_commande_reception BIGINT UNSIGNED DEFAULT 0;
    DECLARE v_commande_ligne BIGINT UNSIGNED DEFAULT 0;
    DECLARE v_statut_commande VARCHAR(20);

    SELECT COUNT(*) INTO v_nb
    FROM ligne_commande lc
    JOIN reception r ON r.id_reception = NEW.id_reception
    WHERE lc.id_ligne_commande = NEW.id_ligne_commande;

    IF v_nb = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La ligne de reception ne correspond pas a une ligne de commande valide.';
    END IF;

    SELECT lc.quantite_commandee, lc.quantite_recue, lc.id_commande,
           r.id_commande, cf.statut
    INTO v_commandee, v_deja_recue, v_commande_ligne, v_commande_reception,
         v_statut_commande
    FROM ligne_commande lc
    JOIN reception r ON r.id_reception = NEW.id_reception
    JOIN commande_fournisseur cf ON cf.id_commande = r.id_commande
    WHERE lc.id_ligne_commande = NEW.id_ligne_commande
    FOR UPDATE;

    IF v_statut_commande NOT IN ('ENVOYEE', 'PARTIELLE') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Une reception ne peut concerner qu une commande envoyee ou partiellement recue.';
    END IF;
    IF v_commande_ligne <> v_commande_reception THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La reception et la ligne doivent appartenir a la meme commande.';
    END IF;
    IF NEW.quantite_recue = 0 OR v_deja_recue + NEW.quantite_recue > v_commandee THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La quantite recue depasse la quantite restant a recevoir.';
    END IF;
END$$

CREATE TRIGGER trg_ai_ligne_reception
AFTER INSERT ON ligne_reception
FOR EACH ROW
BEGIN
    DECLARE v_id_produit BIGINT UNSIGNED;
    DECLARE v_id_commande BIGINT UNSIGNED;
    DECLARE v_id_magasinier BIGINT UNSIGNED;

    SELECT lc.id_produit, lc.id_commande, r.id_magasinier
    INTO v_id_produit, v_id_commande, v_id_magasinier
    FROM ligne_commande lc
    JOIN reception r ON r.id_reception = NEW.id_reception
    WHERE lc.id_ligne_commande = NEW.id_ligne_commande;

    UPDATE ligne_commande
    SET quantite_recue = quantite_recue + NEW.quantite_recue
    WHERE id_ligne_commande = NEW.id_ligne_commande;

    INSERT INTO mouvement_stock
        (id_produit, type_mouvement, quantite, date_mouvement, motif, type_reference, id_reference, id_employe)
    VALUES
        (v_id_produit, 'ENTREE', NEW.quantite_recue, CURRENT_TIMESTAMP,
         'Entree suite a une reception fournisseur', 'RECEPTION', NEW.id_ligne_reception, v_id_magasinier);

    UPDATE commande_fournisseur cf
    SET statut = CASE
        WHEN NOT EXISTS (
            SELECT 1 FROM ligne_commande lc
            WHERE lc.id_commande = v_id_commande
              AND lc.quantite_recue < lc.quantite_commandee
        ) THEN 'RECUE'
        WHEN EXISTS (
            SELECT 1 FROM ligne_commande lc
            WHERE lc.id_commande = v_id_commande
              AND lc.quantite_recue > 0
        ) THEN 'PARTIELLE'
        ELSE 'ENVOYEE'
    END
    WHERE cf.id_commande = v_id_commande;
END$$

-- Les mouvements et les lignes de reception constituent l'historique de stock.
-- Une correction doit etre enregistree par un mouvement inverse, jamais par effacement.
CREATE TRIGGER trg_bu_mouvement_stock
BEFORE UPDATE ON mouvement_stock
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Un mouvement de stock est immuable ; enregistrer un mouvement correctif.';
END$$

CREATE TRIGGER trg_bd_mouvement_stock
BEFORE DELETE ON mouvement_stock
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Un mouvement de stock ne peut pas etre supprime ; enregistrer un mouvement correctif.';
END$$

CREATE TRIGGER trg_bu_ligne_reception
BEFORE UPDATE ON ligne_reception
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Une ligne de reception validee est immuable ; enregistrer une reception corrective.';
END$$

CREATE TRIGGER trg_bd_ligne_reception
BEFORE DELETE ON ligne_reception
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Une ligne de reception validee ne peut pas etre supprimee.';
END$$

DELIMITER ;
