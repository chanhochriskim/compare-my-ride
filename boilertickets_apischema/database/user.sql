create table Users (
    UserId UUID Primary key,
    UserName Varchar(256) Not Null,
    FirstName Varchar(256) Not Null,
    LastName Varchar(256) Not Null,
    Email Varchar(256),
    PasswordHash Bytea(32),
    PasswordSalt Bytea(32),
)