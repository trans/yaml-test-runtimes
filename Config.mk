define add
    $(eval DOCKER_BUILD_ARGS += --build-arg $1=$$(TAG_$1))
    $(eval RUNTIMES += $1)
endef

# Final all runtimes image created by `make build`:
IMAGE_MAIN    := yaml-test-runtimes
TAG_MAIN      := 0.1.43

# Local Alpine builder base image:
# https://hub.docker.com/_/alpine?tab=tags
ALPINE        := 3.22.0
TAG_ALPINE    := 0.0.5
FROM_ALPINE   := alpine:$(ALPINE)

# YAML testing runtime sources:
# PIN_<RUNTIME> := 1 prevents version-update from changing that runtime

REPO_REFPARSE := https://github.com/yaml/yaml-reference-parser
TAG_REFPARSE  := f00319457419feacddf743d75eb317dacf5caf4b
PIN_REFPARSE  := 1
FROM_REFPARSE := yamlio/yaml-test-alpine:$(TAG_ALPINE)
$(call add,REFPARSE)

REPO_REFHS    := https://github.com/orenbenkiki/yamlreference
TAG_REFHS     := bf471f804ccd014fcdded3a8c74c338df8f33c85
PIN_REFHS     := 1
FROM_REFHS    := alpine:3.10.2
$(call add,REFHS)

REPO_DOTNET   := https://github.com/aaubry/YamlDotNet
TAG_DOTNET    := v16.3.0
FROM_DOTNET   := mcr.microsoft.com/dotnet/core/sdk:3.1-alpine
$(call add,DOTNET)

REPO_GOYAML   := https://github.com/yaml/go-yaml
# TAG_GOYAML    := main
TAG_GOYAML    := 348d6304d5a8f71e755d9c9c4599f8ef7053cc37
PIN_GOYAML    := 1
FROM_GOYAML   := yamlio/yaml-test-alpine:$(TAG_ALPINE)
$(call add,GOYAML)

REPO_HSYAML   := https://github.com/haskell-hvr/HsYAML
TAG_HSYAML    := v0.2.1.5
FROM_HSYAML   := alpine:3.10.2
$(call add,HSYAML)

REPO_LIBFYAML := https://github.com/pantoniou/libfyaml
TAG_LIBFYAML  := v1.0.0-alpha7
FROM_LIBFYAML := yamlio/yaml-test-alpine:$(TAG_ALPINE)
$(call add,LIBFYAML)

REPO_LIBYAML  := https://github.com/yaml/libyaml
TAG_LIBYAML   := 0.2.5
PIN_LIBYAML   := 1
FROM_LIBYAML  := yamlio/yaml-test-alpine:$(TAG_ALPINE)
$(call add,LIBYAML)

REPO_LUAYAML  := https://github.com/gvvaughan/lyaml
TAG_LUAYAML   := v6.2.8
FROM_LUAYAML  := yamlio/yaml-test-alpine:$(TAG_ALPINE)
$(call add,LUAYAML)

REPO_NIMYAML  := https://github.com/flyx/NimYAML
TAG_NIMYAML   := v2.2.1
FROM_NIMYAML  := nimlang/nim:2.2.0-alpine
$(call add,NIMYAML)

REPO_NPMYAML  := https://github.com/eemeli/yaml
TAG_NPMYAML   := v3.0.0-0
FROM_NPMYAML  := yamlio/yaml-test-alpine:$(TAG_ALPINE)
$(call add,NPMYAML)

# https://metacpan.org/pod/YAML::PP
REPO_PPYAML   := https://metacpan.org/pod/YAML::PP
TAG_PPYAML    := 0.039
PIN_PPYAML    := 1
FROM_PPYAML   := yamlio/yaml-test-alpine:$(TAG_ALPINE)
$(call add,PPYAML)

# https://pypi.org/project/PyYAML/
REPO_PYYAML   := https://pypi.org/project/PyYAML/
TAG_PYYAML    := 6.0.3
PIN_PYYAML    := 1
FROM_PYYAML   := yamlio/yaml-test-alpine:$(TAG_ALPINE)
$(call add,PYYAML)

REPO_RAPID    := https://github.com/biojppm/rapidyaml
TAG_RAPID     := v0.15.2
FROM_RAPID    := yamlio/yaml-test-alpine:$(TAG_ALPINE)
$(call add,RAPID)

# https://pypi.org/project/ruamel.yaml/
REPO_RUAMEL   := https://pypi.org/project/ruamel.yaml/
TAG_RUAMEL    := 0.19.1
PIN_RUAMEL    := 1
FROM_RUAMEL   := yamlio/yaml-test-alpine:$(TAG_ALPINE)
$(call add,RUAMEL)

REPO_RUSTYAML := https://github.com/yaml/yaml-serde
TAG_RUSTYAML  := 0.10.4
FROM_RUSTYAML := yamlio/yaml-test-alpine:$(TAG_ALPINE)
$(call add,RUSTYAML)

REPO_SNAKE    := https://bitbucket.org/snakeyaml/snakeyaml
TAG_SNAKE     := snakeyaml-2.5
PIN_SNAKE     := 1
FROM_SNAKE    := yamlio/yaml-test-alpine:$(TAG_ALPINE)
$(call add,SNAKE)

REPO_SNAKEENG := https://bitbucket.org/snakeyaml/snakeyaml-engine
TAG_SNAKEENG  := snakeyaml-engine-3.0.1
FROM_SNAKEENG := yamlio/yaml-test-alpine:$(TAG_ALPINE)
$(call add,SNAKEENG)

RUNTIMES := $(shell echo "$(RUNTIMES)" | tr A-Z a-z)
