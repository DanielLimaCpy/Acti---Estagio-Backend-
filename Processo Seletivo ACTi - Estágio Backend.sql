
CREATE TABLE tb_usuario (
    cod_usuario INT PRIMARY KEY IDENTITY(1,1),
    nome NVARCHAR(200) NOT NULL,
    email NVARCHAR(100) NOT NULL UNIQUE,
    data_cadastro DATETIME NOT NULL DEFAULT GETDATE()
);
GO

CREATE TABLE tb_livro (
    cod_livro INT PRIMARY KEY IDENTITY(1,1),
    titulo NVARCHAR(255) NOT NULL,
    autor NVARCHAR(255) NOT NULL,
    ISBN VARCHAR(20) UNIQUE,
    ano_publicacao INT,
);
GO
CREATE TABLE tb_estoque (
    cod_estoque INT PRIMARY KEY IDENTITY(1,1),
    cod_livro INT NOT NULL, 
    etiqueta VARCHAR(50) UNIQUE NOT NULL, 

    CONSTRAINT FK_Exemplar_Livro FOREIGN KEY (cod_livro) REFERENCES tb_livro(cod_livro) ON DELETE CASCADE 
);
GO
CREATE TABLE tb_status_emprestimo (
    cod_status_emprestimo INT PRIMARY KEY IDENTITY(1,1),
    descricao NVARCHAR(50) NOT NULL UNIQUE
);
GO
CREATE TABLE tb_emprestimo (
    cod_emprestimo INT PRIMARY KEY IDENTITY(1,1),
    etiqueta INT NOT NULL,
    cod_usuario INT NOT NULL,
	cod_status_emprestimo INT NOT NULL CONSTRAINT DF_Emprestimo_Status DEFAULT 1,
    data_emprestimo DATE NOT NULL DEFAULT GETDATE(),
    data_dev_prevista DATE NOT NULL,
    data_dev_real DATE NULL, 
    
    CONSTRAINT FK_Emprestimo_Exemplar FOREIGN KEY (etiqueta) REFERENCES tb_estoque(cod_estoque) ON DELETE NO ACTION, 
    CONSTRAINT FK_Emprestimo_Usuario FOREIGN KEY (cod_usuario) REFERENCES tb_usuario(cod_usuario) ON DELETE NO ACTION,
	CONSTRAINT FK_Emprestimo_Status FOREIGN KEY (cod_status_emprestimo) REFERENCES tb_status_emprestimo(cod_status_emprestimo)
);
GO

INSERT INTO tb_status_emprestimo (descricao) VALUES
('Ativo'),
('Concluido'),
('Atrasado');
go

CREATE UNIQUE INDEX UQ_EmprestimoAtivo_Etiqueta
ON tb_emprestimo(etiqueta)
WHERE cod_status_emprestimo in (1,3);
go
CREATE PROCEDURE sp_livro_select
    @cod_livro      INT = NULL
AS
BEGIN
    SELECT
        cod_livro,
        titulo,
        autor,
        ISBN,
        ano_publicacao
    FROM
        tb_livro
    WHERE
      
        ISNULL(@cod_livro, cod_livro) = cod_livro;
END
GO

CREATE PROCEDURE sp_livro_insert
    @titulo         NVARCHAR(255),
    @autor          NVARCHAR(255),
    @ISBN           VARCHAR(20) = NULL,
    @ano_publicacao INT = NULL
AS
BEGIN
    INSERT INTO tb_livro (
        titulo,
        autor,
        ISBN,
        ano_publicacao
    )
    VALUES (
        @titulo,
        @autor,
        @ISBN,
        @ano_publicacao
    );

END
go

CREATE PROCEDURE sp_livro_delete
	@cod_livro      INT
AS
BEGIN
    IF EXISTS (
        SELECT 1
        FROM tb_emprestimo 
        JOIN tb_estoque 
        ON tb_emprestimo.etiqueta = tb_estoque.cod_estoque
        WHERE tb_estoque.cod_livro = @cod_livro
    )
    BEGIN
        RETURN;
    END
    DELETE FROM tb_livro
    WHERE cod_livro = @cod_livro;
END
GO

CREATE PROCEDURE sp_livro_update
    @cod_livro INT,
    @titulo NVARCHAR(255) = null,
    @autor NVARCHAR(255) = null,
    @ISBN VARCHAR(20)= null,
    @ano_publicacao int = null
AS
BEGIN
    UPDATE tb_livro
    SET
       titulo = ISNULL(@titulo, Titulo),
       autor = ISNULL(@autor, Autor),
       ISBN = ISNULL(@ISBN, ISBN),
       ano_publicacao = ISNULL(@ano_publicacao, ano_publicacao)
    WHERE
        cod_livro = @cod_livro;
END
GO

CREATE PROCEDURE sp_usuario_select
    @cod_usuario INT = NULL
AS
BEGIN
    SELECT 
    cod_usuario,
    nome, 
    email, 
    data_cadastro
    FROM tb_usuario
    WHERE ISNULL(@cod_usuario, cod_usuario) = cod_usuario;
END
GO

CREATE PROCEDURE sp_usuario_insert
    @nome NVARCHAR(200),
    @email NVARCHAR(100)
AS
BEGIN
    INSERT INTO tb_usuario (
    nome, 
    email) 
    VALUES 
    (@nome, 
    @email);
END
GO

CREATE PROCEDURE sp_usuario_update
    @cod_usuario INT,
    @nome NVARCHAR(200) = NULL,
    @email NVARCHAR(100) = NULL
AS
BEGIN
    UPDATE tb_usuario
    SET
        nome = ISNULL(@nome, nome),
        email = ISNULL(@email, email)
    WHERE cod_usuario = @cod_usuario;
END
GO

CREATE PROCEDURE sp_usuario_delete
    @cod_usuario INT
AS
BEGIN
   
    DELETE FROM tb_usuario 
    WHERE cod_usuario = @cod_usuario;
END
GO

CREATE PROCEDURE sp_estoque_select
    @id_estoque INT = NULL,
    @cod_livro INT = NULL
AS
BEGIN
    SELECT
        tb_estoque.cod_estoque,
        tb_estoque.cod_livro,
        tb_livro.titulo,
        tb_estoque.etiqueta
    FROM tb_estoque 
    INNER JOIN tb_livro
    ON tb_livro.cod_livro = tb_estoque.cod_livro
    WHERE
        ISNULL(@id_estoque, tb_estoque.cod_estoque) = tb_estoque.cod_estoque
        AND ISNULL(@cod_livro, tb_livro.cod_livro) = tb_livro.cod_livro;
END
GO

CREATE PROCEDURE sp_estoque_insert
    @cod_livro INT,
    @etiqueta VARCHAR(50)
AS
BEGIN
    INSERT INTO tb_estoque (
    cod_livro, 
    etiqueta) 
    VALUES (
    @cod_livro,
    @etiqueta);
END
GO

CREATE PROCEDURE sp_estoque_update
    @cod_estoque INT,
    @etiqueta VARCHAR(50) = NULL
AS
BEGIN
    UPDATE tb_estoque
    SET
        etiqueta = @etiqueta
    WHERE cod_estoque = @cod_estoque;
END
GO


CREATE PROCEDURE sp_emprestimo_select
    @cod_emprestimo INT = NULL
AS
BEGIN
    SELECT
        tb_emprestimo.cod_emprestimo,
        tb_emprestimo.data_emprestimo,
        tb_emprestimo.data_dev_prevista,
        tb_emprestimo.data_dev_real,
        tb_usuario.nome,
        tb_livro.titulo,
        tb_estoque.etiqueta,
        tb_status_emprestimo.descricao
    FROM tb_emprestimo
    JOIN tb_usuario 
    ON tb_emprestimo.cod_usuario = tb_usuario.cod_usuario
    JOIN tb_estoque 
    ON tb_emprestimo.etiqueta = tb_estoque.cod_estoque
    JOIN tb_livro 
    ON tb_estoque.cod_livro = tb_livro.cod_livro
    JOIN tb_status_emprestimo 
    ON tb_emprestimo.cod_status_emprestimo = tb_status_emprestimo.cod_status_emprestimo
    WHERE
        ISNULL(@cod_emprestimo, tb_emprestimo.cod_emprestimo) = tb_emprestimo.cod_emprestimo;
END
GO

create PROCEDURE sp_emprestimo_insert
    @cod_estoque INT,
    @cod_usuario INT,
    @dias_emprestado INT = 15 
AS
BEGIN
    INSERT INTO tb_emprestimo (
        etiqueta,
        cod_usuario,
        cod_status_emprestimo,
        data_emprestimo,
        data_dev_prevista
    )
    VALUES (
        @cod_estoque,
        @cod_usuario,
        1,
        GETDATE(),
        DATEADD(day, @dias_emprestado, GETDATE())
    );
END
GO

CREATE PROCEDURE sp_emprestimo_registrar_devolucao
    @cod_emprestimo INT
AS
BEGIN
    UPDATE tb_emprestimo
    SET
        data_dev_real = GETDATE(),
        cod_status_emprestimo = 2 
    WHERE
        cod_emprestimo = @cod_emprestimo
        AND cod_status_emprestimo in (1,3); 
        
        
END
GO

CREATE PROCEDURE sp_status_emprestimo_select
AS
BEGIN
    SELECT cod_status_emprestimo, descricao 
    FROM tb_status_emprestimo;
END
GO

CREATE PROCEDURE sp_emprestimo_atualizar_atraso -- este procedure tem a função de simular um atraso para alterar o status do emprestimo
AS
BEGIN 
    DECLARE @status_ativo INT = 1;
    DECLARE @status_atraso INT = 3;
    DECLARE @data_teste date = '2025-10-12'
    UPDATE tb_emprestimo
    SET
        cod_status_emprestimo=@status_atraso
    WHERE
        cod_status_emprestimo=@status_ativo
    AND data_dev_prevista < @data_teste;
END
GO
