DROP DATABASE IF EXISTS africa_business;
CREATE DATABASE africa_business CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE africa_business;

CREATE TABLE employe (
  matricule VARCHAR(10) PRIMARY KEY,
  nom VARCHAR(60) NOT NULL,
  prenoms VARCHAR(80) NOT NULL,
  adresse VARCHAR(150) NOT NULL,
  telephone VARCHAR(20) NOT NULL,
  fonction VARCHAR(50) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE compte (
  identifiant VARCHAR(30) PRIMARY KEY,
  mot_de_passe_hash VARCHAR(255) NOT NULL,
  role VARCHAR(30) NOT NULL,
  actif BOOLEAN NOT NULL DEFAULT TRUE,
  matricule VARCHAR(10) NOT NULL UNIQUE,
  FOREIGN KEY (matricule) REFERENCES employe(matricule) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE client (
  code_client VARCHAR(10) PRIMARY KEY,
  nom VARCHAR(60),
  prenoms VARCHAR(80),
  raison_sociale VARCHAR(100),
  adresse VARCHAR(150) NOT NULL,
  telephone VARCHAR(20) NOT NULL,
  email VARCHAR(100),
  CHECK (nom IS NOT NULL OR raison_sociale IS NOT NULL)
) ENGINE=InnoDB;

CREATE TABLE produit (
  code_produit VARCHAR(10) PRIMARY KEY,
  designation VARCHAR(120) NOT NULL,
  categorie VARCHAR(50) NOT NULL,
  prix_vente DECIMAL(12,2) NOT NULL CHECK (prix_vente > 0),
  stock INT NOT NULL DEFAULT 0 CHECK (stock >= 0),
  seuil_critique INT NOT NULL CHECK (seuil_critique >= 0)
) ENGINE=InnoDB;

CREATE TABLE fournisseur (
  code_fournisseur VARCHAR(10) PRIMARY KEY,
  raison_sociale VARCHAR(100) NOT NULL,
  adresse VARCHAR(150) NOT NULL,
  telephone VARCHAR(20) NOT NULL,
  email VARCHAR(100)
) ENGINE=InnoDB;

CREATE TABLE fournir (
  code_produit VARCHAR(10),
  code_fournisseur VARCHAR(10),
  prix_achat DECIMAL(12,2) NOT NULL CHECK (prix_achat > 0),
  PRIMARY KEY (code_produit, code_fournisseur),
  FOREIGN KEY (code_produit) REFERENCES produit(code_produit),
  FOREIGN KEY (code_fournisseur) REFERENCES fournisseur(code_fournisseur)
) ENGINE=InnoDB;

CREATE TABLE vente (
  num_vente VARCHAR(12) PRIMARY KEY,
  date_vente DATE NOT NULL,
  statut ENUM('EnCours','Validee','Annulee') NOT NULL DEFAULT 'EnCours',
  montant_total DECIMAL(14,2) NOT NULL DEFAULT 0,
  code_client VARCHAR(10) NOT NULL,
  matricule_commercial VARCHAR(10) NOT NULL,
  FOREIGN KEY (code_client) REFERENCES client(code_client),
  FOREIGN KEY (matricule_commercial) REFERENCES employe(matricule)
) ENGINE=InnoDB;

CREATE TABLE ligne_vente (
  num_vente VARCHAR(12),
  code_produit VARCHAR(10),
  quantite INT NOT NULL CHECK (quantite > 0),
  prix_unitaire DECIMAL(12,2) NOT NULL CHECK (prix_unitaire > 0),
  sous_total DECIMAL(14,2) AS (quantite * prix_unitaire) STORED,
  PRIMARY KEY (num_vente, code_produit),
  FOREIGN KEY (num_vente) REFERENCES vente(num_vente),
  FOREIGN KEY (code_produit) REFERENCES produit(code_produit)
) ENGINE=InnoDB;

CREATE TABLE facture (
  num_facture VARCHAR(14) PRIMARY KEY,
  date_facture DATE NOT NULL,
  montant_net DECIMAL(14,2) NOT NULL,
  statut ENUM('Impayee','Payee') NOT NULL DEFAULT 'Impayee',
  num_vente VARCHAR(12) NOT NULL UNIQUE,
  FOREIGN KEY (num_vente) REFERENCES vente(num_vente)
) ENGINE=InnoDB;

CREATE TABLE paiement (
  num_paiement VARCHAR(12) PRIMARY KEY,
  date_paiement DATE NOT NULL,
  montant DECIMAL(14,2) NOT NULL,
  mode_reglement VARCHAR(30) NOT NULL,
  num_facture VARCHAR(14) NOT NULL UNIQUE,
  matricule_comptable VARCHAR(10) NOT NULL,
  FOREIGN KEY (num_facture) REFERENCES facture(num_facture),
  FOREIGN KEY (matricule_comptable) REFERENCES employe(matricule)
) ENGINE=InnoDB;

CREATE TABLE commande_fournisseur (
  num_commande VARCHAR(12) PRIMARY KEY,
  date_commande DATE NOT NULL,
  statut ENUM('Emise','Recue','Annulee') NOT NULL DEFAULT 'Emise',
  code_fournisseur VARCHAR(10) NOT NULL,
  matricule_acheteur VARCHAR(10) NOT NULL,
  FOREIGN KEY (code_fournisseur) REFERENCES fournisseur(code_fournisseur),
  FOREIGN KEY (matricule_acheteur) REFERENCES employe(matricule)
) ENGINE=InnoDB;

CREATE TABLE ligne_commande (
  num_commande VARCHAR(12),
  code_produit VARCHAR(10),
  quantite INT NOT NULL CHECK (quantite > 0),
  prix_achat DECIMAL(12,2) NOT NULL CHECK (prix_achat > 0),
  quantite_recue INT NOT NULL DEFAULT 0 CHECK (quantite_recue >= 0),
  PRIMARY KEY (num_commande, code_produit),
  FOREIGN KEY (num_commande) REFERENCES commande_fournisseur(num_commande),
  FOREIGN KEY (code_produit) REFERENCES produit(code_produit)
) ENGINE=InnoDB;

CREATE TABLE reception (
  num_reception VARCHAR(12) PRIMARY KEY,
  date_reception DATE NOT NULL,
  num_commande VARCHAR(12) NOT NULL UNIQUE,
  matricule_magasinier VARCHAR(10) NOT NULL,
  FOREIGN KEY (num_commande) REFERENCES commande_fournisseur(num_commande),
  FOREIGN KEY (matricule_magasinier) REFERENCES employe(matricule)
) ENGINE=InnoDB;

DELIMITER //
CREATE TRIGGER trg_vente_ins BEFORE INSERT ON vente FOR EACH ROW
BEGIN SET NEW.statut = 'EnCours', NEW.montant_total = 0; END//

CREATE TRIGGER trg_lv_ins BEFORE INSERT ON ligne_vente FOR EACH ROW
BEGIN
  IF (SELECT statut FROM vente WHERE num_vente = NEW.num_vente) <> 'EnCours' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Vente non modifiable';
  END IF;
  IF NEW.quantite > (SELECT stock FROM produit WHERE code_produit = NEW.code_produit) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RG2 : stock insuffisant';
  END IF;
END//

CREATE TRIGGER trg_lv_upd BEFORE UPDATE ON ligne_vente FOR EACH ROW
BEGIN
  IF EXISTS (SELECT 1 FROM vente WHERE num_vente IN (OLD.num_vente, NEW.num_vente) AND statut <> 'EnCours') THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Vente non modifiable';
  END IF;
  IF NEW.quantite > (SELECT stock FROM produit WHERE code_produit = NEW.code_produit) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RG2 : stock insuffisant';
  END IF;
END//

CREATE TRIGGER trg_lv_del BEFORE DELETE ON ligne_vente FOR EACH ROW
BEGIN
  IF (SELECT statut FROM vente WHERE num_vente = OLD.num_vente) <> 'EnCours' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Vente non modifiable';
  END IF;
END//

-- RG2 + RG3 : validation, décrément du stock et facture, en une transaction
CREATE PROCEDURE sp_valider_vente(IN p_vente VARCHAR(12))
BEGIN
  DECLARE v_statut VARCHAR(10);
  DECLARE v_date DATE;
  DECLARE v_total DECIMAL(14,2);
  DECLARE v_nb INT;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
  START TRANSACTION;
  SELECT statut, date_vente INTO v_statut, v_date FROM vente WHERE num_vente = p_vente FOR UPDATE;
  IF v_statut IS NULL OR v_statut <> 'EnCours' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Vente introuvable ou deja traitee';
  END IF;
  SELECT COUNT(*), SUM(sous_total) INTO v_nb, v_total FROM ligne_vente WHERE num_vente = p_vente;
  IF v_nb = 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RG2 : vente sans produit';
  END IF;
  SELECT COUNT(*) INTO v_nb FROM ligne_vente l JOIN produit p USING (code_produit)
   WHERE l.num_vente = p_vente AND l.quantite > p.stock FOR UPDATE;
  IF v_nb > 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RG2 : stock insuffisant';
  END IF;
  UPDATE produit p JOIN ligne_vente l USING (code_produit)
     SET p.stock = p.stock - l.quantite WHERE l.num_vente = p_vente;
  UPDATE vente SET statut = 'Validee', montant_total = v_total WHERE num_vente = p_vente;
  INSERT INTO facture (num_facture, date_facture, montant_net, num_vente)
  VALUES (CONCAT('F-', p_vente), v_date, v_total, p_vente);
  COMMIT;
END//

CREATE PROCEDURE sp_annuler_vente(IN p_vente VARCHAR(12))
BEGIN
  UPDATE vente SET statut = 'Annulee' WHERE num_vente = p_vente AND statut = 'EnCours';
  IF ROW_COUNT() = 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Seule une vente non validee peut etre annulee';
  END IF;
END//

-- RG4 : paiement unique et intégral
CREATE TRIGGER trg_paiement_ins BEFORE INSERT ON paiement FOR EACH ROW
BEGIN
  IF NOT (NEW.montant <=> (SELECT montant_net FROM facture WHERE num_facture = NEW.num_facture)) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RG4 : le paiement doit etre integral';
  END IF;
END//

CREATE TRIGGER trg_paiement_apres AFTER INSERT ON paiement FOR EACH ROW
BEGIN UPDATE facture SET statut = 'Payee' WHERE num_facture = NEW.num_facture; END//

-- RG5 : réception conforme et incrément du stock
CREATE PROCEDURE sp_valider_reception(IN p_rec VARCHAR(12), IN p_date DATE,
                                      IN p_cmd VARCHAR(12), IN p_mag VARCHAR(10))
BEGIN
  DECLARE v_statut VARCHAR(10);
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
  START TRANSACTION;
  SELECT statut INTO v_statut FROM commande_fournisseur WHERE num_commande = p_cmd FOR UPDATE;
  IF v_statut IS NULL OR v_statut <> 'Emise' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Commande introuvable ou non receptionnable';
  END IF;
  INSERT INTO reception VALUES (p_rec, p_date, p_cmd, p_mag);
  UPDATE ligne_commande SET quantite_recue = quantite WHERE num_commande = p_cmd;
  UPDATE produit p JOIN ligne_commande l USING (code_produit)
     SET p.stock = p.stock + l.quantite_recue WHERE l.num_commande = p_cmd;
  UPDATE commande_fournisseur SET statut = 'Recue' WHERE num_commande = p_cmd;
  COMMIT;
END//
DELIMITER ;
