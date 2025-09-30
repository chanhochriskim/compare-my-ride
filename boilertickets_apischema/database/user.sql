create table Users (
    UserId INT Primary key,
    FirstName Varchar(256) Not Null,
    LastName Varchar(256) Not Null,
    Email Varchar(256),
    PasswordHash Varbinary(32),
    PasswordSalt Varbinary(32),
)