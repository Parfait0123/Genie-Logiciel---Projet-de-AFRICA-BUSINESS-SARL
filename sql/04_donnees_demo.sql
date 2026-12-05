-- Jeu de donnees pedagogique et fictif.
-- Les montants sont des valeurs d'exemple : la devise doit etre confirmee par l'entreprise.
USE africa_business;

INSERT INTO service (code_service, libelle, description) VALUES
('DG', 'Direction generale', 'Supervision et pilotage de l entreprise'),
('COM', 'Commercial', 'Gestion des clients et des ventes'),
('ACH', 'Achats', 'Approvisionnement et relations fournisseurs'),
('MAG', 'Magasin', 'Gestion des produits et des stocks'),
('CPT', 'Comptabilite', 'Suivi des paiements et des recettes'),
('RH', 'Ressources humaines', 'Gestion administrative des employes');

INSERT INTO employe (matricule, nom, prenoms, adresse, telephone, fonction, id_service, date_embauche) VALUES
('EMP-DG-001', 'Kossi', 'Aubin', 'Adresse de demonstration', '000000001', 'Directeur general', (SELECT id_service FROM service WHERE code_service='DG'), '2022-01-10'),
('EMP-COM-001', 'Mensah', 'Aline', 'Adresse de demonstration', '000000002', 'Commerciale', (SELECT id_service FROM service WHERE code_service='COM'), '2023-02-01'),
('EMP-COM-002', 'Adjovi', 'Benoit', 'Adresse de demonstration', '000000003', 'Commercial', (SELECT id_service FROM service WHERE code_service='COM'), '2023-03-15'),
('EMP-ACH-001', 'Soglo', 'Carine', 'Adresse de demonstration', '000000004', 'Agent des achats', (SELECT id_service FROM service WHERE code_service='ACH'), '2023-04-01'),
('EMP-MAG-001', 'Dossou', 'David', 'Adresse de demonstration', '000000005', 'Magasinier', (SELECT id_service FROM service WHERE code_service='MAG'), '2023-05-01'),
('EMP-CPT-001', 'Hounkpe', 'Estelle', 'Adresse de demonstration', '000000006', 'Comptable', (SELECT id_service FROM service WHERE code_service='CPT'), '2023-06-01'),
('EMP-RH-001', 'Tchibozo', 'Fabrice', 'Adresse de demonstration', '000000007', 'Agent RH', (SELECT id_service FROM service WHERE code_service='RH'), '2023-07-01');

INSERT INTO client (code_client, type_client, nom, prenoms, telephone, email, adresse) VALUES
('CL-001', 'PARTICULIER', 'Ahouansou', 'Grace', '90000001', 'grace@example.test', 'Adresse de demonstration'),
('CL-002', 'PARTICULIER', 'Bello', 'Hermann', '90000002', 'hermann@example.test', 'Adresse de demonstration'),
('CL-003', 'ENTREPRISE', NULL, NULL, '90000003', 'contact@client-a.example.test', 'Adresse de demonstration'),
('CL-004', 'PARTICULIER', 'Djimade', 'Irma', '90000004', 'irma@example.test', 'Adresse de demonstration'),
('CL-005', 'PARTICULIER', 'Ezin', 'Joel', '90000005', 'joel@example.test', 'Adresse de demonstration');

INSERT INTO fournisseur (code_fournisseur, raison_sociale, personne_contact, telephone, email, adresse) VALUES
('FOU-001', 'TECH DISTRIBUTION', 'Contact Demo 1', '91000001', 'contact1@example.test', 'Adresse fournisseur 1'),
('FOU-002', 'BUREAUTIQUE PLUS', 'Contact Demo 2', '91000002', 'contact2@example.test', 'Adresse fournisseur 2'),
('FOU-003', 'EQUIPEMENTS NUMERIQUES', 'Contact Demo 3', '91000003', 'contact3@example.test', 'Adresse fournisseur 3');

INSERT INTO categorie (libelle, description) VALUES
('Ordinateurs', 'Ordinateurs portables et de bureau'),
('Peripheriques', 'Souris et claviers'),
('Impression et affichage', 'Imprimantes et ecrans');

INSERT INTO produit (reference, designation, description, id_categorie, prix_vente, prix_achat_reference, seuil_alerte) VALUES
('PC-LAP-001', 'Ordinateur portable', 'Ordinateur portable de demonstration', (SELECT id_categorie FROM categorie WHERE libelle='Ordinateurs'), 450000.00, 370000.00, 2),
('PC-BUR-001', 'Ordinateur de bureau', 'Unite centrale de demonstration', (SELECT id_categorie FROM categorie WHERE libelle='Ordinateurs'), 380000.00, 310000.00, 2),
('SOU-001', 'Souris optique', 'Souris filaire de demonstration', (SELECT id_categorie FROM categorie WHERE libelle='Peripheriques'), 8000.00, 4500.00, 5),
('CLV-001', 'Clavier USB', 'Clavier USB de demonstration', (SELECT id_categorie FROM categorie WHERE libelle='Peripheriques'), 15000.00, 9000.00, 5),
('IMP-001', 'Imprimante laser', 'Imprimante laser de demonstration', (SELECT id_categorie FROM categorie WHERE libelle='Impression et affichage'), 95000.00, 72000.00, 2),
('ECR-001', 'Ecran 24 pouces', 'Ecran de demonstration non vendu dans le jeu de donnees', (SELECT id_categorie FROM categorie WHERE libelle='Impression et affichage'), 120000.00, 90000.00, 2);

-- Stock initial issu d'un inventaire de demonstration.
INSERT INTO mouvement_stock (id_produit, type_mouvement, quantite, motif, type_reference)
SELECT id_produit, 'INITIAL', 12, 'Inventaire initial pedagogique', 'INVENTAIRE'
FROM produit WHERE reference IN ('PC-LAP-001','PC-BUR-001');
INSERT INTO mouvement_stock (id_produit, type_mouvement, quantite, motif, type_reference)
SELECT id_produit, 'INITIAL', 40, 'Inventaire initial pedagogique', 'INVENTAIRE'
FROM produit WHERE reference IN ('SOU-001','CLV-001');
INSERT INTO mouvement_stock (id_produit, type_mouvement, quantite, motif, type_reference)
SELECT id_produit, 'INITIAL', 10, 'Inventaire initial pedagogique', 'INVENTAIRE'
FROM produit WHERE reference IN ('IMP-001','ECR-001');

-- Exemple de commande et de reception : le stock n'augmente qu'a la reception.
INSERT INTO commande_fournisseur (numero_commande, id_fournisseur, id_agent_achat, date_commande, statut, observation)
VALUES ('CMD-DEMO-001',
        (SELECT id_fournisseur FROM fournisseur WHERE code_fournisseur='FOU-001'),
        (SELECT id_employe FROM employe WHERE matricule='EMP-ACH-001'),
        '2026-10-15 09:00:00', 'ENVOYEE', 'Commande pedagogique de demonstration');
SET @id_cmd_demo = LAST_INSERT_ID();
INSERT INTO ligne_commande (id_commande, id_produit, quantite_commandee, prix_unitaire_achat)
SELECT @id_cmd_demo, id_produit, 5, 90000.00 FROM produit WHERE reference='ECR-001';
SET @id_ligne_ecran = LAST_INSERT_ID();
INSERT INTO reception (numero_reception, id_commande, id_magasinier, date_reception, reference_bon_livraison)
VALUES ('REC-DEMO-001', @id_cmd_demo,
        (SELECT id_employe FROM employe WHERE matricule='EMP-MAG-001'),
        '2026-10-20 14:00:00', 'BL-DEMO-001');
SET @id_rec_demo = LAST_INSERT_ID();
INSERT INTO ligne_reception (id_reception, id_ligne_commande, quantite_recue)
VALUES (@id_rec_demo, @id_ligne_ecran, 5);

-- Ventes d'exemple. Les montants et les personnes sont fictifs.
INSERT INTO vente (numero_vente, date_vente, id_client, id_commercial, observation) VALUES
('VEN-DEMO-001', '2026-11-03 10:15:00', (SELECT id_client FROM client WHERE code_client='CL-001'), (SELECT id_employe FROM employe WHERE matricule='EMP-COM-001'), 'Vente de demonstration 1');
SET @v1 = LAST_INSERT_ID();
INSERT INTO ligne_vente (id_vente, id_produit, quantite, prix_unitaire)
SELECT @v1, id_produit, 3, 450000.00 FROM produit WHERE reference='PC-LAP-001';
INSERT INTO ligne_vente (id_vente, id_produit, quantite, prix_unitaire)
SELECT @v1, id_produit, 5, 8000.00 FROM produit WHERE reference='SOU-001';
CALL sp_valider_vente(@v1);

INSERT INTO vente (numero_vente, date_vente, id_client, id_commercial, observation) VALUES
('VEN-DEMO-002', '2026-11-04 11:20:00', (SELECT id_client FROM client WHERE code_client='CL-002'), (SELECT id_employe FROM employe WHERE matricule='EMP-COM-001'), 'Vente de demonstration 2');
SET @v2 = LAST_INSERT_ID();
INSERT INTO ligne_vente (id_vente, id_produit, quantite, prix_unitaire)
SELECT @v2, id_produit, 1, 380000.00 FROM produit WHERE reference='PC-BUR-001';
INSERT INTO ligne_vente (id_vente, id_produit, quantite, prix_unitaire)
SELECT @v2, id_produit, 2, 15000.00 FROM produit WHERE reference='CLV-001';
CALL sp_valider_vente(@v2);

INSERT INTO vente (numero_vente, date_vente, id_client, id_commercial, observation) VALUES
('VEN-DEMO-003', '2026-11-12 15:45:00', (SELECT id_client FROM client WHERE code_client='CL-001'), (SELECT id_employe FROM employe WHERE matricule='EMP-COM-001'), 'Vente de demonstration 3');
SET @v3 = LAST_INSERT_ID();
INSERT INTO ligne_vente (id_vente, id_produit, quantite, prix_unitaire)
SELECT @v3, id_produit, 2, 95000.00 FROM produit WHERE reference='IMP-001';
INSERT INTO ligne_vente (id_vente, id_produit, quantite, prix_unitaire)
SELECT @v3, id_produit, 1, 8000.00 FROM produit WHERE reference='SOU-001';
CALL sp_valider_vente(@v3);

INSERT INTO vente (numero_vente, date_vente, id_client, id_commercial, observation) VALUES
('VEN-DEMO-004', '2026-11-20 09:30:00', (SELECT id_client FROM client WHERE code_client='CL-003'), (SELECT id_employe FROM employe WHERE matricule='EMP-COM-002'), 'Vente de demonstration 4');
SET @v4 = LAST_INSERT_ID();
INSERT INTO ligne_vente (id_vente, id_produit, quantite, prix_unitaire)
SELECT @v4, id_produit, 1, 380000.00 FROM produit WHERE reference='PC-BUR-001';
INSERT INTO ligne_vente (id_vente, id_produit, quantite, prix_unitaire)
SELECT @v4, id_produit, 3, 8000.00 FROM produit WHERE reference='SOU-001';
CALL sp_valider_vente(@v4);

INSERT INTO vente (numero_vente, date_vente, id_client, id_commercial, observation) VALUES
('VEN-DEMO-005', '2026-11-25 16:10:00', (SELECT id_client FROM client WHERE code_client='CL-004'), (SELECT id_employe FROM employe WHERE matricule='EMP-COM-002'), 'Vente de demonstration 5');
SET @v5 = LAST_INSERT_ID();
INSERT INTO ligne_vente (id_vente, id_produit, quantite, prix_unitaire)
SELECT @v5, id_produit, 1, 95000.00 FROM produit WHERE reference='IMP-001';
CALL sp_valider_vente(@v5);

-- Paiements : facture 1 reglee en deux versements ; 2 et 5 partiellement reglees ; 3 impayee ; 4 reglee.
INSERT INTO paiement (id_facture, date_paiement, montant, mode_paiement, reference_paiement, id_comptable)
SELECT f.id_facture, '2026-11-03 12:00:00', 800000.00, 'VIREMENT', 'PAY-DEMO-001A', e.id_employe
FROM facture f JOIN vente v ON v.id_vente=f.id_vente
JOIN employe e ON e.matricule='EMP-CPT-001' WHERE v.numero_vente='VEN-DEMO-001';
INSERT INTO paiement (id_facture, date_paiement, montant, mode_paiement, reference_paiement, id_comptable)
SELECT f.id_facture, '2026-11-05 09:00:00', 590000.00, 'MOBILE_MONEY', 'PAY-DEMO-001B', e.id_employe
FROM facture f JOIN vente v ON v.id_vente=f.id_vente
JOIN employe e ON e.matricule='EMP-CPT-001' WHERE v.numero_vente='VEN-DEMO-001';
INSERT INTO paiement (id_facture, date_paiement, montant, mode_paiement, reference_paiement, id_comptable)
SELECT f.id_facture, '2026-11-06 10:00:00', 150000.00, 'ESPECES', 'PAY-DEMO-002A', e.id_employe
FROM facture f JOIN vente v ON v.id_vente=f.id_vente
JOIN employe e ON e.matricule='EMP-CPT-001' WHERE v.numero_vente='VEN-DEMO-002';
INSERT INTO paiement (id_facture, date_paiement, montant, mode_paiement, reference_paiement, id_comptable)
SELECT f.id_facture, '2026-11-20 15:00:00', 404000.00, 'VIREMENT', 'PAY-DEMO-004A', e.id_employe
FROM facture f JOIN vente v ON v.id_vente=f.id_vente
JOIN employe e ON e.matricule='EMP-CPT-001' WHERE v.numero_vente='VEN-DEMO-004';
INSERT INTO paiement (id_facture, date_paiement, montant, mode_paiement, reference_paiement, id_comptable)
SELECT f.id_facture, '2026-11-26 10:00:00', 50000.00, 'MOBILE_MONEY', 'PAY-DEMO-005A', e.id_employe
FROM facture f JOIN vente v ON v.id_vente=f.id_vente
JOIN employe e ON e.matricule='EMP-CPT-001' WHERE v.numero_vente='VEN-DEMO-005';

-- Controle rapide des donnees chargees.
SELECT numero_vente, statut, montant_total FROM vente ORDER BY date_vente;
SELECT numero_facture, montant_facture, montant_paye, reste_a_payer, situation
FROM vw_situation_factures ORDER BY date_emission;
SELECT p.reference, p.designation, s.quantite_disponible
FROM produit p JOIN stock s ON s.id_produit=p.id_produit ORDER BY p.reference;
