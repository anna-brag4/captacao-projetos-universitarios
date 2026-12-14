CREATE DATABASE IF NOT EXISTS captacao_projetos;

USE captacao_projetos;

-- ---------------------------------------------------------------------
-- 1. Tabelas sem dependência
-- ---------------------------------------------------------------------

CREATE TABLE departamento (
  id_departamento INT PRIMARY KEY,
  nome VARCHAR(255) NOT NULL,
  sigla VARCHAR(20) NOT NULL
);

CREATE TABLE area (
  id_area INT PRIMARY KEY,
  nome VARCHAR(255) NOT NULL,
  descricao TEXT
);

CREATE TABLE expertise (
  id_expertise INT PRIMARY KEY,
  nome VARCHAR(255) NOT NULL,
  descricao TEXT
);

CREATE TABLE setor_industrial (
  id_setor INT PRIMARY KEY,
  nome VARCHAR(255) NOT NULL,
  descricao TEXT
);

CREATE TABLE empresa (
  cnpj VARCHAR(14) PRIMARY KEY,
  nome VARCHAR(255) NOT NULL,
  contato VARCHAR(255),
  area_de_atuacao VARCHAR(255)
);

-- ---------------------------------------------------------------------
-- 2. Tabelas com FK para as anteriores
-- ---------------------------------------------------------------------

CREATE TABLE docente (
  siape INT PRIMARY KEY,
  id_departamento INT NOT NULL,
  nome VARCHAR(255) NOT NULL,
  email VARCHAR(255) NOT NULL,
  curriculo_resumido VARCHAR(255) NOT NULL,
  CONSTRAINT fk_docente_departamento
    FOREIGN KEY (id_departamento) REFERENCES departamento (id_departamento)
);

CREATE TABLE desafio_oportunidade (
  id_desafio INT PRIMARY KEY,
  id_setor INT NOT NULL,
  titulo VARCHAR(255) NOT NULL,
  descricao TEXT NOT NULL,
  tipo VARCHAR(50) NOT NULL,
  prioridade ENUM('Alta', 'Media', 'Baixa') NOT NULL,
  situacao ENUM('Aberto', 'Em andamento', 'Concluida', 'Cancelada') NOT NULL,
  data_identificacao DATE NOT NULL,
  CONSTRAINT fk_desafio_setor
    FOREIGN KEY (id_setor) REFERENCES setor_industrial (id_setor)
);

CREATE TABLE projeto (
  id_projeto INT PRIMARY KEY,
  siape_coordenador INT NULL, -- nula: coordenador é opcional (0,1)
  titulo VARCHAR(255) NOT NULL,
  descricao TEXT,
  objetivos TEXT,
  periodo VARCHAR(100),
  resultados TEXT,
  situacao ENUM('Planejado', 'Em andamento', 'Concluido', 'Cancelado') NOT NULL,
  CONSTRAINT fk_projeto_coordenador
    FOREIGN KEY (siape_coordenador) REFERENCES docente (siape)
);

-- ---------------------------------------------------------------------
-- 3. Atributos multivalorados
-- ---------------------------------------------------------------------

CREATE TABLE area_palavra_chave (
  id_area INT NOT NULL,
  palavra_chave VARCHAR(100) NOT NULL,
  PRIMARY KEY (id_area, palavra_chave),
  CONSTRAINT fk_apc_area
    FOREIGN KEY (id_area) REFERENCES area (id_area)
);

CREATE TABLE expertise_palavra_chave (
  id_expertise INT NOT NULL,
  palavra_chave VARCHAR(100) NOT NULL,
  PRIMARY KEY (id_expertise, palavra_chave),
  CONSTRAINT fk_epc_expertise
    FOREIGN KEY (id_expertise) REFERENCES expertise (id_expertise)
);

CREATE TABLE setor_area_atuacao (
  id_setor INT NOT NULL,
  area_de_atuacao VARCHAR(255) NOT NULL,
  PRIMARY KEY (id_setor, area_de_atuacao),
  CONSTRAINT fk_saa_setor
    FOREIGN KEY (id_setor) REFERENCES setor_industrial (id_setor)
);

-- ---------------------------------------------------------------------
-- 4. Relacionamentos N:N
-- ---------------------------------------------------------------------

-- Apresenta (Docente x Expertise)
CREATE TABLE docente_expertise (
  siape INT NOT NULL,
  id_expertise INT NOT NULL,
  nivel_proficiencia VARCHAR(50),
  PRIMARY KEY (siape, id_expertise),
  CONSTRAINT fk_de_docente
    FOREIGN KEY (siape) REFERENCES docente (siape),
  CONSTRAINT fk_de_expertise
    FOREIGN KEY (id_expertise) REFERENCES expertise (id_expertise)
);

-- Abrange (Expertise x Área)
CREATE TABLE expertise_area (
  id_expertise INT NOT NULL,
  id_area INT NOT NULL,
  PRIMARY KEY (id_expertise, id_area),
  CONSTRAINT fk_ea_expertise
    FOREIGN KEY (id_expertise) REFERENCES expertise (id_expertise),
  CONSTRAINT fk_ea_area
    FOREIGN KEY (id_area) REFERENCES area (id_area)
);

-- Orienta (Docente x Projeto)
CREATE TABLE docente_projeto (
  siape INT NOT NULL,
  id_projeto INT NOT NULL,
  PRIMARY KEY (siape, id_projeto),
  CONSTRAINT fk_dp_docente
    FOREIGN KEY (siape) REFERENCES docente (siape),
  CONSTRAINT fk_dp_projeto
    FOREIGN KEY (id_projeto) REFERENCES projeto (id_projeto)
);

-- Projeto envolve Área
CREATE TABLE projeto_area (
  id_projeto INT NOT NULL,
  id_area INT NOT NULL,
  PRIMARY KEY (id_projeto, id_area),
  CONSTRAINT fk_pa_projeto
    FOREIGN KEY (id_projeto) REFERENCES projeto (id_projeto),
  CONSTRAINT fk_pa_area
    FOREIGN KEY (id_area) REFERENCES area (id_area)
);

-- Exige (Desafio/Oportunidade x Área)
CREATE TABLE desafio_area (
  id_desafio INT NOT NULL,
  id_area INT NOT NULL,
  PRIMARY KEY (id_desafio, id_area),
  CONSTRAINT fk_da_desafio
    FOREIGN KEY (id_desafio) REFERENCES desafio_oportunidade (id_desafio),
  CONSTRAINT fk_da_area
    FOREIGN KEY (id_area) REFERENCES area (id_area)
);

-- Atua (Empresa x Setor)
CREATE TABLE empresa_setor (
  cnpj VARCHAR(14) NOT NULL,
  id_setor INT NOT NULL,
  PRIMARY KEY (cnpj, id_setor),
  CONSTRAINT fk_es_empresa
    FOREIGN KEY (cnpj) REFERENCES empresa (cnpj),
  CONSTRAINT fk_es_setor
    FOREIGN KEY (id_setor) REFERENCES setor_industrial (id_setor)
);

-- É Compatível com (Docente x Desafio/Oportunidade)
CREATE TABLE docente_desafio (
  siape INT NOT NULL,
  id_desafio INT NOT NULL,
  grau_aderencia DECIMAL(5,2),
  justificativa TEXT,
  PRIMARY KEY (siape, id_desafio),
  CONSTRAINT fk_dd_docente
    FOREIGN KEY (siape) REFERENCES docente (siape),
  CONSTRAINT fk_dd_desafio
    FOREIGN KEY (id_desafio) REFERENCES desafio_oportunidade (id_desafio)
);

-- Interessa (Empresa x Desafio/Oportunidade)
CREATE TABLE empresa_desafio (
  cnpj VARCHAR(14) NOT NULL,
  id_desafio INT NOT NULL,
  data_interesse DATE,
  observacao TEXT,
  PRIMARY KEY (cnpj, id_desafio),
  CONSTRAINT fk_ed_empresa
    FOREIGN KEY (cnpj) REFERENCES empresa (cnpj),
  CONSTRAINT fk_ed_desafio
    FOREIGN KEY (id_desafio) REFERENCES desafio_oportunidade (id_desafio)
);


