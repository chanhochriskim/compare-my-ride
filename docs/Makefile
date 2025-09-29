vpath charts/build charts/src
puml_endpoint="https://github.com/plantuml/plantuml/releases/download/v1.2025.7/plantuml-1.2025.7.jar"
puml=plantuml.jar
all: ${puml} charts/build/*.png 

charts/build/*.png: ${puml} charts/src/*.plant
	java -jar ${puml} charts/src/*.plant -O ../build 


# charts/build/TestClassDetail.png: ${puml} charts/src/TestClassDetail.plant
# 	java -jar ${puml} charts/src/TestClassDetail.plant -O ../build 
${puml}: 
	wget ${puml_endpoint} -O ${puml} 