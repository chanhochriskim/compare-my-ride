#SHELL = powershell.exe
oapi_cli_endpoint = "https://repo1.maven.org/maven2/org/openapitools/openapi-generator-cli/7.15.0/openapi-generator-cli-7.15.0.jar"
oapi_cli_target = oapi_cli.jar
target_files = $(wildcard schemas/*)
.PHONY: clean docs java flutter

all: docs java flutter

dart: $(oapi_cli_target) 
	$(foreach file, $(target_files), java -jar $(oapi_cli_target) generate -i $(file) -g dart -o target/flutter/;)
# 	java -jar $(oapi_cli_target) generate -i schema.yaml -g dart -o target/flutter/

java: $(oapi_cli_target) schemas/*
	$(foreach file, $(target_files), java -jar $(oapi_cli_target) generate -i $(file) -g spring -o target/flutter/;)

	java -jar $(oapi_cli_target) generate -i schema.yaml -g spring -o target/java/   --additional-properties=useSpringBoot3=true,interfaceOnly=true,skipDefaultInterface=true

docs: $(oapi_cli_target) schemas/*
	$(foreach file, $(target_files), java -jar $(oapi_cli_target) generate -i $(file) -g markdown -o target/flutter/;)

$(oapi_cli_target): 
	wget $(oapi_cli_endpoint) -O $(oapi_cli_target)

clean:
	rm -rf target/*