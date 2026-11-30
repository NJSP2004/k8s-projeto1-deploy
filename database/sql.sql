CREATE DATABASE IF NOT EXISTS meubanco;
USE meubanco;

CREATE TABLE IF NOT EXISTS mensagens (
  id INT NOT NULL,
  nome VARCHAR(255),
  email VARCHAR(255),
  comentario VARCHAR(255)
);
