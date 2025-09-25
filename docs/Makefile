vpath charts/build charts/src
puml_endpoint="https://github.com/plantuml/plantuml/releases/download/v1.2025.7/plantuml-1.2025.7.jar"
puml=plantuml.jar
all: ${puml} charts/build/ClassDetail.png

charts/build/ClassDetail.png: ${puml} charts/src/ClassDetail.plant
	java -jar ${puml} charts/src/ClassDetail.plant -O ../build 

${puml}: 
	wget ${puml_endpoint} -O ${puml} 