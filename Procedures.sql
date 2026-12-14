USE Biblioteca;
GO

CREATE OR ALTER PROCEDURE CadastrarAutor
    @NomeCompleto VARCHAR(200), @Nacionalidade VARCHAR(100) = NULL
AS
BEGIN

    INSERT INTO Autor (NomeCompleto, Nacionalidade)
    VALUES (@NomeCompleto, @Nacionalidade);
END
GO

CREATE OR ALTER PROCEDURE CadastrarLivro
    @ISBN VARCHAR(13), @Titulo VARCHAR(200), @QuantidadeDisponivel INT, @Editora VARCHAR(100) = NULL, @AnoPublicacao INT = NULL
AS
BEGIN

    INSERT INTO Livro (ISBN, Titulo, Editora, AnoPublicacao, QuantidadeDisponivel)
    VALUES (@ISBN, @Titulo, @Editora, @AnoPublicacao, @QuantidadeDisponivel);
END
GO

CREATE OR ALTER PROCEDURE CadastrarUsuario
    @NomeCompleto VARCHAR(150),@Email VARCHAR(150), @Telefone VARCHAR(20) = NULL
AS
BEGIN

    INSERT INTO Usuario (NomeCompleto, Email, Telefone)
    VALUES (@NomeCompleto, @Email, @Telefone);
END
GO

CREATE OR ALTER PROCEDURE VincularAutorLivro
    @CodigoAutor INT, @ISBN VARCHAR(13)
AS
BEGIN

    INSERT INTO Autor_Livro (CodigoAutor, ISBN)
    VALUES (@CodigoAutor, @ISBN);
END
GO

CREATE OR ALTER PROCEDURE RealizarEmprestimo
    @IdUsuario INT, @ISBN VARCHAR(13)
AS
BEGIN

    UPDATE Emprestimo
    SET StatusEmprestimo = 'ATRASADO'
    WHERE IdUsuario = @IdUsuario AND StatusEmprestimo = 'ATIVO' AND DataDevolucaoPrevista < CAST(GETDATE() AS DATE);

    BEGIN TRY
        BEGIN TRANSACTION;

        IF EXISTS (SELECT 1 FROM Emprestimo
                   WHERE IdUsuario = @IdUsuario AND StatusEmprestimo = 'ATRASADO')
            THROW 50001, 'Usuário possui empréstimo atrasado e não pode realizar novo empréstimo.', 1;

        IF NOT EXISTS (SELECT 1 FROM Livro
                       WHERE ISBN = @ISBN AND QuantidadeDisponivel > 0)
            THROW 50002, 'Livro não encontrado ou sem exemplares disponíveis.', 1;

        INSERT INTO Emprestimo (DataEmprestimo, DataDevolucaoPrevista, IdUsuario, ISBN)
        VALUES (CAST(GETDATE() AS DATE), DATEADD(DAY, 7, CAST(GETDATE() AS DATE)), @IdUsuario, @ISBN);

        UPDATE Livro
        SET QuantidadeDisponivel = QuantidadeDisponivel - 1
        WHERE ISBN = @ISBN;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END
GO

CREATE OR ALTER PROCEDURE DevolverLivro
    @CodigoEmprestimo INT
AS
BEGIN

    DECLARE @ISBN VARCHAR(13);

    BEGIN TRY
        BEGIN TRANSACTION;

        SELECT @ISBN = ISBN
        FROM Emprestimo
        WHERE CodigoEmprestimo = @CodigoEmprestimo AND StatusEmprestimo IN ('ATIVO', 'ATRASADO');

        IF @ISBN IS NULL
            THROW 50003, 'Empréstimo não encontrado ou já devolvido.', 1;

        UPDATE Emprestimo
        SET DataDevolucaoReal = CAST(GETDATE() AS DATE), StatusEmprestimo  = 'DEVOLVIDO'
        WHERE CodigoEmprestimo = @CodigoEmprestimo;

        UPDATE Livro
        SET QuantidadeDisponivel = QuantidadeDisponivel + 1
        WHERE ISBN = @ISBN;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END
GO

CREATE OR ALTER PROCEDURE AlterarAutor
    @CodigoAutor INT, @NomeCompleto VARCHAR(200) = NULL, @Nacionalidade VARCHAR(100) = NULL
AS
BEGIN

    UPDATE Autor SET NomeCompleto = ISNULL(@NomeCompleto, NomeCompleto), Nacionalidade = ISNULL(@Nacionalidade, Nacionalidade) WHERE CodigoAutor = @CodigoAutor;
END
GO

CREATE OR ALTER PROCEDURE AlterarLivro
    @ISBN VARCHAR(13), @Titulo VARCHAR(200) = NULL, @QuantidadeDisponivel INT = NULL, @Editora VARCHAR(100) = NULL, @AnoPublicacao INT = NULL
AS
BEGIN

    UPDATE Livro SET Titulo = ISNULL(@Titulo, Titulo), Editora = ISNULL(@Editora, Editora), AnoPublicacao = ISNULL(@AnoPublicacao, AnoPublicacao), QuantidadeDisponivel = ISNULL(@QuantidadeDisponivel, QuantidadeDisponivel) WHERE ISBN = @ISBN;
END
GO

CREATE OR ALTER PROCEDURE AlterarUsuario
    @IdUsuario INT, @NomeCompleto VARCHAR(150) = NULL, @Email VARCHAR(150) = NULL, @Telefone VARCHAR(20) = NULL
AS
BEGIN

    UPDATE Usuario SET NomeCompleto = ISNULL(@NomeCompleto, NomeCompleto), Email = ISNULL(@Email, Email), Telefone = ISNULL(@Telefone, Telefone) WHERE IdUsuario = @IdUsuario;
END
