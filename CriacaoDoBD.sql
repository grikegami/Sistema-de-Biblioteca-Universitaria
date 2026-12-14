CREATE DATABASE Biblioteca;
GO
USE Biblioteca;
GO

CREATE TABLE Autor (
    CodigoAutor   INT IDENTITY(1,1) NOT NULL,
    NomeCompleto  VARCHAR(200)      NOT NULL,
    Nacionalidade VARCHAR(100)      NULL,
    CONSTRAINT PK_Autor PRIMARY KEY (CodigoAutor)
);

CREATE TABLE Livro (
    ISBN                 VARCHAR(13)  NOT NULL,
    Titulo               VARCHAR(200) NOT NULL,
    Editora              VARCHAR(100) NULL,
    AnoPublicacao        INT          NULL,
    QuantidadeDisponivel INT          NOT NULL,
    CONSTRAINT PK_Livro PRIMARY KEY (ISBN),
    CONSTRAINT CK_Livro_Quantidade CHECK (QuantidadeDisponivel >= 0)
);

CREATE TABLE Usuario (
    IdUsuario    INT IDENTITY(1,1) NOT NULL,
    NomeCompleto VARCHAR(150)      NOT NULL,
    Email        VARCHAR(150)      NOT NULL,
    Telefone     VARCHAR(20)       NULL,
    DataCadastro DATE              NOT NULL DEFAULT (GETDATE()),
    CONSTRAINT PK_Usuario PRIMARY KEY (IdUsuario),
    CONSTRAINT UQ_Usuario_Email UNIQUE (Email)
);

CREATE TABLE Autor_Livro (
    CodigoAutor INT         NOT NULL,
    ISBN        VARCHAR(13) NOT NULL,
    CONSTRAINT PK_Autor_Livro PRIMARY KEY (CodigoAutor, ISBN),
    CONSTRAINT FK_AutorLivro_Autor FOREIGN KEY (CodigoAutor) REFERENCES Autor (CodigoAutor),
    CONSTRAINT FK_AutorLivro_Livro FOREIGN KEY (ISBN) REFERENCES Livro (ISBN)
);

CREATE TABLE Emprestimo (
    CodigoEmprestimo      INT IDENTITY(1,1) NOT NULL,
    DataEmprestimo        DATE        NOT NULL DEFAULT (GETDATE()),
    DataDevolucaoPrevista DATE        NOT NULL,
    DataDevolucaoReal     DATE        NULL,
    StatusEmprestimo      VARCHAR(20) NOT NULL DEFAULT ('ATIVO'),
    IdUsuario             INT         NOT NULL,
    ISBN                  VARCHAR(13) NOT NULL,
    CONSTRAINT PK_Emprestimo PRIMARY KEY (CodigoEmprestimo),
    CONSTRAINT CK_Emprestimo_Status CHECK (StatusEmprestimo IN ('ATIVO', 'DEVOLVIDO', 'ATRASADO')),
    CONSTRAINT CK_Emprestimo_Devolucao CHECK (DataDevolucaoReal IS NULL OR DataDevolucaoReal >= DataEmprestimo),
    CONSTRAINT FK_Emprestimo_Usuario FOREIGN KEY (IdUsuario) REFERENCES Usuario (IdUsuario),
    CONSTRAINT FK_Emprestimo_Livro FOREIGN KEY (ISBN) REFERENCES Livro (ISBN)
);
