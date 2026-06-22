CREATE DATABASE IF NOT EXISTS db_coma_bem
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE db_coma_bem;

-- ------------------------------------------------------------
-- 2. DDL – CRIAÇÃO DAS TABELAS
-- ------------------------------------------------------------

CREATE TABLE IF NOT EXISTS restaurante (
  id             INT           NOT NULL AUTO_INCREMENT,
  nome           VARCHAR(120)  NOT NULL,
  latitude       DECIMAL(10,7) NOT NULL,
  longitude      DECIMAL(10,7) NOT NULL,
  tipo_culinaria VARCHAR(80)   NOT NULL,
  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS prato (
  id              INT           NOT NULL AUTO_INCREMENT,
  restaurante_id  INT           NOT NULL,
  nome            VARCHAR(120)  NOT NULL,
  foto_url        VARCHAR(255)      NULL,
  ranking         TINYINT       NOT NULL DEFAULT 1,
  recomendacoes   TEXT              NULL,
  PRIMARY KEY (id),
  CONSTRAINT fk_prato_restaurante
    FOREIGN KEY (restaurante_id)
    REFERENCES restaurante (id)
    ON DELETE CASCADE
    ON UPDATE CASCADE,
  CONSTRAINT chk_ranking CHECK (ranking BETWEEN 1 AND 5)
);


INSERT INTO restaurante (nome, latitude, longitude, tipo_culinaria) VALUES
  ('Sakura Sushi',        -23.9618, -46.3322, 'Japonesa'),
  ('Trattoria Bella',     -23.9570, -46.3290, 'Italiana'),
  ('Maison Française',    -23.9650, -46.3400, 'Francesa');

INSERT INTO prato (restaurante_id, nome, foto_url, ranking, recomendacoes) VALUES
  (1, 'Temaki de Salmão',    'https://exemplo.com/fotos/temaki.jpg',      5, 'Perfeito! Salmão fresco e arroz no ponto.'),
  (1, 'Uramaki Philadelphia','https://exemplo.com/fotos/uramaki.jpg',     4, 'Muito bom, combinação clássica.'),
  (2, 'Risoto de Funghi',    'https://exemplo.com/fotos/risoto.jpg',      5, 'O melhor risoto que já comi em Santos.'),
  (2, 'Fettuccine Alfredo',  'https://exemplo.com/fotos/fettuccine.jpg',  3, 'Bom, mas poderia ter mais sabor.'),
  (3, 'Coq au Vin',          'https://exemplo.com/fotos/coqauvin.jpg',    5, 'Autêntico! Digno de bistrô parisiense.'),
  (3, 'Crème Brûlée',        'https://exemplo.com/fotos/creme.jpg',       4, 'Sobremesa impecável, levemente caramelizada.');


SELECT * FROM restaurante;

-- 4.2 Todos os pratos com nome do restaurante
SELECT
  p.id            AS prato_id,
  r.nome          AS restaurante,
  r.tipo_culinaria,
  p.nome          AS prato,
  p.ranking,
  p.recomendacoes
FROM prato p
INNER JOIN restaurante r ON r.id = p.restaurante_id
ORDER BY r.nome, p.ranking DESC;

-- 4.3 Pratos com ranking >= 4
SELECT
  r.nome AS restaurante,
  p.nome AS prato,
  p.ranking
FROM prato p
INNER JOIN restaurante r ON r.id = p.restaurante_id
WHERE p.ranking >= 4
ORDER BY p.ranking DESC;

-- 4.4 Média de ranking por restaurante
SELECT
  r.nome          AS restaurante,
  ROUND(AVG(p.ranking), 2) AS media_ranking
FROM prato p
INNER JOIN restaurante r ON r.id = p.restaurante_id
GROUP BY r.id, r.nome
ORDER BY media_ranking DESC;

-- 4.5 Restaurantes por tipo de culinária
SELECT tipo_culinaria, COUNT(*) AS total
FROM restaurante
GROUP BY tipo_culinaria;


-- Atualiza o ranking do Temaki de Salmão para 4
UPDATE prato
SET ranking = 4,
    recomendacoes = 'Ótimo, mas o arroz estava um pouco frio dessa vez.'
WHERE id = 1;

-- Corrige o nome do restaurante francês
UPDATE restaurante
SET nome = 'La Maison Française'
WHERE id = 3;


-- Remove um prato específico
DELETE FROM prato WHERE id = 4;

-- (Exemplo) Remove um restaurante — cascateia e exclui seus pratos também
-- DELETE FROM restaurante WHERE id = 3;


-- 7.1 Usuário administrador (acesso total)
CREATE USER IF NOT EXISTS 'adm_comabem'@'localhost'
  IDENTIFIED BY 'Admin@C0maBem!';

GRANT ALL PRIVILEGES ON db_coma_bem.* TO 'adm_comabem'@'localhost';

-- 7.2 Usuário gerente (leitura + escrita, sem DROP/ALTER)
CREATE USER IF NOT EXISTS 'gerente_comabem'@'localhost'
  IDENTIFIED BY 'Gerente@C0maBem!';

GRANT SELECT, INSERT, UPDATE, DELETE
  ON db_coma_bem.*
  TO 'gerente_comabem'@'localhost';

-- 7.3 Usuário leitura (somente consultas – ex.: app de cardápio público)
CREATE USER IF NOT EXISTS 'leitor_comabem'@'localhost'
  IDENTIFIED BY 'Leitor@C0maBem!';

GRANT SELECT
  ON db_coma_bem.*
  TO 'leitor_comabem'@'localhost';

-- Aplica as permissões imediatamente
FLUSH PRIVILEGES;

-- ------------------------------------------------------------
-- 8. VERIFICAÇÃO DE PERMISSÕES
-- ------------------------------------------------------------

SHOW GRANTS FOR 'adm_comabem'@'localhost';
SHOW GRANTS FOR 'gerente_comabem'@'localhost';
SHOW GRANTS FOR 'leitor_comabem'@'localhost';

