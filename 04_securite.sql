-- Mots de passe à remplacer avant tout usage réel
DROP USER IF EXISTS 'ab_commercial'@'localhost';
CREATE USER 'ab_commercial'@'localhost' IDENTIFIED BY 'Cm!7vQ#2pLx9Rt' PASSWORD EXPIRE INTERVAL 180 DAY;
DROP USER IF EXISTS 'ab_magasinier'@'localhost';
CREATE USER 'ab_magasinier'@'localhost' IDENTIFIED BY 'Mg$4kZ!8nWd3Hs' PASSWORD EXPIRE INTERVAL 180 DAY;
DROP USER IF EXISTS 'ab_comptable'@'localhost';
CREATE USER 'ab_comptable'@'localhost' IDENTIFIED BY 'Cp#9sB@5yTe6Ju' PASSWORD EXPIRE INTERVAL 180 DAY;
DROP USER IF EXISTS 'ab_directeur'@'localhost';
CREATE USER 'ab_directeur'@'localhost' IDENTIFIED BY 'Dr@3fN$7qVa1Mk' PASSWORD EXPIRE INTERVAL 180 DAY;

-- Commercial
GRANT SELECT, INSERT, UPDATE, DELETE ON africa_business.client TO 'ab_commercial'@'localhost';
GRANT SELECT, INSERT ON africa_business.vente TO 'ab_commercial'@'localhost';
GRANT SELECT, INSERT, UPDATE, DELETE ON africa_business.ligne_vente TO 'ab_commercial'@'localhost';
GRANT SELECT ON africa_business.produit TO 'ab_commercial'@'localhost';
GRANT SELECT ON africa_business.facture TO 'ab_commercial'@'localhost';
GRANT EXECUTE ON PROCEDURE africa_business.sp_valider_vente TO 'ab_commercial'@'localhost';
GRANT EXECUTE ON PROCEDURE africa_business.sp_annuler_vente TO 'ab_commercial'@'localhost';

-- Magasinier
GRANT SELECT, INSERT, DELETE, UPDATE (designation, categorie, prix_vente, seuil_critique) ON africa_business.produit TO 'ab_magasinier'@'localhost';
GRANT SELECT ON africa_business.commande_fournisseur TO 'ab_magasinier'@'localhost';
GRANT SELECT ON africa_business.ligne_commande TO 'ab_magasinier'@'localhost';
GRANT SELECT ON africa_business.reception TO 'ab_magasinier'@'localhost';
GRANT SELECT ON africa_business.fournisseur TO 'ab_magasinier'@'localhost';
GRANT EXECUTE ON PROCEDURE africa_business.sp_valider_reception TO 'ab_magasinier'@'localhost';

-- Comptable
GRANT SELECT ON africa_business.facture TO 'ab_comptable'@'localhost';
GRANT SELECT ON africa_business.vente TO 'ab_comptable'@'localhost';
GRANT SELECT ON africa_business.ligne_vente TO 'ab_comptable'@'localhost';
GRANT SELECT ON africa_business.client TO 'ab_comptable'@'localhost';
GRANT SELECT ON africa_business.produit TO 'ab_comptable'@'localhost';
GRANT SELECT, INSERT ON africa_business.paiement TO 'ab_comptable'@'localhost';

-- Directeur : lecture seule, sans la table des comptes
GRANT SELECT ON africa_business.employe TO 'ab_directeur'@'localhost';
GRANT SELECT ON africa_business.client TO 'ab_directeur'@'localhost';
GRANT SELECT ON africa_business.produit TO 'ab_directeur'@'localhost';
GRANT SELECT ON africa_business.fournisseur TO 'ab_directeur'@'localhost';
GRANT SELECT ON africa_business.fournir TO 'ab_directeur'@'localhost';
GRANT SELECT ON africa_business.vente TO 'ab_directeur'@'localhost';
GRANT SELECT ON africa_business.ligne_vente TO 'ab_directeur'@'localhost';
GRANT SELECT ON africa_business.facture TO 'ab_directeur'@'localhost';
GRANT SELECT ON africa_business.paiement TO 'ab_directeur'@'localhost';
GRANT SELECT ON africa_business.commande_fournisseur TO 'ab_directeur'@'localhost';
GRANT SELECT ON africa_business.ligne_commande TO 'ab_directeur'@'localhost';
GRANT SELECT ON africa_business.reception TO 'ab_directeur'@'localhost';
