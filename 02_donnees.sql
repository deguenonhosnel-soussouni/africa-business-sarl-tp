USE africa_business;

INSERT INTO employe VALUES
('EMP001','AGOSSOU','Marius','Cotonou, Akpakpa','0190000001','Directeur général'),
('EMP002','HOUNKPE','Carine','Cotonou, Fidjrossè','0190000002','Commercial'),
('EMP003','DOSSOU','Fabrice','Abomey-Calavi','0190000003','Commercial'),
('EMP004','ADJOVI','Prisca','Cotonou, Gbégamey','0190000004','Commercial'),
('EMP005','KOUDJO','Serge','Porto-Novo','0190000005','Responsable achats'),
('EMP006','TOSSOU','Brice','Abomey-Calavi','0190000006','Magasinier'),
('EMP007','AHOUANSOU','Nadia','Cotonou, Cadjèhoun','0190000007','Comptable'),
('EMP008','GBAGUIDI','Estelle','Cotonou, Zogbo','0190000008','Responsable RH');

-- Hachages calculés ici à titre de test ; l'application utilisera bcrypt
INSERT INTO compte VALUES
('magossou',SHA2(UUID(),256),'Directeur',TRUE,'EMP001'),
('chounkpe',SHA2(UUID(),256),'Commercial',TRUE,'EMP002'),
('fdossou',SHA2(UUID(),256),'Commercial',TRUE,'EMP003'),
('padjovi',SHA2(UUID(),256),'Commercial',TRUE,'EMP004'),
('skoudjo',SHA2(UUID(),256),'Achats',TRUE,'EMP005'),
('btossou',SHA2(UUID(),256),'Magasinier',TRUE,'EMP006'),
('nahouansou',SHA2(UUID(),256),'Comptable',TRUE,'EMP007'),
('egbaguidi',SHA2(UUID(),256),'RH',TRUE,'EMP008');

INSERT INTO client VALUES
('CL001',NULL,NULL,'Cabinet Le Savoir','Cotonou, Haie Vive','0197000001','contact@lesavoir.example'),
('CL002','SOGLO','Armel',NULL,'Cotonou, Vèdoko','0197000002','armel.soglo@mail.example'),
('CL003',NULL,NULL,'Complexe Scolaire La Réussite','Abomey-Calavi','0197000003','direction@reussite.example'),
('CL004','ZINSOU','Mireille',NULL,'Porto-Novo','0197000004',NULL),
('CL005',NULL,NULL,'ONG Espoir Vert','Parakou','0197000005','info@espoirvert.example'),
('CL006','BIO','Rachidi',NULL,'Cotonou, Jéricho','0197000006',NULL);

INSERT INTO produit VALUES
('PR001','Ordinateur portable 15 pouces','Informatique',350000,25,5),
('PR002','Souris sans fil','Accessoires',6500,80,15),
('PR003','Clavier USB','Accessoires',8000,40,10),
('PR004','Imprimante laser','Impression',145000,5,3),
('PR005','Cartouche de toner','Consommables',32000,12,8),
('PR006','Écran 24 pouces','Informatique',95000,15,4),
('PR007','Clé USB 64 Go','Stockage',7000,60,20),
('PR008','Onduleur 1000 VA','Énergie',78000,5,3),
('PR009','Destructeur de documents','Bureautique',65000,5,2),
('PR010','Vidéoprojecteur','Bureautique',280000,4,2);

INSERT INTO fournisseur VALUES
('FR001','TechDistrib Bénin','Cotonou, Ganhi','0195000001','ventes@techdistrib.example'),
('FR002','Bureau Plus','Cotonou, Dantokpa','0195000002','contact@bureauplus.example'),
('FR003','Informatique Import','Porto-Novo','0195000003',NULL);

INSERT INTO fournir VALUES
('PR001','FR001',290000),
('PR001','FR003',295000),
('PR002','FR001',4000),
('PR002','FR002',4200),
('PR003','FR002',5500),
('PR004','FR003',115000),
('PR005','FR002',22000),
('PR005','FR003',23000),
('PR006','FR001',72000),
('PR007','FR001',4500),
('PR008','FR003',58000),
('PR009','FR002',47000),
('PR010','FR001',220000);

INSERT INTO vente (num_vente,date_vente,code_client,matricule_commercial) VALUES ('V001','2026-09-04','CL001','EMP002');
INSERT INTO ligne_vente (num_vente,code_produit,quantite,prix_unitaire) VALUES ('V001','PR001',3,350000);
INSERT INTO ligne_vente (num_vente,code_produit,quantite,prix_unitaire) VALUES ('V001','PR002',5,6500);
CALL sp_valider_vente('V001');
SELECT montant_net INTO @m FROM facture WHERE num_vente='V001';
INSERT INTO paiement VALUES ('PAY001','2026-09-04',@m,'Mobile Money','F-V001','EMP007');

INSERT INTO vente (num_vente,date_vente,code_client,matricule_commercial) VALUES ('V002','2026-09-15','CL002','EMP003');
INSERT INTO ligne_vente (num_vente,code_produit,quantite,prix_unitaire) VALUES ('V002','PR007',2,7000);
INSERT INTO ligne_vente (num_vente,code_produit,quantite,prix_unitaire) VALUES ('V002','PR003',1,8000);
CALL sp_valider_vente('V002');
SELECT montant_net INTO @m FROM facture WHERE num_vente='V002';
INSERT INTO paiement VALUES ('PAY002','2026-09-15',@m,'Virement','F-V002','EMP007');

INSERT INTO vente (num_vente,date_vente,code_client,matricule_commercial) VALUES ('V003','2026-09-28','CL003','EMP002');
INSERT INTO ligne_vente (num_vente,code_produit,quantite,prix_unitaire) VALUES ('V003','PR001',5,350000);
INSERT INTO ligne_vente (num_vente,code_produit,quantite,prix_unitaire) VALUES ('V003','PR004',2,145000);
INSERT INTO ligne_vente (num_vente,code_produit,quantite,prix_unitaire) VALUES ('V003','PR002',10,6500);
CALL sp_valider_vente('V003');
SELECT montant_net INTO @m FROM facture WHERE num_vente='V003';
INSERT INTO paiement VALUES ('PAY003','2026-10-05',@m,'Chèque','F-V003','EMP007');

INSERT INTO vente (num_vente,date_vente,code_client,matricule_commercial) VALUES ('V004','2026-10-06','CL001','EMP004');
INSERT INTO ligne_vente (num_vente,code_produit,quantite,prix_unitaire) VALUES ('V004','PR005',6,32000);
INSERT INTO ligne_vente (num_vente,code_produit,quantite,prix_unitaire) VALUES ('V004','PR006',2,95000);
CALL sp_valider_vente('V004');
SELECT montant_net INTO @m FROM facture WHERE num_vente='V004';
INSERT INTO paiement VALUES ('PAY004','2026-10-06',@m,'Espèces','F-V004','EMP007');

INSERT INTO vente (num_vente,date_vente,code_client,matricule_commercial) VALUES ('V005','2026-10-19','CL005','EMP003');
INSERT INTO ligne_vente (num_vente,code_produit,quantite,prix_unitaire) VALUES ('V005','PR008',2,78000);
INSERT INTO ligne_vente (num_vente,code_produit,quantite,prix_unitaire) VALUES ('V005','PR001',2,350000);
CALL sp_valider_vente('V005');

INSERT INTO vente (num_vente,date_vente,code_client,matricule_commercial) VALUES ('V006','2026-11-03','CL001','EMP002');
INSERT INTO ligne_vente (num_vente,code_produit,quantite,prix_unitaire) VALUES ('V006','PR002',12,6500);
INSERT INTO ligne_vente (num_vente,code_produit,quantite,prix_unitaire) VALUES ('V006','PR007',10,7000);
CALL sp_valider_vente('V006');
SELECT montant_net INTO @m FROM facture WHERE num_vente='V006';
INSERT INTO paiement VALUES ('PAY005','2026-11-10',@m,'Mobile Money','F-V006','EMP007');

INSERT INTO vente (num_vente,date_vente,code_client,matricule_commercial) VALUES ('V007','2026-11-12','CL004','EMP004');
INSERT INTO ligne_vente (num_vente,code_produit,quantite,prix_unitaire) VALUES ('V007','PR003',2,8000);
CALL sp_valider_vente('V007');
SELECT montant_net INTO @m FROM facture WHERE num_vente='V007';
INSERT INTO paiement VALUES ('PAY006','2026-11-12',@m,'Virement','F-V007','EMP007');

INSERT INTO vente (num_vente,date_vente,code_client,matricule_commercial) VALUES ('V008','2026-11-21','CL003','EMP003');
INSERT INTO ligne_vente (num_vente,code_produit,quantite,prix_unitaire) VALUES ('V008','PR006',4,95000);
INSERT INTO ligne_vente (num_vente,code_produit,quantite,prix_unitaire) VALUES ('V008','PR002',8,6500);
CALL sp_valider_vente('V008');

INSERT INTO vente (num_vente,date_vente,code_client,matricule_commercial) VALUES ('V009','2026-11-30','CL001','EMP002');
INSERT INTO ligne_vente (num_vente,code_produit,quantite,prix_unitaire) VALUES ('V009','PR004',1,145000);
INSERT INTO ligne_vente (num_vente,code_produit,quantite,prix_unitaire) VALUES ('V009','PR005',3,32000);
CALL sp_valider_vente('V009');

-- Approvisionnement (RG5) : une commande reçue, une en cours
INSERT INTO commande_fournisseur (num_commande,date_commande,code_fournisseur,matricule_acheteur) VALUES
('CF001','2026-10-08','FR002','EMP005'),('CF002','2026-12-01','FR003','EMP005');
INSERT INTO ligne_commande (num_commande,code_produit,quantite,prix_achat) VALUES
('CF001','PR005',10,22000),('CF002','PR004',8,115000),('CF002','PR008',10,58000);
CALL sp_valider_reception('REC001','2026-10-13','CF001','EMP006');
