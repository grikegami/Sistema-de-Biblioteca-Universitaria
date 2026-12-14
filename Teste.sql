USE Biblioteca;
GO

EXEC CadastrarAutor 'Machado de Assis', 'Brasileira';
EXEC CadastrarAutor 'Neil Gaiman', 'Britânica';
EXEC CadastrarAutor 'Terry Pratchett', 'Britânica';
EXEC CadastrarAutor 'Clarice Lispector';

EXEC CadastrarLivro '9780000000001', 'Dom Casmurro', 3, 'Juninho Editor', 1899;
EXEC CadastrarLivro '9780000000002', 'Belas Maldições', 2, 'Editora Tora', 1990;
EXEC CadastrarLivro '9780000000003', 'A Hora da Estrela', 1;

EXEC VincularAutorLivro 1, '9780000000001';
EXEC VincularAutorLivro 2, '9780000000002';
EXEC VincularAutorLivro 3, '9780000000002';
EXEC VincularAutorLivro 4, '9780000000003';

EXEC CadastrarUsuario 'Ana Souza', 'ana@uni5by5.edu.br', '(11) 99999-0001';
EXEC CadastrarUsuario 'Bruno Lima', 'bruno@uni5by5.edu.br';
EXEC CadastrarUsuario 'Carla Dias', 'carla@uni5by5.edu.br', '(11) 99999-0003';

EXEC RealizarEmprestimo 1, '9780000000001';
EXEC RealizarEmprestimo 2, '9780000000003';
GO

EXEC DevolverLivro 1;
GO

EXEC DevolverLivro 2;
EXEC RealizarEmprestimo 2, '9780000000001';
GO

EXEC AlterarUsuario 2, @Email = 'bruno.lima@uni5by5.edu.br';
EXEC AlterarLivro '9780000000003', @QuantidadeDisponivel = 5;
EXEC AlterarAutor 4, @Nacionalidade = 'Brasileira';
GO

SELECT * FROM Autor;
SELECT * FROM Autor_Livro;
SELECT * FROM Livro;
SELECT * FROM Emprestimo;
SELECT * FROM Usuario;


SELECT L.Titulo, A.NomeCompleto AS Autor FROM Livro L INNER JOIN Autor_Livro AL ON AL.ISBN = L.ISBN INNER JOIN Autor A ON A.CodigoAutor = AL.CodigoAutor ORDER BY L.Titulo;

SELECT E.CodigoEmprestimo, U.NomeCompleto AS Usuario, L.Titulo, E.DataEmprestimo, E.DataDevolucaoPrevista, E.DataDevolucaoReal, E.StatusEmprestimo FROM Emprestimo E INNER JOIN Usuario U ON U.IdUsuario = E.IdUsuario INNER JOIN Livro L ON L.ISBN = E.ISBN ORDER BY E.CodigoEmprestimo;



--LIMPAR TODAS TABELAS
DELETE FROM Emprestimo;
DELETE FROM Autor_Livro;
DELETE FROM Livro;
DELETE FROM Usuario;
DELETE FROM Autor;

DBCC CHECKIDENT ('Emprestimo', RESEED, 0);
DBCC CHECKIDENT ('Usuario', RESEED, 0);
DBCC CHECKIDENT ('Autor', RESEED, 0);