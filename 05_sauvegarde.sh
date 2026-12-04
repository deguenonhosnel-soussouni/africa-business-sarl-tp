#!/bin/sh
set -e
# 1. Sauvegarde complète (structure, données, procédures, déclencheurs)
mysqldump -u root -p --single-transaction --routines --triggers --events africa_business > africa_business.sql
# 2. Restauration dans une nouvelle base
mysql -u root -p -e "CREATE DATABASE africa_business_test CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"
mysql -u root -p africa_business_test < africa_business.sql
# 3. Contrôle : les sommes de contrôle doivent être identiques
for b in africa_business africa_business_test; do
  mysql -u root -p -e "CHECKSUM TABLE $b.produit, $b.vente, $b.facture, $b.paiement;"
done
