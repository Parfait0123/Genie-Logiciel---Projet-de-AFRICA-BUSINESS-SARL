-- Schema relationnel d'AFRICA BUSINESS SARL
-- Depend de MySQL 8.0.16+ (contraintes CHECK appliquees).
USE africa_business;

CREATE TABLE IF NOT EXISTS service (
    id_service BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    code_service VARCHAR(20) NOT NULL UNIQUE,
    libelle VARCHAR(100) NOT NULL UNIQUE,
    description VARCHAR(255) NULL
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS employe (
    id_employe BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    matricule VARCHAR(30) NOT NULL UNIQUE,
    nom VARCHAR(100) NOT NULL,
    prenoms VARCHAR(150) NOT NULL,
    adresse VARCHAR(255) NULL,
    telephone VARCHAR(30) NULL,
    fonction VARCHAR(100) NOT NULL,
    id_service BIGINT UNSIGNED NOT NULL,
    date_embauche DATE NULL,
    actif BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT fk_employe_service FOREIGN KEY (id_service)
        REFERENCES service(id_service)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    INDEX idx_employe_service (id_service),
    INDEX idx_employe_nom (nom, prenoms)
) ENGINE=InnoDB;

-- Ce compte applicatif est distinct du compte MySQL utilise pour se connecter au serveur.
CREATE TABLE IF NOT EXISTS utilisateur (
    id_utilisateur BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_employe BIGINT UNSIGNED NOT NULL UNIQUE,
    identifiant VARCHAR(80) NOT NULL UNIQUE,
    mot_de_passe_hash VARCHAR(255) NOT NULL,
    actif BOOLEAN NOT NULL DEFAULT TRUE,
    date_creation DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    derniere_connexion DATETIME NULL,
    CONSTRAINT fk_utilisateur_employe FOREIGN KEY (id_employe)
        REFERENCES employe(id_employe)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS client (
    id_client BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    code_client VARCHAR(30) NOT NULL UNIQUE,
    type_client ENUM('PARTICULIER','ENTREPRISE') NOT NULL DEFAULT 'PARTICULIER',
    nom VARCHAR(100) NULL,
    prenoms VARCHAR(150) NULL,
    raison_sociale VARCHAR(180) NULL,
    telephone VARCHAR(30) NULL,
    email VARCHAR(150) NULL,
    adresse VARCHAR(255) NULL,
    date_creation DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    actif BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT chk_client_identite CHECK (
        (type_client = 'PARTICULIER' AND nom IS NOT NULL)
        OR (type_client = 'ENTREPRISE' AND raison_sociale IS NOT NULL)
    ),
    INDEX idx_client_nom (nom, prenoms),
    INDEX idx_client_raison_sociale (raison_sociale)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS fournisseur (
    id_fournisseur BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    code_fournisseur VARCHAR(30) NOT NULL UNIQUE,
    raison_sociale VARCHAR(180) NOT NULL,
    personne_contact VARCHAR(150) NULL,
    telephone VARCHAR(30) NULL,
    email VARCHAR(150) NULL,
    adresse VARCHAR(255) NULL,
    actif BOOLEAN NOT NULL DEFAULT TRUE,
    date_creation DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_fournisseur_raison_sociale (raison_sociale)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS categorie (
    id_categorie BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    libelle VARCHAR(100) NOT NULL UNIQUE,
    description VARCHAR(255) NULL
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS produit (
    id_produit BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    reference VARCHAR(40) NOT NULL UNIQUE,
    designation VARCHAR(180) NOT NULL,
    description TEXT NULL,
    id_categorie BIGINT UNSIGNED NULL,
    prix_vente DECIMAL(14,2) NOT NULL,
    prix_achat_reference DECIMAL(14,2) NULL,
    seuil_alerte INT UNSIGNED NOT NULL DEFAULT 0,
    actif BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT chk_produit_prix_vente CHECK (prix_vente >= 0),
    CONSTRAINT chk_produit_prix_achat CHECK (prix_achat_reference IS NULL OR prix_achat_reference >= 0),
    CONSTRAINT fk_produit_categorie FOREIGN KEY (id_categorie)
        REFERENCES categorie(id_categorie)
        ON UPDATE CASCADE ON DELETE SET NULL,
    INDEX idx_produit_designation (designation),
    INDEX idx_produit_categorie (id_categorie)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS stock (
    id_produit BIGINT UNSIGNED PRIMARY KEY,
    quantite_disponible INT UNSIGNED NOT NULL DEFAULT 0,
    derniere_maj DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_stock_produit FOREIGN KEY (id_produit)
        REFERENCES produit(id_produit)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS vente (
    id_vente BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    numero_vente VARCHAR(40) NOT NULL UNIQUE,
    date_vente DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    id_client BIGINT UNSIGNED NOT NULL,
    id_commercial BIGINT UNSIGNED NOT NULL,
    statut ENUM('BROUILLON','VALIDEE','ANNULEE') NOT NULL DEFAULT 'BROUILLON',
    montant_total DECIMAL(15,2) NOT NULL DEFAULT 0,
    observation VARCHAR(500) NULL,
    CONSTRAINT chk_vente_montant CHECK (montant_total >= 0),
    CONSTRAINT fk_vente_client FOREIGN KEY (id_client)
        REFERENCES client(id_client)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_vente_commercial FOREIGN KEY (id_commercial)
        REFERENCES employe(id_employe)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    INDEX idx_vente_date (date_vente),
    INDEX idx_vente_client (id_client),
    INDEX idx_vente_commercial (id_commercial),
    INDEX idx_vente_statut (statut)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS ligne_vente (
    id_ligne_vente BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_vente BIGINT UNSIGNED NOT NULL,
    id_produit BIGINT UNSIGNED NOT NULL,
    quantite INT UNSIGNED NOT NULL,
    prix_unitaire DECIMAL(14,2) NOT NULL,
    remise_ligne DECIMAL(14,2) NOT NULL DEFAULT 0,
    montant_ligne DECIMAL(15,2) AS ((quantite * prix_unitaire) - remise_ligne) STORED,
    CONSTRAINT chk_ligne_vente_qte CHECK (quantite > 0),
    CONSTRAINT chk_ligne_vente_prix CHECK (prix_unitaire >= 0),
    CONSTRAINT chk_ligne_vente_remise CHECK (remise_ligne >= 0 AND remise_ligne <= quantite * prix_unitaire),
    CONSTRAINT fk_ligne_vente_vente FOREIGN KEY (id_vente)
        REFERENCES vente(id_vente)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_ligne_vente_produit FOREIGN KEY (id_produit)
        REFERENCES produit(id_produit)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    UNIQUE KEY uq_vente_produit (id_vente, id_produit),
    INDEX idx_ligne_vente_produit (id_produit)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS facture (
    id_facture BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    numero_facture VARCHAR(50) NOT NULL UNIQUE,
    id_vente BIGINT UNSIGNED NOT NULL UNIQUE,
    date_emission DATETIME NOT NULL,
    montant_total DECIMAL(15,2) NOT NULL,
    CONSTRAINT chk_facture_montant CHECK (montant_total >= 0),
    CONSTRAINT fk_facture_vente FOREIGN KEY (id_vente)
        REFERENCES vente(id_vente)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    INDEX idx_facture_date (date_emission)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS paiement (
    id_paiement BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_facture BIGINT UNSIGNED NOT NULL,
    date_paiement DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    montant DECIMAL(15,2) NOT NULL,
    mode_paiement ENUM('ESPECES','MOBILE_MONEY','VIREMENT','CHEQUE','AUTRE') NOT NULL,
    reference_paiement VARCHAR(100) NULL,
    id_comptable BIGINT UNSIGNED NOT NULL,
    observation VARCHAR(500) NULL,
    CONSTRAINT chk_paiement_montant CHECK (montant > 0),
    CONSTRAINT fk_paiement_facture FOREIGN KEY (id_facture)
        REFERENCES facture(id_facture)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_paiement_comptable FOREIGN KEY (id_comptable)
        REFERENCES employe(id_employe)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    INDEX idx_paiement_facture (id_facture),
    INDEX idx_paiement_date (date_paiement)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS commande_fournisseur (
    id_commande BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    numero_commande VARCHAR(40) NOT NULL UNIQUE,
    id_fournisseur BIGINT UNSIGNED NOT NULL,
    id_agent_achat BIGINT UNSIGNED NOT NULL,
    date_commande DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    statut ENUM('BROUILLON','ENVOYEE','PARTIELLE','RECUE','ANNULEE') NOT NULL DEFAULT 'BROUILLON',
    observation VARCHAR(500) NULL,
    CONSTRAINT fk_commande_fournisseur FOREIGN KEY (id_fournisseur)
        REFERENCES fournisseur(id_fournisseur)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_commande_agent FOREIGN KEY (id_agent_achat)
        REFERENCES employe(id_employe)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    INDEX idx_commande_fournisseur (id_fournisseur),
    INDEX idx_commande_date (date_commande),
    INDEX idx_commande_statut (statut)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS ligne_commande (
    id_ligne_commande BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_commande BIGINT UNSIGNED NOT NULL,
    id_produit BIGINT UNSIGNED NOT NULL,
    quantite_commandee INT UNSIGNED NOT NULL,
    quantite_recue INT UNSIGNED NOT NULL DEFAULT 0,
    prix_unitaire_achat DECIMAL(14,2) NOT NULL,
    CONSTRAINT chk_ligne_commande_qte CHECK (quantite_commandee > 0),
    CONSTRAINT chk_ligne_commande_recue CHECK (quantite_recue <= quantite_commandee),
    CONSTRAINT chk_ligne_commande_prix CHECK (prix_unitaire_achat >= 0),
    CONSTRAINT fk_ligne_commande_commande FOREIGN KEY (id_commande)
        REFERENCES commande_fournisseur(id_commande)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_ligne_commande_produit FOREIGN KEY (id_produit)
        REFERENCES produit(id_produit)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    UNIQUE KEY uq_commande_produit (id_commande, id_produit),
    INDEX idx_ligne_commande_produit (id_produit)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS reception (
    id_reception BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    numero_reception VARCHAR(40) NOT NULL UNIQUE,
    id_commande BIGINT UNSIGNED NOT NULL,
    id_magasinier BIGINT UNSIGNED NOT NULL,
    date_reception DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    reference_bon_livraison VARCHAR(100) NULL,
    observation VARCHAR(500) NULL,
    CONSTRAINT fk_reception_commande FOREIGN KEY (id_commande)
        REFERENCES commande_fournisseur(id_commande)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_reception_magasinier FOREIGN KEY (id_magasinier)
        REFERENCES employe(id_employe)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    INDEX idx_reception_commande (id_commande),
    INDEX idx_reception_date (date_reception)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS ligne_reception (
    id_ligne_reception BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_reception BIGINT UNSIGNED NOT NULL,
    id_ligne_commande BIGINT UNSIGNED NOT NULL,
    quantite_recue INT UNSIGNED NOT NULL,
    CONSTRAINT chk_ligne_reception_qte CHECK (quantite_recue > 0),
    CONSTRAINT fk_ligne_reception_reception FOREIGN KEY (id_reception)
        REFERENCES reception(id_reception)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_ligne_reception_ligne_commande FOREIGN KEY (id_ligne_commande)
        REFERENCES ligne_commande(id_ligne_commande)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    UNIQUE KEY uq_reception_ligne_commande (id_reception, id_ligne_commande),
    INDEX idx_ligne_reception_commande (id_ligne_commande)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS mouvement_stock (
    id_mouvement BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_produit BIGINT UNSIGNED NOT NULL,
    type_mouvement ENUM('INITIAL','ENTREE','SORTIE','AJUSTEMENT_POSITIF','AJUSTEMENT_NEGATIF') NOT NULL,
    quantite INT UNSIGNED NOT NULL,
    date_mouvement DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    motif VARCHAR(255) NOT NULL,
    type_reference VARCHAR(40) NULL,
    id_reference BIGINT UNSIGNED NULL,
    id_employe BIGINT UNSIGNED NULL,
    CONSTRAINT chk_mouvement_qte CHECK (quantite > 0),
    CONSTRAINT fk_mouvement_produit FOREIGN KEY (id_produit)
        REFERENCES produit(id_produit)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_mouvement_employe FOREIGN KEY (id_employe)
        REFERENCES employe(id_employe)
        ON UPDATE CASCADE ON DELETE SET NULL,
    INDEX idx_mouvement_produit_date (id_produit, date_mouvement),
    INDEX idx_mouvement_reference (type_reference, id_reference)
) ENGINE=InnoDB;

-- Situation des factures calculee a partir des paiements : aucun statut redondant n'est stocke.
CREATE OR REPLACE VIEW vw_situation_factures AS
SELECT
    f.id_facture,
    f.numero_facture,
    f.id_vente,
    f.date_emission,
    f.montant_total AS montant_facture,
    COALESCE(SUM(p.montant), 0.00) AS montant_paye,
    f.montant_total - COALESCE(SUM(p.montant), 0.00) AS reste_a_payer,
    CASE
        WHEN COALESCE(SUM(p.montant), 0.00) = 0 THEN 'IMPAYEE'
        WHEN COALESCE(SUM(p.montant), 0.00) < f.montant_total THEN 'PARTIELLEMENT_PAYEE'
        ELSE 'PAYEE'
    END AS situation
FROM facture f
LEFT JOIN paiement p ON p.id_facture = f.id_facture
GROUP BY f.id_facture, f.numero_facture, f.id_vente, f.date_emission, f.montant_total;

-- Vue pratique pour les rapports de ventes.
CREATE OR REPLACE VIEW vw_ventes AS
SELECT
    v.id_vente,
    v.numero_vente,
    v.date_vente,
    v.statut,
    v.id_client,
    v.id_commercial,
    v.montant_total
FROM vente v;
