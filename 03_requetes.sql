USE africa_business;
-- R01 : les 5 produits les plus vendus (en quantité)
SELECT p.code_produit, p.designation, SUM(l.quantite) AS quantite_vendue
FROM ligne_vente l JOIN vente v USING (num_vente) JOIN produit p USING (code_produit)
WHERE v.statut = 'Validee'
GROUP BY p.code_produit, p.designation
ORDER BY quantite_vendue DESC, p.code_produit LIMIT 5;

-- R02 : les clients ayant effectué moins de 3 achats (y compris aucun)
SELECT c.code_client, COALESCE(c.raison_sociale, CONCAT(c.nom,' ',c.prenoms)) AS client,
       COUNT(v.num_vente) AS nb_achats
FROM client c LEFT JOIN vente v ON v.code_client = c.code_client AND v.statut = 'Validee'
GROUP BY c.code_client, client HAVING COUNT(v.num_vente) < 3
ORDER BY nb_achats, c.code_client;

-- R03 : volume total des ventes par commercial (toutes factures)
SELECT e.matricule, e.nom, e.prenoms, COUNT(f.num_facture) AS nb_factures,
       SUM(f.montant_net) AS volume_total
FROM employe e JOIN vente v ON v.matricule_commercial = e.matricule
JOIN facture f USING (num_vente)
GROUP BY e.matricule, e.nom, e.prenoms ORDER BY volume_total DESC;

-- R04 : liste complète des fournisseurs
SELECT * FROM fournisseur ORDER BY raison_sociale;

-- R05 : produits jamais vendus
SELECT p.code_produit, p.designation FROM produit p
WHERE NOT EXISTS (SELECT 1 FROM ligne_vente l JOIN vente v USING (num_vente)
                  WHERE l.code_produit = p.code_produit AND v.statut = 'Validee');

-- R06 : factures impayées
SELECT num_facture, date_facture, montant_net, num_vente
FROM facture WHERE statut = 'Impayee' ORDER BY date_facture;

-- R07 : montant total des paiements encaissés
SELECT COALESCE(SUM(montant),0) AS total_encaisse FROM paiement;

-- R08 : ventes réalisées entre deux dates
SET @debut = '2026-10-01', @fin = '2026-10-31';
SELECT num_vente, date_vente, code_client, matricule_commercial, montant_total
FROM vente WHERE statut = 'Validee' AND date_vente BETWEEN @debut AND @fin
ORDER BY date_vente;

-- R09 : meilleur client selon le montant total de ses achats
SELECT c.code_client, COALESCE(c.raison_sociale, CONCAT(c.nom,' ',c.prenoms)) AS client,
       SUM(v.montant_total) AS total_achats
FROM client c JOIN vente v USING (code_client)
WHERE v.statut = 'Validee'
GROUP BY c.code_client, client ORDER BY total_achats DESC LIMIT 1;

-- R10 : chiffre d'affaires réellement encaissé par commercial
SELECT e.matricule, e.nom, e.prenoms, SUM(p.montant) AS ca_encaisse
FROM employe e JOIN vente v ON v.matricule_commercial = e.matricule
JOIN facture f USING (num_vente) JOIN paiement p USING (num_facture)
WHERE f.statut = 'Payee'
GROUP BY e.matricule, e.nom, e.prenoms ORDER BY ca_encaisse DESC;
