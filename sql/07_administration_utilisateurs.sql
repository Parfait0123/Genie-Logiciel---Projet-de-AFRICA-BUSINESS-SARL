-- Administration des comptes MySQL et attribution des roles.
-- A executer par un administrateur MySQL. Remplacer tous les mots de passe exemples
-- AVANT execution. Preferer des secrets uniques et stockes hors du depot de projet.
USE africa_business;

CREATE ROLE IF NOT EXISTS 'role_direction'@'%';
CREATE ROLE IF NOT EXISTS 'role_commercial'@'%';
CREATE ROLE IF NOT EXISTS 'role_achats'@'%';
CREATE ROLE IF NOT EXISTS 'role_magasin'@'%';
CREATE ROLE IF NOT EXISTS 'role_comptabilite'@'%';
CREATE ROLE IF NOT EXISTS 'role_rh'@'%';
CREATE ROLE IF NOT EXISTS 'role_administration'@'%';

-- Direction : consultation des donnees et des etats.
GRANT SELECT ON africa_business.service TO 'role_direction'@'%';
GRANT SELECT ON africa_business.employe TO 'role_direction'@'%';
GRANT SELECT ON africa_business.client TO 'role_direction'@'%';
GRANT SELECT ON africa_business.fournisseur TO 'role_direction'@'%';
GRANT SELECT ON africa_business.categorie TO 'role_direction'@'%';
GRANT SELECT ON africa_business.produit TO 'role_direction'@'%';
GRANT SELECT ON africa_business.stock TO 'role_direction'@'%';
GRANT SELECT ON africa_business.mouvement_stock TO 'role_direction'@'%';
GRANT SELECT ON africa_business.vente TO 'role_direction'@'%';
GRANT SELECT ON africa_business.ligne_vente TO 'role_direction'@'%';
GRANT SELECT ON africa_business.facture TO 'role_direction'@'%';
GRANT SELECT ON africa_business.paiement TO 'role_direction'@'%';
GRANT SELECT ON africa_business.commande_fournisseur TO 'role_direction'@'%';
GRANT SELECT ON africa_business.ligne_commande TO 'role_direction'@'%';
GRANT SELECT ON africa_business.reception TO 'role_direction'@'%';
GRANT SELECT ON africa_business.ligne_reception TO 'role_direction'@'%';
GRANT SELECT ON africa_business.vw_situation_factures TO 'role_direction'@'%';
GRANT SELECT ON africa_business.vw_ventes TO 'role_direction'@'%';

-- Commercial : gestion des clients et creation/validation des ventes.
GRANT SELECT ON africa_business.client TO 'role_commercial'@'%';
GRANT INSERT, UPDATE ON africa_business.client TO 'role_commercial'@'%';
GRANT SELECT ON africa_business.produit TO 'role_commercial'@'%';
GRANT SELECT ON africa_business.stock TO 'role_commercial'@'%';
GRANT SELECT ON africa_business.vente TO 'role_commercial'@'%';
GRANT INSERT ON africa_business.vente TO 'role_commercial'@'%';
GRANT SELECT, INSERT ON africa_business.ligne_vente TO 'role_commercial'@'%';
GRANT SELECT ON africa_business.facture TO 'role_commercial'@'%';
GRANT EXECUTE ON PROCEDURE africa_business.sp_valider_vente TO 'role_commercial'@'%';

-- Achats : fournisseurs, commandes et receptions.
GRANT SELECT, INSERT, UPDATE ON africa_business.fournisseur TO 'role_achats'@'%';
GRANT SELECT ON africa_business.produit TO 'role_achats'@'%';
GRANT SELECT, INSERT, UPDATE ON africa_business.commande_fournisseur TO 'role_achats'@'%';
GRANT SELECT, INSERT ON africa_business.ligne_commande TO 'role_achats'@'%';
GRANT SELECT ON africa_business.reception TO 'role_achats'@'%';
GRANT SELECT ON africa_business.ligne_reception TO 'role_achats'@'%';

-- Magasin : lecture du stock, enregistrement des receptions et ajustements via procedure.
GRANT SELECT ON africa_business.produit TO 'role_magasin'@'%';
GRANT SELECT ON africa_business.stock TO 'role_magasin'@'%';
GRANT SELECT ON africa_business.mouvement_stock TO 'role_magasin'@'%';
GRANT SELECT ON africa_business.commande_fournisseur TO 'role_magasin'@'%';
GRANT SELECT ON africa_business.ligne_commande TO 'role_magasin'@'%';
GRANT SELECT, INSERT ON africa_business.reception TO 'role_magasin'@'%';
GRANT SELECT, INSERT ON africa_business.ligne_reception TO 'role_magasin'@'%';
GRANT EXECUTE ON PROCEDURE africa_business.sp_ajuster_stock TO 'role_magasin'@'%';

-- Comptabilite : consultation des factures et enregistrement des paiements via procedure transactionnelle.
GRANT SELECT ON africa_business.vente TO 'role_comptabilite'@'%';
GRANT SELECT ON africa_business.facture TO 'role_comptabilite'@'%';
GRANT SELECT ON africa_business.vw_situation_factures TO 'role_comptabilite'@'%';
GRANT SELECT ON africa_business.paiement TO 'role_comptabilite'@'%';
GRANT EXECUTE ON PROCEDURE africa_business.sp_enregistrer_paiement TO 'role_comptabilite'@'%';

-- Ressources humaines : gestion des dossiers du personnel.
GRANT SELECT ON africa_business.service TO 'role_rh'@'%';
GRANT SELECT, INSERT, UPDATE ON africa_business.employe TO 'role_rh'@'%';

-- Administrateur technique : privileges sur le schema applicatif, sans GRANT OPTION.
-- Les privileges serveur (CREATE USER, gestion des roles, etc.) restent reserves au DBA.
GRANT ALL PRIVILEGES ON africa_business.* TO 'role_administration'@'%';

-- Comptes d'exemple : modifier les secrets et adapter l'hote selon l'architecture reseau.
CREATE USER IF NOT EXISTS 'direction'@'localhost' IDENTIFIED BY 'A_REMPLACER_Direction_2026!';
CREATE USER IF NOT EXISTS 'commercial'@'localhost' IDENTIFIED BY 'A_REMPLACER_Commercial_2026!';
CREATE USER IF NOT EXISTS 'achats'@'localhost' IDENTIFIED BY 'A_REMPLACER_Achats_2026!';
CREATE USER IF NOT EXISTS 'magasin'@'localhost' IDENTIFIED BY 'A_REMPLACER_Magasin_2026!';
CREATE USER IF NOT EXISTS 'comptabilite'@'localhost' IDENTIFIED BY 'A_REMPLACER_Comptabilite_2026!';
CREATE USER IF NOT EXISTS 'rh'@'localhost' IDENTIFIED BY 'A_REMPLACER_RH_2026!';
CREATE USER IF NOT EXISTS 'admin_africa'@'localhost' IDENTIFIED BY 'A_REMPLACER_Admin_2026!';

GRANT 'role_direction'@'%' TO 'direction'@'localhost';
GRANT 'role_commercial'@'%' TO 'commercial'@'localhost';
GRANT 'role_achats'@'%' TO 'achats'@'localhost';
GRANT 'role_magasin'@'%' TO 'magasin'@'localhost';
GRANT 'role_comptabilite'@'%' TO 'comptabilite'@'localhost';
GRANT 'role_rh'@'%' TO 'rh'@'localhost';
GRANT 'role_administration'@'%' TO 'admin_africa'@'localhost';

SET DEFAULT ROLE 'role_direction'@'%' TO 'direction'@'localhost';
SET DEFAULT ROLE 'role_commercial'@'%' TO 'commercial'@'localhost';
SET DEFAULT ROLE 'role_achats'@'%' TO 'achats'@'localhost';
SET DEFAULT ROLE 'role_magasin'@'%' TO 'magasin'@'localhost';
SET DEFAULT ROLE 'role_comptabilite'@'%' TO 'comptabilite'@'localhost';
SET DEFAULT ROLE 'role_rh'@'%' TO 'rh'@'localhost';
SET DEFAULT ROLE 'role_administration'@'%' TO 'admin_africa'@'localhost';

-- Controle : SHOW GRANTS FOR 'commercial'@'localhost';
-- Ne jamais utiliser un compte partage entre plusieurs agents.
