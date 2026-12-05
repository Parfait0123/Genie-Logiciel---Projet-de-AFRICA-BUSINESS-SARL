-- Dix requetes correspondant strictement aux etats demandes dans l'enonce.
USE africa_business;

-- 1. Les cinq produits les plus vendus (classement par quantite vendue).
SELECT p.id_produit, p.reference, p.designation,
       SUM(lv.quantite) AS quantite_totale_vendue
FROM produit p
JOIN ligne_vente lv ON lv.id_produit = p.id_produit
JOIN vente v ON v.id_vente = lv.id_vente AND v.statut = 'VALIDEE'
GROUP BY p.id_produit, p.reference, p.designation
ORDER BY quantite_totale_vendue DESC, p.designation ASC
LIMIT 5;

-- 2. Les clients ayant effectue moins de trois achats (nombre de ventes validees).
SELECT c.id_client, c.code_client,
       COALESCE(c.raison_sociale, CONCAT_WS(' ', c.nom, c.prenoms)) AS client,
       COUNT(v.id_vente) AS nombre_achats
FROM client c
LEFT JOIN vente v ON v.id_client = c.id_client AND v.statut = 'VALIDEE'
GROUP BY c.id_client, c.code_client, c.raison_sociale, c.nom, c.prenoms
HAVING COUNT(v.id_vente) < 3
ORDER BY nombre_achats ASC, client ASC;

-- 3. Le montant total des ventes par commercial.
SELECT e.matricule, CONCAT(e.nom, ' ', e.prenoms) AS commercial,
       COUNT(v.id_vente) AS nombre_ventes,
       COALESCE(SUM(v.montant_total), 0.00) AS montant_total_ventes
FROM employe e
JOIN service s ON s.id_service = e.id_service AND s.code_service = 'COM'
LEFT JOIN vente v ON v.id_commercial = e.id_employe AND v.statut = 'VALIDEE'
GROUP BY e.id_employe, e.matricule, e.nom, e.prenoms
ORDER BY montant_total_ventes DESC;

-- 4. Les fournisseurs de l'entreprise.
SELECT id_fournisseur, code_fournisseur, raison_sociale,
       personne_contact, telephone, email, adresse
FROM fournisseur
WHERE actif = TRUE
ORDER BY raison_sociale;

-- 5. Les produits qui n'ont jamais ete vendus.
SELECT p.id_produit, p.reference, p.designation
FROM produit p
WHERE NOT EXISTS (
    SELECT 1
    FROM ligne_vente lv
    JOIN vente v ON v.id_vente = lv.id_vente
    WHERE lv.id_produit = p.id_produit
      AND v.statut = 'VALIDEE'
)
ORDER BY p.designation;

-- 6. Les factures impayees ou partiellement payees.
SELECT numero_facture, date_emission, montant_facture,
       montant_paye, reste_a_payer, situation
FROM vw_situation_factures
WHERE situation IN ('IMPAYEE', 'PARTIELLEMENT_PAYEE')
ORDER BY date_emission;

-- 7. Le montant total des paiements recus.
SELECT COALESCE(SUM(montant), 0.00) AS montant_total_paiements_recus
FROM paiement;

-- 8. Les ventes realisees entre deux dates (bornes incluses).
-- Modifier les deux variables avant execution.
SET @date_debut = '2026-11-01 00:00:00';
SET @date_fin   = '2026-11-30 23:59:59';
SELECT v.numero_vente, v.date_vente,
       COALESCE(c.raison_sociale, CONCAT_WS(' ', c.nom, c.prenoms)) AS client,
       CONCAT(e.nom, ' ', e.prenoms) AS commercial,
       v.montant_total
FROM vente v
JOIN client c ON c.id_client = v.id_client
JOIN employe e ON e.id_employe = v.id_commercial
WHERE v.statut = 'VALIDEE'
  AND v.date_vente BETWEEN @date_debut AND @date_fin
ORDER BY v.date_vente;

-- 9. Le meilleur client selon le montant total de ses achats.
-- En cas d'egalite, toutes les lignes ex aequo sont retournees.
WITH totaux_clients AS (
    SELECT c.id_client, c.code_client,
           COALESCE(c.raison_sociale, CONCAT_WS(' ', c.nom, c.prenoms)) AS client,
           SUM(v.montant_total) AS montant_total_achats
    FROM client c
    JOIN vente v ON v.id_client = c.id_client
    WHERE v.statut = 'VALIDEE'
    GROUP BY c.id_client, c.code_client, c.raison_sociale, c.nom, c.prenoms
)
SELECT *
FROM totaux_clients
WHERE montant_total_achats = (SELECT MAX(montant_total_achats) FROM totaux_clients);

-- 10. Le chiffre d'affaires de chaque commercial.
-- Avec la definition retenue dans ce projet, cette requete est equivalente a la requete 3.
SELECT e.matricule, CONCAT(e.nom, ' ', e.prenoms) AS commercial,
       COALESCE(SUM(v.montant_total), 0.00) AS chiffre_affaires
FROM employe e
JOIN service s ON s.id_service = e.id_service AND s.code_service = 'COM'
LEFT JOIN vente v ON v.id_commercial = e.id_employe AND v.statut = 'VALIDEE'
GROUP BY e.id_employe, e.matricule, e.nom, e.prenoms
ORDER BY chiffre_affaires DESC;
