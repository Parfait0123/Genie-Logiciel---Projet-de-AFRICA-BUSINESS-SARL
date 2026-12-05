-- Exemples pedagogiques INSERT / SELECT / UPDATE / DELETE.
-- Le code client CL-TEST est reserve a cet exemple et peut etre rejoue apres nettoyage.
USE africa_business;

-- CREATE / INSERT
INSERT INTO client (code_client, type_client, nom, prenoms, telephone, email, adresse)
VALUES ('CL-TEST', 'PARTICULIER', 'Client', 'Test', '000000000', 'test@example.test', 'Adresse de test');

-- READ / SELECT
SELECT * FROM client WHERE code_client = 'CL-TEST';

-- UPDATE
UPDATE client
SET telephone = '000000099', adresse = 'Nouvelle adresse de test'
WHERE code_client = 'CL-TEST';

-- DELETE : limite a la ligne de demonstration. Une suppression est bloquee si le client
-- a deja des ventes referencees, conformement a la cle etrangere.
DELETE FROM client WHERE code_client = 'CL-TEST';
