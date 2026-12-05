-- Verifications de coherence a executer apres le chargement ou une restauration.
-- Les requetes d'audit doivent retourner zero ligne lorsqu'aucune anomalie n'est detectee.
USE africa_business;

-- 1. Volumetrie des principales tables.
SELECT 'service' AS objet, COUNT(*) AS nombre_enregistrements FROM service
UNION ALL SELECT 'employe', COUNT(*) FROM employe
UNION ALL SELECT 'client', COUNT(*) FROM client
UNION ALL SELECT 'fournisseur', COUNT(*) FROM fournisseur
UNION ALL SELECT 'produit', COUNT(*) FROM produit
UNION ALL SELECT 'vente', COUNT(*) FROM vente
UNION ALL SELECT 'ligne_vente', COUNT(*) FROM ligne_vente
UNION ALL SELECT 'facture', COUNT(*) FROM facture
UNION ALL SELECT 'paiement', COUNT(*) FROM paiement
UNION ALL SELECT 'commande_fournisseur', COUNT(*) FROM commande_fournisseur
UNION ALL SELECT 'reception', COUNT(*) FROM reception
UNION ALL SELECT 'mouvement_stock', COUNT(*) FROM mouvement_stock
ORDER BY objet;

-- 2. Ventes validees dont le total ne correspond pas a la somme des lignes.
SELECT v.id_vente, v.numero_vente, v.montant_total AS montant_enregistre,
       COALESCE(SUM(lv.montant_ligne), 0.00) AS montant_recalcule
FROM vente v
LEFT JOIN ligne_vente lv ON lv.id_vente = v.id_vente
WHERE v.statut = 'VALIDEE'
GROUP BY v.id_vente, v.numero_vente, v.montant_total
HAVING ABS(v.montant_total - COALESCE(SUM(lv.montant_ligne), 0.00)) > 0.01;

-- 3. Ventes validees sans facture ou avec un montant de facture incoherent.
SELECT v.id_vente, v.numero_vente, v.montant_total,
       f.numero_facture, f.montant_total AS montant_facture
FROM vente v
LEFT JOIN facture f ON f.id_vente = v.id_vente
WHERE v.statut = 'VALIDEE'
  AND (f.id_facture IS NULL OR ABS(v.montant_total - f.montant_total) > 0.01);

-- 4. Factures dont le cumul des paiements depasserait le montant facture.
SELECT id_facture, numero_facture, montant_facture, montant_paye, reste_a_payer
FROM vw_situation_factures
WHERE reste_a_payer < -0.01;

-- 5. Stocks dont le solde ne correspond pas a l'historique des mouvements.
SELECT p.id_produit, p.reference, p.designation,
       s.quantite_disponible AS stock_enregistre,
       COALESCE(SUM(
           CASE
               WHEN ms.type_mouvement IN ('INITIAL', 'ENTREE', 'AJUSTEMENT_POSITIF')
                   THEN ms.quantite
               ELSE -ms.quantite
           END
       ), 0) AS stock_reconstitue
FROM produit p
JOIN stock s ON s.id_produit = p.id_produit
LEFT JOIN mouvement_stock ms ON ms.id_produit = p.id_produit
GROUP BY p.id_produit, p.reference, p.designation, s.quantite_disponible
HAVING s.quantite_disponible <> COALESCE(SUM(
    CASE
        WHEN ms.type_mouvement IN ('INITIAL', 'ENTREE', 'AJUSTEMENT_POSITIF')
            THEN ms.quantite
        ELSE -ms.quantite
    END
), 0);

-- 6. Quantites recues dans le detail et dans les lignes de commande.
SELECT lc.id_ligne_commande, lc.id_commande, lc.id_produit,
       lc.quantite_recue AS quantite_ligne_commande,
       COALESCE(SUM(lr.quantite_recue), 0) AS quantite_issue_des_receptions
FROM ligne_commande lc
LEFT JOIN ligne_reception lr ON lr.id_ligne_commande = lc.id_ligne_commande
GROUP BY lc.id_ligne_commande, lc.id_commande, lc.id_produit, lc.quantite_recue
HAVING lc.quantite_recue <> COALESCE(SUM(lr.quantite_recue), 0);

-- 7. Vue synthese pour controle manuel des situations de factures et des stocks.
SELECT numero_facture, montant_facture, montant_paye, reste_a_payer, situation
FROM vw_situation_factures
ORDER BY date_emission, numero_facture;

SELECT p.reference, p.designation, s.quantite_disponible, p.seuil_alerte,
       CASE WHEN s.quantite_disponible <= p.seuil_alerte THEN 'A_REAPPROVISIONNER'
            ELSE 'STOCK_NORMAL' END AS alerte_stock
FROM produit p
JOIN stock s ON s.id_produit = p.id_produit
ORDER BY p.designation;
