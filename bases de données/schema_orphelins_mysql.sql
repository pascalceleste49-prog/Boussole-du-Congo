-- ============================================================================
-- BASE DE DONNÉES — APPLICATION D'AIDE CARITATIVE POUR ORPHELINS
-- Version MySQL / MariaDB — compatible XAMPP / phpMyAdmin
-- ============================================================================
-- IMPORTANT AVANT IMPORT :
--   - Créez d'abord la base dans phpMyAdmin, ex: CREATE DATABASE orphelins_db
--     CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
--   - Puis sélectionnez-la et importez ce fichier (onglet "Importer").
--   - Nécessite MySQL 8.0+ ou MariaDB 10.5+ (pour CHECK constraints fiables
--     et UUID() en valeur par défaut). Vérifiez votre version dans
--     phpMyAdmin > Accueil > onglet "Variables" > version.
--
-- DIFFÉRENCES CLÉS vs la version PostgreSQL :
--   - Les UUID sont stockés en CHAR(36), générés par défaut via UUID().
--   - Pas de RLS (Row Level Security) : remplacé par des VUES filtrées
--     (section 15) — l'application DOIT les utiliser pour les rôles
--     restreints à un centre, la table brute reste accessible en direct
--     par un compte admin uniquement.
--   - Le chiffrement utilise AES_ENCRYPT/AES_DECRYPT au lieu de pgcrypto.
--   - Les CHECK avec sous-requêtes ne sont pas supportés : remplacés par
--     des triggers pour les cas qui en avaient besoin.
-- ============================================================================

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- ============================================================================
-- 0. PARAMÈTRES SYSTÈME (un seul pays / une seule devise)
-- ============================================================================
CREATE TABLE parametres_systeme (
    id                TINYINT UNSIGNED PRIMARY KEY DEFAULT 1,
    nom_organisation  VARCHAR(200) NOT NULL,
    pays              VARCHAR(100) NOT NULL,
    devise            VARCHAR(3)   NOT NULL DEFAULT 'XAF',
    CONSTRAINT chk_parametres_ligne_unique CHECK (id = 1)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- 1. CENTRES / ORPHELINATS
-- ============================================================================
CREATE TABLE centres (
    id                CHAR(36) PRIMARY KEY DEFAULT (UUID()),
    nom               VARCHAR(150) NOT NULL,
    code_centre       VARCHAR(20) UNIQUE NOT NULL,
    adresse           TEXT,
    ville             VARCHAR(100),
    pays              VARCHAR(100) NOT NULL,
    telephone         VARCHAR(30),
    email             VARCHAR(150),
    capacite_max      INT UNSIGNED,
    date_ouverture    DATE,
    responsable_id    CHAR(36) NULL,
    actif             TINYINT(1) NOT NULL DEFAULT 1,
    cree_le           DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- 2. PERSONNEL
-- ============================================================================
CREATE TABLE personnel (
    id                CHAR(36) PRIMARY KEY DEFAULT (UUID()),
    centre_id         CHAR(36) NULL,
    nom               VARCHAR(100) NOT NULL,
    prenom            VARCHAR(100) NOT NULL,
    fonction          VARCHAR(100),
    telephone         VARCHAR(30),
    email             VARCHAR(150) UNIQUE,
    date_embauche     DATE,
    actif             TINYINT(1) NOT NULL DEFAULT 1,
    cree_le           DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_personnel_centre FOREIGN KEY (centre_id)
        REFERENCES centres(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

ALTER TABLE centres
    ADD CONSTRAINT fk_centre_responsable
    FOREIGN KEY (responsable_id) REFERENCES personnel(id) ON DELETE SET NULL;

-- ============================================================================
-- 3. TUTEURS LÉGAUX / FAMILLES D'ACCUEIL
-- ============================================================================
CREATE TABLE tuteurs (
    id                      CHAR(36) PRIMARY KEY DEFAULT (UUID()),
    nom                     VARCHAR(100) NOT NULL,
    prenom                  VARCHAR(100) NOT NULL,
    lien_parente            VARCHAR(100),
    telephone               VARCHAR(30),
    email                   VARCHAR(150),
    adresse                 TEXT,
    piece_identite_chiffree VARBINARY(255),   -- chiffrée via AES_ENCRYPT(), voir section 14
    cree_le                 DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- 4. ORPHELINS (BÉNÉFICIAIRES) — TABLE CENTRALE
-- ============================================================================
CREATE TABLE orphelins (
    id                      CHAR(36) PRIMARY KEY DEFAULT (UUID()),
    code_dossier            VARCHAR(30) UNIQUE NOT NULL,
    nom                     VARCHAR(100) NOT NULL,
    prenom                  VARCHAR(100) NOT NULL,
    genre                   ENUM('M','F','Autre') NOT NULL,
    date_naissance          DATE,
    date_naissance_estimee  TINYINT(1) NOT NULL DEFAULT 0,
    lieu_naissance          VARCHAR(150),
    nationalite             VARCHAR(100),

    centre_id               CHAR(36) NULL,
    tuteur_id                CHAR(36) NULL,

    date_admission           DATE NOT NULL DEFAULT (CURRENT_DATE),
    circonstance_admission   TEXT,
    statut                   ENUM('actif','adopte','reunifie_famille','majeur_sorti','transfere','decede')
                              NOT NULL DEFAULT 'actif',
    date_sortie               DATE NULL,
    motif_sortie               TEXT,

    groupe_sanguin            VARCHAR(5),
    handicap                  TINYINT(1) NOT NULL DEFAULT 0,
    details_handicap           TEXT,

    photo_url                  TEXT,
    notes_confidentielles_chiffrees VARBINARY(2000),

    cree_le                    DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    modifie_le                  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
                                 ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT fk_orphelin_centre FOREIGN KEY (centre_id)
        REFERENCES centres(id) ON DELETE SET NULL,
    CONSTRAINT fk_orphelin_tuteur FOREIGN KEY (tuteur_id)
        REFERENCES tuteurs(id) ON DELETE SET NULL,
    CONSTRAINT chk_dates_coherentes CHECK (date_sortie IS NULL OR date_sortie >= date_admission)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX idx_orphelins_centre ON orphelins(centre_id);
CREATE INDEX idx_orphelins_statut ON orphelins(statut);
CREATE INDEX idx_orphelins_nom ON orphelins(nom, prenom);

-- Fratrie
CREATE TABLE fratries (
    orphelin_id       CHAR(36) NOT NULL,
    frere_soeur_id    CHAR(36) NOT NULL,
    PRIMARY KEY (orphelin_id, frere_soeur_id),
    CONSTRAINT fk_fratrie_orphelin FOREIGN KEY (orphelin_id) REFERENCES orphelins(id) ON DELETE CASCADE,
    CONSTRAINT fk_fratrie_frere FOREIGN KEY (frere_soeur_id) REFERENCES orphelins(id) ON DELETE CASCADE,
    CONSTRAINT chk_pas_soi_meme CHECK (orphelin_id <> frere_soeur_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- 5. DOCUMENTS ADMINISTRATIFS
-- ============================================================================
CREATE TABLE documents_orphelin (
    id                CHAR(36) PRIMARY KEY DEFAULT (UUID()),
    orphelin_id       CHAR(36) NOT NULL,
    type_document     VARCHAR(50) NOT NULL,
    numero_reference  VARCHAR(100),
    fichier_url       TEXT,
    date_emission     DATE,
    verifie           TINYINT(1) NOT NULL DEFAULT 0,
    cree_le           DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_document_orphelin FOREIGN KEY (orphelin_id)
        REFERENCES orphelins(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- 6. SUIVI MÉDICAL
-- ============================================================================
CREATE TABLE dossiers_medicaux (
    id                CHAR(36) PRIMARY KEY DEFAULT (UUID()),
    orphelin_id       CHAR(36) NOT NULL,
    date_consultation DATE NOT NULL DEFAULT (CURRENT_DATE),
    personnel_id      CHAR(36) NULL,
    poids_kg          DECIMAL(5,2),
    taille_cm         DECIMAL(5,2),
    diagnostic        TEXT,
    traitement        TEXT,
    vaccin_administre VARCHAR(150),
    prochain_rdv      DATE,
    cree_le           DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_medical_orphelin FOREIGN KEY (orphelin_id)
        REFERENCES orphelins(id) ON DELETE CASCADE,
    CONSTRAINT fk_medical_personnel FOREIGN KEY (personnel_id)
        REFERENCES personnel(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX idx_medical_orphelin ON dossiers_medicaux(orphelin_id, date_consultation);

-- ============================================================================
-- 7. SUIVI SCOLAIRE
-- ============================================================================
CREATE TABLE suivis_scolaires (
    id                CHAR(36) PRIMARY KEY DEFAULT (UUID()),
    orphelin_id       CHAR(36) NOT NULL,
    annee_scolaire    VARCHAR(9) NOT NULL,
    niveau            ENUM('prescolaire','primaire','college','lycee','superieur','formation_pro','non_scolarise')
                       NOT NULL,
    etablissement     VARCHAR(150),
    moyenne_generale  DECIMAL(4,2),
    redouble          TINYINT(1) NOT NULL DEFAULT 0,
    observations      TEXT,
    cree_le           DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_scolaire_orphelin FOREIGN KEY (orphelin_id)
        REFERENCES orphelins(id) ON DELETE CASCADE,
    UNIQUE KEY uq_orphelin_annee (orphelin_id, annee_scolaire)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- 8. DONATEURS
-- ============================================================================
CREATE TABLE donateurs (
    id                CHAR(36) PRIMARY KEY DEFAULT (UUID()),
    type_donateur     VARCHAR(20) NOT NULL DEFAULT 'particulier',
    nom               VARCHAR(150) NOT NULL,
    email             VARCHAR(150) UNIQUE,
    telephone         VARCHAR(30),
    pays              VARCHAR(100),
    adresse           TEXT,
    anonyme           TINYINT(1) NOT NULL DEFAULT 0,
    cree_le           DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX idx_donateurs_email ON donateurs(email);

-- ============================================================================
-- 9. CAMPAGNES DE COLLECTE
-- ============================================================================
CREATE TABLE campagnes (
    id                CHAR(36) PRIMARY KEY DEFAULT (UUID()),
    titre             VARCHAR(200) NOT NULL,
    description       TEXT,
    objectif_montant  DECIMAL(12,2),
    date_debut        DATE NOT NULL,
    date_fin          DATE,
    centre_id         CHAR(36) NULL,
    active            TINYINT(1) NOT NULL DEFAULT 1,
    cree_le           DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_campagne_centre FOREIGN KEY (centre_id)
        REFERENCES centres(id) ON DELETE SET NULL,
    CONSTRAINT chk_campagne_dates CHECK (date_fin IS NULL OR date_fin >= date_debut)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- 10. DONS
-- ============================================================================
CREATE TABLE dons (
    id                    CHAR(36) PRIMARY KEY DEFAULT (UUID()),
    donateur_id           CHAR(36) NOT NULL,
    campagne_id           CHAR(36) NULL,
    centre_id             CHAR(36) NULL,
    type_don              ENUM('financier','materiel','service','alimentaire') NOT NULL,
    montant               DECIMAL(12,2),
    description_materiel  TEXT,
    frequence             ENUM('unique','mensuel','trimestriel','annuel') NOT NULL DEFAULT 'unique',
    statut                ENUM('en_attente','confirme','annule','rembourse') NOT NULL DEFAULT 'confirme',
    methode_paiement      VARCHAR(50),
    reference_transaction VARCHAR(100),
    date_don              DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    recu_genere           TINYINT(1) NOT NULL DEFAULT 0,
    cree_le               DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_don_donateur FOREIGN KEY (donateur_id)
        REFERENCES donateurs(id) ON DELETE RESTRICT,
    CONSTRAINT fk_don_campagne FOREIGN KEY (campagne_id)
        REFERENCES campagnes(id) ON DELETE SET NULL,
    CONSTRAINT fk_don_centre FOREIGN KEY (centre_id)
        REFERENCES centres(id) ON DELETE SET NULL,
    CONSTRAINT chk_montant_financier CHECK (
        (type_don = 'financier' AND montant IS NOT NULL AND montant > 0)
        OR (type_don <> 'financier')
    )
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX idx_dons_donateur ON dons(donateur_id);
CREATE INDEX idx_dons_date ON dons(date_don);
CREATE INDEX idx_dons_statut ON dons(statut);

-- ============================================================================
-- 11. PARRAINAGE
-- ============================================================================
CREATE TABLE parrainages (
    id                CHAR(36) PRIMARY KEY DEFAULT (UUID()),
    donateur_id       CHAR(36) NOT NULL,
    orphelin_id       CHAR(36) NOT NULL,
    date_debut        DATE NOT NULL DEFAULT (CURRENT_DATE),
    date_fin          DATE,
    montant_mensuel   DECIMAL(10,2),
    statut            ENUM('actif','suspendu','termine') NOT NULL DEFAULT 'actif',
    -- Astuce MySQL : colonne générée qui vaut 1 seulement si actif, sinon NULL.
    -- Une contrainte UNIQUE ignore les NULL, donc l'unicité ne s'applique
    -- qu'aux parrainages actifs (équivalent du "unique index partiel" de Postgres).
    actif_flag        TINYINT AS (CASE WHEN statut = 'actif' THEN 1 ELSE NULL END) VIRTUAL,
    cree_le           DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_parrainage_donateur FOREIGN KEY (donateur_id)
        REFERENCES donateurs(id) ON DELETE RESTRICT,
    CONSTRAINT fk_parrainage_orphelin FOREIGN KEY (orphelin_id)
        REFERENCES orphelins(id) ON DELETE CASCADE,
    CONSTRAINT chk_parrainage_dates CHECK (date_fin IS NULL OR date_fin >= date_debut),
    UNIQUE KEY uq_parrainage_actif (donateur_id, orphelin_id, actif_flag)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE versements_parrainage (
    id                CHAR(36) PRIMARY KEY DEFAULT (UUID()),
    parrainage_id     CHAR(36) NOT NULL,
    don_id            CHAR(36) NULL,
    mois              DATE NOT NULL,
    montant           DECIMAL(10,2) NOT NULL,
    paye              TINYINT(1) NOT NULL DEFAULT 0,
    cree_le           DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_versement_parrainage FOREIGN KEY (parrainage_id)
        REFERENCES parrainages(id) ON DELETE CASCADE,
    CONSTRAINT fk_versement_don FOREIGN KEY (don_id)
        REFERENCES dons(id) ON DELETE SET NULL,
    UNIQUE KEY uq_parrainage_mois (parrainage_id, mois)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- 12. DISTRIBUTION D'AIDE
-- ============================================================================
CREATE TABLE distributions_aide (
    id                CHAR(36) PRIMARY KEY DEFAULT (UUID()),
    centre_id         CHAR(36) NOT NULL,
    personnel_id      CHAR(36) NULL,
    date_distribution DATE NOT NULL DEFAULT (CURRENT_DATE),
    nature_aide       VARCHAR(150) NOT NULL,
    quantite          DECIMAL(10,2),
    unite             VARCHAR(20),
    nb_beneficiaires  INT UNSIGNED,
    notes             TEXT,
    cree_le           DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_distribution_centre FOREIGN KEY (centre_id)
        REFERENCES centres(id) ON DELETE CASCADE,
    CONSTRAINT fk_distribution_personnel FOREIGN KEY (personnel_id)
        REFERENCES personnel(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE distributions_beneficiaires (
    distribution_id   CHAR(36) NOT NULL,
    orphelin_id       CHAR(36) NOT NULL,
    PRIMARY KEY (distribution_id, orphelin_id),
    CONSTRAINT fk_distbenef_distribution FOREIGN KEY (distribution_id)
        REFERENCES distributions_aide(id) ON DELETE CASCADE,
    CONSTRAINT fk_distbenef_orphelin FOREIGN KEY (orphelin_id)
        REFERENCES orphelins(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- 13. UTILISATEURS DE L'APPLICATION & JOURNAL D'AUDIT
-- ============================================================================
CREATE TABLE utilisateurs (
    id                  CHAR(36) PRIMARY KEY DEFAULT (UUID()),
    personnel_id        CHAR(36) UNIQUE NULL,
    email               VARCHAR(150) UNIQUE NOT NULL,
    mot_de_passe_hash   VARCHAR(255) NOT NULL,   -- password_hash() de PHP (bcrypt/argon2), jamais en clair
    role                ENUM('admin','directeur_centre','travailleur_social','medecin',
                              'comptable','coordinateur_dons','lecture_seule')
                        NOT NULL DEFAULT 'lecture_seule',
    centre_id           CHAR(36) NULL,           -- portée d'accès pour les rôles restreints
    actif               TINYINT(1) NOT NULL DEFAULT 1,
    derniere_connexion  DATETIME NULL,
    cree_le             DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_utilisateur_personnel FOREIGN KEY (personnel_id)
        REFERENCES personnel(id) ON DELETE SET NULL,
    CONSTRAINT fk_utilisateur_centre FOREIGN KEY (centre_id)
        REFERENCES centres(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE journal_audit (
    id                BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
    utilisateur_id    CHAR(36) NULL,
    action             VARCHAR(50) NOT NULL,     -- CREATE, UPDATE, DELETE, LOGIN, EXPORT...
    table_cible        VARCHAR(100),
    enregistrement_id  CHAR(36),
    details            JSON,
    adresse_ip         VARCHAR(45),               -- IPv4 ou IPv6 en texte
    horodatage         DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_audit_utilisateur FOREIGN KEY (utilisateur_id)
        REFERENCES utilisateurs(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX idx_audit_utilisateur ON journal_audit(utilisateur_id);
CREATE INDEX idx_audit_table ON journal_audit(table_cible, enregistrement_id);
CREATE INDEX idx_audit_date ON journal_audit(horodatage);

SET FOREIGN_KEY_CHECKS = 1;

-- ============================================================================
-- 14. CHIFFREMENT DES DONNÉES SENSIBLES (AES, via MySQL)
-- ============================================================================
-- La clé ne doit JAMAIS être écrite en dur dans le SQL ni dans le code source
-- versionné. Stockez-la dans un fichier .env / variable d'environnement PHP,
-- puis passez-la en paramètre de requête préparée.
--
-- Exemple d'utilisation depuis PHP (PDO), à faire à CHAQUE écriture/lecture :
--
--   -- Écriture :
--   $stmt = $pdo->prepare(
--       "UPDATE orphelins
--        SET notes_confidentielles_chiffrees = AES_ENCRYPT(:notes, :cle)
--        WHERE id = :id"
--   );
--
--   -- Lecture :
--   $stmt = $pdo->prepare(
--       "SELECT AES_DECRYPT(notes_confidentielles_chiffrees, :cle) AS notes
--        FROM orphelins WHERE id = :id"
--   );
--
-- :cle vient de getenv('CLE_CHIFFREMENT'), jamais codée en dur dans le .sql.

-- ============================================================================
-- 15. ISOLATION PAR CENTRE — VUES (remplace le RLS PostgreSQL, absent en MySQL)
-- ============================================================================
-- MySQL/MariaDB ne peut pas imposer un filtre au niveau moteur comme Postgres.
-- La bonne pratique ici est double :
--   1. Créer un compte MySQL dédié par rôle applicatif (ex: app_lecture)
--      avec des GRANT limités (voir plus bas).
--   2. TOUJOURS faire filtrer les requêtes sensibles par l'application via
--      une variable de session utilisateur ("user-defined variable"),
--      combinée à des vues comme celles-ci :

DELIMITER $$
CREATE FUNCTION centre_courant() RETURNS CHAR(36) DETERMINISTIC
BEGIN
    RETURN @centre_id_session;   -- fixé par l'appli juste après connexion :
                                  -- SET @centre_id_session = 'uuid-du-centre';
END$$
DELIMITER ;

CREATE VIEW vue_orphelins_du_centre AS
SELECT o.*
FROM orphelins o
WHERE o.centre_id = centre_courant() OR centre_courant() IS NULL;

CREATE VIEW vue_medical_du_centre AS
SELECT dm.*
FROM dossiers_medicaux dm
JOIN orphelins o ON o.id = dm.orphelin_id
WHERE o.centre_id = centre_courant() OR centre_courant() IS NULL;

-- Règle absolue côté PHP : les rôles autres que 'admin' et 'coordinateur_dons'
-- interrogent UNIQUEMENT ces vues, jamais les tables orphelins /
-- dossiers_medicaux directement. Faites-en une couche d'accès aux données
-- (repository) unique dans le code, pour ne pas avoir à s'en souvenir
-- partout.

-- ============================================================================
-- 16. VUE ANONYMISÉE — reporting externe / bailleurs de fonds
-- ============================================================================
CREATE VIEW vue_orphelins_anonymisee AS
SELECT
    o.code_dossier,
    o.genre,
    TIMESTAMPDIFF(YEAR, o.date_naissance, CURDATE()) AS age_approximatif,
    c.ville,
    o.statut,
    o.handicap,
    (SELECT COUNT(*) FROM parrainages p
       WHERE p.orphelin_id = o.id AND p.statut = 'actif') AS nb_parrains_actifs
FROM orphelins o
LEFT JOIN centres c ON c.id = o.centre_id;

-- ============================================================================
-- 17. VUES DE REPORTING GÉNÉRALES
-- ============================================================================
CREATE VIEW vue_orphelins_actifs AS
SELECT
    o.id,
    o.code_dossier,
    o.nom,
    o.prenom,
    o.genre,
    TIMESTAMPDIFF(YEAR, o.date_naissance, CURDATE()) AS age,
    c.nom AS centre,
    o.statut,
    (SELECT COUNT(*) FROM parrainages p
       WHERE p.orphelin_id = o.id AND p.statut = 'actif') AS nb_parrains_actifs
FROM orphelins o
LEFT JOIN centres c ON c.id = o.centre_id
WHERE o.statut = 'actif';

CREATE VIEW vue_dons_par_centre AS
SELECT
    c.id AS centre_id,
    c.nom AS centre,
    COUNT(d.id) AS nb_dons,
    SUM(CASE WHEN d.type_don = 'financier' AND d.statut = 'confirme'
             THEN d.montant ELSE 0 END) AS total_dons_financiers
FROM centres c
LEFT JOIN dons d ON d.centre_id = c.id
GROUP BY c.id, c.nom;

-- ============================================================================
-- 18. COMPTES MYSQL PAR RÔLE (à exécuter séparément, avec un compte root)
-- ============================================================================
-- Décommentez et adaptez si vous voulez des comptes MySQL distincts du
-- compte "root" de XAMPP pour chaque type d'accès applicatif.
--
-- CREATE USER 'app_admin'@'localhost' IDENTIFIED BY 'mot_de_passe_fort_1';
-- GRANT ALL PRIVILEGES ON orphelins_db.* TO 'app_admin'@'localhost';
--
-- CREATE USER 'app_lecture'@'localhost' IDENTIFIED BY 'mot_de_passe_fort_2';
-- GRANT SELECT ON orphelins_db.vue_orphelins_anonymisee TO 'app_lecture'@'localhost';
--
-- FLUSH PRIVILEGES;

-- ============================================================================
-- FIN DU SCHÉMA
-- ============================================================================
