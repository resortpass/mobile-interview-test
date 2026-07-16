.PHONY: bootstrap generate format lint lintfix build run open clean
.PHONY: generate-openapi verify-openapi
.PHONY: buildserver

NAME := ResortPassSearch
WORKSPACE := $(NAME).xcworkspace
SCHEME := $(NAME)
PACKAGE := $(NAME)Package

## Install pinned tools (Mint) and generate the Xcode project.
bootstrap:
	mint bootstrap
	$(MAKE) generate
	$(MAKE) buildserver
	@echo "✅ Bootstrapped. Open with: make open"

## Regenerate the Xcode project from project.yml.
generate:
	mint run xcodegen generate

## Regenerate the committed OpenAPI client from openapi.yaml. Run after editing the spec, then
## commit the diff under Sources/$(NAME)APIClient/Generated/. (Generated code is committed — there is
## no build plugin; the generator is a Mint-pinned dev tool.)
generate-openapi:
	mint run swift-openapi-generator generate \
		--config $(PACKAGE)/Sources/$(NAME)APIClient/openapi-generator-config.yaml \
		--output-directory $(PACKAGE)/Sources/$(NAME)APIClient/Generated \
		$(PACKAGE)/Sources/$(NAME)APIClient/openapi.yaml

## Fail if committed generated code is out of sync with openapi.yaml (CI guard).
verify-openapi: generate-openapi
	git diff --exit-code -- $(PACKAGE)/Sources/$(NAME)APIClient/Generated

format:
	mint run swiftformat .

lint:
	mint run swiftlint --config .swiftlint.yml

lintfix:
	mint run swiftformat .
	mint run swiftlint --fix --config .swiftlint.yml

## Build / run via FlowDeck (replaces xcodebuild/simctl). Tests run through `flowdeck test`
## directly — see "Project specifics — Running tests" in AGENTS.md.
build:
	flowdeck build

run:
	flowdeck run

open:
	open $(WORKSPACE)

## Generate buildServer.json for SourceKit-LSP (editor/agent semantic tooling).
buildserver:
	xcode-build-server config -scheme $(SCHEME) -workspace $(WORKSPACE)

clean:
	-flowdeck clean
	rm -rf .build $(PACKAGE)/.build DerivedData $(NAME).xcodeproj
