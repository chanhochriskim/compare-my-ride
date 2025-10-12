# boilertickets

## About

Purdue CS 307 group project

- shared Google Drive: [link requires permission](https://drive.google.com/drive/folders/1UcyRY7PmJ2leH7LEQ9SsZwnvs8YkRKr7)

## Documentation

See `/docs` and/or individual sub-project readmes.

## Contributing

This project has several independent codebases. Each is a subdirectory. Contribute to each independently, or if you intend to modify the api schema contract between them, please ensure that the team is fully aware that you intend to make breaking changes and that they are ready to remediate all sub-projects accordingly.

## Activity log

- (sep 19) backlog submission due date
- (sep 19) repo visibility changed to private
- (sep 26) design document due date
- (sep 27) working on sprint 1 planning, coordinating sprint 1 demo
- (sep 29) sprint 1 planning due

## Proper way for DB Set Up 
1. create your own .env file /database/.env 
ex: 
PGUSER="testuser"
PGPASSWORD="Testpassword1234!"
PGDATABASE="boilertickets"

2. then follow the following steps
->
set -a
source ../database/.env
set +a
<- this way, we are setting up the enviornment with the following .env
3. on DB, make run so that it would be properly linked. 
-> This will load the environment and start Spring Boot with correct DB linkage.